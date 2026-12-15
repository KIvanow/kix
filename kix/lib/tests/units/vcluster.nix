# Tests for kix/packages/experimental/vcluster and the cluster contract it
# provides (kix/contracts/experimental/cluster.nix): the settings the
# package owns in vCluster's config file, the three-replica control plane on
# etcd at `zone`, the contract fields, the refusal of an overridden locked
# setting, two same-named instances in two namespaces, the labels that keep
# tenant pods out of the package's selectors, and the network policies for
# the paths every virtual cluster needs.

{
  lib,
  kixlib,
  mkCluster,
  manifests,
  ofKind,
  byName,
  evalFails,
  multiZone,
  netpolOn,
  ...
}:

let
  vclusterPackage = import ../../../packages/experimental/vcluster;

  vclusterCluster =
    {
      config ? { },
      extra ? { },
    }:
    mkCluster [
      (lib.recursiveUpdate {
        cluster.availability.default = "none";
        instances.vc-env-a.env-a = {
          package = vclusterPackage;
          inherit config;
        };
      } extra)
    ];

  zone = vclusterCluster {
    extra = lib.recursiveUpdate multiZone { cluster.availability.default = "zone"; };
  };

  configOf =
    cluster:
    builtins.fromJSON
      (byName "vc-config-env-a" (ofKind "Secret" (manifests cluster))).stringData."config.yaml";

  outOf = cluster: cluster.instances.vc-env-a.env-a.raw.root.out;

  plain = builtins.unsafeDiscardStringContext;
in
{
  # The settings the package owns reach the config file, over upstream's
  # defaults, which are still there.
  vcluster-config-locks-owned-settings =
    let
      c = configOf (vclusterCluster { });
    in
    (
      c.experimental.syncSettings.setOwner == false
      && c.telemetry.enabled == false
      && c.sync.toHost.networkPolicies.enabled == true
      && c.sync.toHost.pods.useSecretsForSATokens == true
      && c.policies.podSecurityStandard == "baseline"
      && c.sync.fromHost.storageClasses.enabled == "true"
      && c.sync.fromHost.nodes.enabled == false
      && c.exportKubeConfig.server == "https://env-a.vc-env-a.svc.cluster.local:443"
      && c.controlPlane.proxy.extraSANs == [ "env-a.vc-env-a.svc.cluster.local" ]
      && c.networking.advanced.clusterDomain == "cluster.local"
      && c.controlPlane.statefulSet.highAvailability.replicas == 1
      && c.controlPlane.backingStore.etcd.deploy.enabled == false
      # An upstream default the package does not touch.
      && c.controlPlane.proxy.port == 8443
    )
    || throw "vcluster: config.yaml gives ${builtins.toJSON c}";

  # At `none`, one control-plane replica in a StatefulSet that keeps its
  # SQLite claim on delete, and no etcd.
  vcluster-none-is-one-statefulset =
    let
      ms = manifests (vclusterCluster { });
      sts = byName "env-a" (ofKind "StatefulSet" ms);
    in
    (
      sts.spec.replicas == 1
      && sts.spec.persistentVolumeClaimRetentionPolicy.whenDeleted == "Retain"
      && map (t: t.metadata.name) sts.spec.volumeClaimTemplates == [ "data" ]
      && byName "env-a-etcd" (ofKind "StatefulSet" ms) == null
      && ofKind "Deployment" ms == [ ]
    )
    || throw "vcluster: at none the StatefulSet is ${builtins.toJSON sts.spec}";

  # At `zone`, three control-plane replicas in a Deployment, three etcd
  # members, and an API server that lists the three members one by one. The
  # availability plugin gives both workloads a disruption budget.
  vcluster-zone-is-three-on-etcd =
    let
      ms = manifests zone;
      c = configOf zone;
      deployment = byName "env-a" (ofKind "Deployment" ms);
      etcd = byName "env-a-etcd" (ofKind "StatefulSet" ms);
      headless = "env-a-etcd-headless.vc-env-a.svc.cluster.local";
      servers = map (i: "https://env-a-etcd-${toString i}.${headless}:2379") [
        0
        1
        2
      ];
      pdbs = ofKind "PodDisruptionBudget" ms;
      budgetFor =
        workload: builtins.any (p: p.spec.selector.matchLabels == workload.spec.selector.matchLabels) pdbs;
    in
    (
      deployment.spec.replicas == 3
      && etcd.spec.replicas == 3
      && ofKind "StatefulSet" ms == [ etcd ]
      && c.controlPlane.statefulSet.highAvailability.replicas == 3
      && c.controlPlane.backingStore.etcd.deploy.enabled
      &&
        c.controlPlane.distro.k8s.apiServer.extraArgs == [
          "--etcd-servers=${lib.concatStringsSep "," servers}"
        ]
      && budgetFor deployment
      && budgetFor etcd
    )
    || throw "vcluster: at zone the config is ${builtins.toJSON c.controlPlane}";

  # The contract fields: the endpoint, the kubeconfig Secret vCluster
  # writes, and the facts the inner flavor reads.
  vcluster-out-passes-cluster-contract =
    let
      out = outOf (vclusterCluster {
        config.podSecurity = "restricted";
      });
    in
    (
      out.endpoint == "https://env-a.vc-env-a.svc.cluster.local:443"
      && plain out.credentials.out.name == "vc-env-a"
      && out.credentials.out.keys == [ "config" ]
      &&
        out.facts == {
          storageClassSync = true;
          networkPolicySync = true;
          podSecurity = "restricted";
          dns = {
            podLabels = {
              "vcluster.loft.sh/managed-by" = "env-a";
              "vcluster.loft.sh/namespace" = "kube-system";
              "k8s-app" = "vcluster-kube-dns";
            };
            port = 1053;
          };
          apiServerPort = 8443;
        }
      && out.version == "0.38.0"
      && kixlib.contracts.experimental.cluster.problems out == [ ]
    )
    || throw "vcluster: out gives ${builtins.toJSON (removeAttrs out [ "credentials" ])}";

  # The contract refuses an `out` without the kubeconfig and with a plain
  # http endpoint.
  vcluster-cluster-contract-refuses-bad-out =
    let
      problems = kixlib.contracts.experimental.cluster.problems {
        endpoint = "http://example:80";
        facts = { };
      };
    in
    (
      builtins.length problems == 3
      && builtins.any (lib.hasPrefix "credentials is missing") problems
      && builtins.any (lib.hasPrefix "endpoint is not") problems
      && builtins.any (lib.hasPrefix "facts is not") problems
    )
    || throw "vcluster: the contract gives ${builtins.toJSON problems}";

  # Overriding a locked setting fails; the same cluster with an unlocked
  # setting builds and carries it.
  vcluster-settings-refuses-locked-key =
    let
      unlocked = vclusterCluster {
        config.settings.sync.toHost.ingresses.enabled = true;
      };
      role = byName "vc-env-a" (ofKind "Role" (manifests unlocked));
    in
    (
      evalFails (vclusterCluster {
        config.settings.experimental.syncSettings.setOwner = true;
      })
      && (configOf unlocked).sync.toHost.ingresses.enabled
      && builtins.any (r: builtins.elem "ingresses" r.resources) role.rules
    )
    || throw "vcluster: the locked setOwner was accepted, or ingresses sync got no rule";

  # A setting only the chart reads fails; the control above builds.
  vcluster-settings-refuses-chart-only-key = evalFails (vclusterCluster {
    config.settings.policies.resourceQuota.enabled = true;
  });

  # Two instances named alike in two namespaces build, and their
  # cluster-scoped roles have different names.
  vcluster-two-namespaces =
    let
      ms = manifests (vclusterCluster {
        config.syncNodes.enabled = true;
        extra.instances.vc-env-b.env-a = {
          package = vclusterPackage;
          config.syncNodes.enabled = true;
        };
      });
      names = map (m: m.metadata.name) (ofKind "ClusterRole" ms);
    in
    (
      builtins.elem "vc-env-a-v-vc-env-a" names
      && builtins.elem "vc-env-a-v-vc-env-b" names
      && builtins.length (ofKind "StatefulSet" ms) == 2
    )
    || throw "vcluster: two namespaces give ClusterRoles ${builtins.toJSON names}";

  # Locked and refused paths beyond setOwner: the kubeconfig Secret's name,
  # the cluster domain, a list-valued refusal, and above `none` the API
  # server's flags. The same paths at their defaults build (the controls
  # are the other tests).
  vcluster-settings-refuses-owned-paths =
    evalFails (vclusterCluster {
      config.settings.exportKubeConfig.secret.name = "other";
    })
    && evalFails (vclusterCluster {
      config.settings.networking.advanced.clusterDomain = "example.internal";
    })
    && evalFails (vclusterCluster {
      config.settings.sync.toHost.customResources."widgets.example.com".enabled = true;
    })
    && evalFails (vclusterCluster {
      config.settings.controlPlane.distro.k8s.image.tag = "v1.35.0";
    })
    && evalFails (vclusterCluster {
      extra = lib.recursiveUpdate multiZone { cluster.availability.default = "zone"; };
      config.settings.controlPlane.distro.k8s.apiServer.extraArgs = [ "--v=4" ];
    })
    && !(evalFails (vclusterCluster {
      config.settings.controlPlane.distro.k8s.apiServer.extraArgs = [ "--v=4" ];
    }));

  # A node selector shows only the matching nodes; with none, every node.
  vcluster-sync-nodes-selector =
    let
      nodesOf =
        config:
        (configOf (vclusterCluster {
          inherit config;
        })).sync.fromHost.nodes;
      some = nodesOf {
        syncNodes = {
          enabled = true;
          selector.pool = "tenants";
        };
      };
      all = nodesOf { syncNodes.enabled = true; };
    in
    (
      some.enabled
      &&
        some.selector == {
          all = false;
          labels.pool = "tenants";
        }
      &&
        all.selector == {
          all = true;
          labels = { };
        }
    )
    || throw "vcluster: node sync renders ${builtins.toJSON { inherit some all; }}";

  # vCluster rewrites `release` on every pod it copies to the host, so a
  # selector with `release` matches no tenant pod. The control plane, its
  # Service, and etcd all select on it.
  vcluster-selectors-carry-release =
    let
      ms = manifests zone;
      deployment = byName "env-a" (ofKind "Deployment" ms);
      etcd = byName "env-a-etcd" (ofKind "StatefulSet" ms);
      service = byName "env-a" (ofKind "Service" ms);
      sts = byName "env-a" (ofKind "StatefulSet" (manifests (vclusterCluster { })));
    in
    (
      deployment.spec.selector.matchLabels.release or null == "env-a"
      && etcd.spec.selector.matchLabels.release or null == "env-a"
      && service.spec.selector.release or null == "env-a"
      && sts.spec.selector.matchLabels.release or null == "env-a"
      && deployment.spec.selector.matchLabels."app.kubernetes.io/component" == "control-plane"
    )
    || throw "vcluster: selectors are ${
      builtins.toJSON {
        deployment = deployment.spec.selector;
        etcd = etcd.spec.selector;
        service = service.spec.selector;
      }
    }";

  # Under an enforcer, tenant pods reach their CoreDNS on 1053 and their API
  # server on 8443, CoreDNS reaches the node's resolver, and the API server
  # reaches tenant pods. No rule lets tenant pods reach each other. Each
  # policy selects by labels vCluster sets. The control: without an
  # enforcer there are no such policies.
  vcluster-plumbing-policies =
    let
      policies = ofKind "CiliumNetworkPolicy" (
        manifests (vclusterCluster {
          extra = netpolOn;
        })
      );
      get = n: byName n policies;
      tenants = get "env-a-tenants";
      dns = get "env-a-coredns";
      cp = get "env-a-control-plane-tenants";
      tenantLabels."vcluster.loft.sh/managed-by" = "env-a";
      dnsLabels = tenantLabels // {
        "vcluster.loft.sh/namespace" = "kube-system";
        "k8s-app" = "vcluster-kube-dns";
      };
      cpLabels = cp.spec.endpointSelector.matchLabels;
      dnsPorts = [
        {
          port = 1053;
          protocol = "UDP";
        }
        {
          port = 1053;
          protocol = "TCP";
        }
      ];
      apiPorts = [
        {
          port = 8443;
          protocol = "TCP";
        }
      ];
      rulesTo =
        rules: selector: builtins.filter (r: (r.selector or r.callerSelector or null) == selector) rules;
      without = ofKind "CiliumNetworkPolicy" (manifests (vclusterCluster { }));
    in
    (
      tenants.spec.endpointSelector.matchLabels == tenantLabels
      && map (r: r.ports) (rulesTo tenants.spec.egress dnsLabels) == [ dnsPorts ]
      && map (r: r.ports) (rulesTo tenants.spec.egress cpLabels) == [ apiPorts ]
      && builtins.length tenants.spec.egress == 2
      && rulesTo tenants.spec.ingress tenantLabels == [ ]
      && map (r: r.ports) (rulesTo tenants.spec.ingress cpLabels) == [ [ ] ]
      && dns.spec.endpointSelector.matchLabels == dnsLabels
      &&
        map (r: {
          inherit (r) stubRule to entities;
          ports = map (p: p.port) r.ports;
        }) dns.spec.egress == [
          {
            stubRule = "intent-egress";
            to = "world";
            entities = [
              "world"
              "host"
              "remote-node"
            ];
            ports = [
              53
              53
            ];
          }
        ]
      && map (r: r.ports) (rulesTo dns.spec.ingress tenantLabels) == [ dnsPorts ]
      && cpLabels."app.kubernetes.io/component" == "control-plane"
      && cpLabels.release == "env-a"
      && map (r: r.ports) (rulesTo cp.spec.ingress tenantLabels) == [ apiPorts ]
      && map (r: r.ports) (rulesTo cp.spec.egress tenantLabels) == [ [ ] ]
      && builtins.all (n: byName n without == null) [
        "env-a-tenants"
        "env-a-coredns"
        "env-a-control-plane-tenants"
      ]
    )
    || throw "vcluster: plumbing policies are ${
      builtins.toJSON (
        map (p: {
          inherit (p.metadata) name;
          inherit (p) spec;
        }) policies
      )
    }";
}
