# clusters/test-betterdb.nix: BetterDB Monitor on kind, under Cilium's
# default deny, against the valkey package in both of its modes.
#
# The betterdb namespace runs a standalone valkey (one pod) and a BetterDB
# with every optional dependency: a stackgres-database for its storage,
# prometheus-operator for the ServiceMonitor and alerts, and an
# ingress-nginx route on betterdb.localtest.me, a name that resolves to
# 127.0.0.1. The route serves plain http, so AUTH_PUBLIC_URL is an http URL
# and session cookies are not marked Secure.
#
# The betterdb-sentinel namespace runs a valkey with Sentinel (three pods)
# and a BetterDB with storageType = "memory" and no database, which raises
# the `memoryStorage` warning. BetterDB connects to the Sentinel port
# there and registers the primary and both replicas.
#
# Build:   kix build betterdb
# Kind:    scripts/kind-for-test.sh betterdb
# Reach:   kubectl -n ingress-system port-forward svc/ingress-nginx 8080:80
#          curl -H 'Host: betterdb.localtest.me' localhost:8080/api/health/live

{ kix, packages }:

let
  approvals = import ./approvals.nix;

  # Test values only; they protect nothing.
  secrets = {
    valkey-password = {
      package = packages.secret;
      aliases = [ "valkeyPassword" ];
      config.stringData.password = "betterdb-test-valkey-password";
    };
    betterdb-auth-secret = {
      package = packages.secret;
      aliases = [ "authSecret" ];
      config.stringData.secret = "0123456789abcdef0123456789abcdef";
    };
    betterdb-encryption-key = {
      package = packages.secret;
      aliases = [ "encryptionKey" ];
      config.stringData.key = "0123456789abcdef";
    };
  };
in

kix.buildCluster {
  name = "betterdb";
  modules = [
    (approvals.cilium { })
    kix.flavors.kind

    {
      availablePackages = packages;
      networkPolicy.enable = true;

      # kind runs with the default CNI disabled; the managed cilium
      # instance fills the cni role, as homelab-kind does.
      cluster.roles.cni = {
        binding = "absent";
        provider = null;
      };
      instances.kube-system.cilium.package = packages.experimental.cilium;

      instances.ingress-system.ingress-nginx.package = packages.experimental.ingress-nginx;
      instances.monitoring.prometheus-operator.package = packages.experimental.prometheus-operator;

      # The operator is cluster-wide; one instance serves every namespace.
      instances.stackgres-system.stackgres-operator.package = packages.experimental.stackgres-operator;

      instances.betterdb = secrets // {
        betterdb = {
          package = packages.experimental.betterdb;
          config.ingress.host = "betterdb.localtest.me";
        };
        valkey.package = packages.valkey;
        # StackGres and CloudNativePG both answer `postgres`; this optional
        # instance picks StackGres for the database below.
        stackgres-cluster = {
          package = packages.experimental.stackgres-cluster;
          optional = true;
        };
        database.package = packages.experimental.stackgres-database;
        # A SOPS source lets stackgres-database render the role's password
        # in the cluster's namespace for its bootstrap Job too.
        database-password = {
          package = packages.secret;
          aliases = [ "password" ];
          config = {
            source = ./dev-secrets/betterdb-db.sops.yaml;
            keys = [ "password" ];
          };
        };
      };

      instances.betterdb-sentinel = secrets // {
        betterdb = {
          package = packages.experimental.betterdb;
          config.storageType = "memory";
        };
        valkey = {
          package = packages.valkey;
          config.sentinel.enabled = true;
        };
      };
    }
  ];
}
