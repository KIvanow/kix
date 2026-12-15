# 194: Who approves a workload's risk

**Status:** RFC/Draft
**Related:** `115_pod_spec_hardening_pass.md`, `127_compiler_target_model.md`, `192_virtual_clusters.md`, `193_clusters_as_dependencies.md`

## 1. Problem

Some workloads need more access to a node than an ordinary application. A
network plugin programs the node's kernel, a log agent reads the node's
files, and a storage driver manages its disks. Kix has to let these run, and
the person who runs the cluster should know they do and agree to it.

Today the package decides. A package lists risks in `meta.unsafe` (five
names: `privileged`, `host-network`, `run-as-root`, `cluster-admin`,
`raw-pvc`; `kix/lib/unsafe.nix`) and the Pod Security level its namespace
needs in `meta.podSecurity`. Choosing the package approves both. The cluster
definition can withdraw a package's acceptances
(`honorPackageAcceptances = false`) or raise a scorecard rule's level, but it
never says yes to a risk.

Five things follow:

1. **Consent runs the wrong way.** A package author, often outside the
   organisation that runs the cluster, grants risk to that cluster. An
   upgrade that adds `cluster-admin` is approved silently.
2. **The vocabulary is too small to say what a package does.** loki-logs
   holds only `run-as-root`, yet claims a `privileged` namespace, because it
   mounts the node's `/var/log` with hostPath and the five names have no word
   for that (`kix/packages/experimental/loki-logs/default.nix:53-58`).
   clickhouse-logs, falco and velero have the same shape. Host ports, added
   capabilities, seccomp and AppArmor have no names either.
3. **Risk cannot follow an option.** Kix reads `meta` once per package,
   before any instance's options exist (`meta.peekPackageMeta`,
   `kix/lib/meta.nix:116`). Velero claims a privileged namespace with its node
   agent off; grafana claims root for an init container that is off by
   default; vcluster (PR #582) cannot offer privileged tenant pods at all.
4. **Most namespaces are not enforced.** A namespace no instance asks a level
   for gets no `pod-security.kubernetes.io/enforce` label. On most clusters
   that enforces nothing. Kix's build check (`eval/pod-security.nix`) sees
   only pods Kix renders, and it checks each pod against the namespace's
   level (`eval/cluster.nix:1200-1201`), so one privileged instance unchecks
   its neighbours.
5. **Three vocabularies are forming.** `meta.unsafe`, Pod Security levels, and
   doc 193's consumer grants (`privileged."edge-agents/agent"`, enforced by a
   generated `ValidatingAdmissionPolicy`, 193 §5.1) each describe the same
   thing.

The project is young, so breaking clusters is acceptable. The aim is the
model we will not need to replace.

## 2. Principles

1. **The cluster owner approves risk. A package only declares what it
   needs.** The build fails when a need has no approval.
2. **Declare risks in the Kubernetes spec's terms.** The Pod Security
   Standards name each control (`hostPath`, `hostNetwork`, `privileged`,
   `capabilities`, `runAsNonRoot`, `seccompProfile`, ...). Kix uses those
   names, not its own.
3. **One declaration, enforced at the target's enforcement point.** Kix
   checks at build time and also has the cluster enforce at runtime, because
   operators and vCluster create pods Kix never renders. Which runtime
   mechanism applies is a fact about the target, not a choice each package
   makes.
4. **A need may depend on options.**
5. **Safe by default.** A namespace no one has thought about is enforced, at
   the cluster's floor.

## 3. Proposal

### 3.1 Packages declare the controls they break

A package declares, per workload, the Pod Security controls it breaks, in
spec names, with a reason. It may be a function of the instance's settled
options:

```nix
meta.needs = { config }: {
  pods.agent = {
    hostPath = { paths = [ "/var/log" ]; reason = "reads pod logs the kubelet writes"; };
    runAsRoot.reason = "the kubelet writes logs as root, mode 0640";
  };
} // lib.optionalAttrs config.nodeAgent.enabled { ... };
```

(Spelling open. `meta.needs` replaces both `meta.unsafe` and
`meta.podSecurity`.)

Kix then:

- **checks each rendered pod against its own instance's declaration**, not
  against the namespace level, so a pod breaking a control it did not declare
  fails the build even in a privileged namespace;
- **derives the Pod Security level** each namespace needs from the controls
  its instances declare (`eval/pod-security.nix` already knows every baseline
  and restricted control);
- **names, in a refusal, the exact approval to add.**

Linux capabilities are declared one by one, with a reason each, because
each is a separate power and they differ greatly in risk:

```nix
pods.tailscale.capabilities.add = {
  NET_ADMIN = "creates the VPN interface and its routes";
};
```

`NET_BIND_SERVICE` is the only capability `restricted` allows. `baseline`
allows a fixed set of 13 low-risk ones (`CHOWN`, `SETUID`,
`NET_BIND_SERVICE`, ...). Any other capability (`NET_ADMIN`, `SYS_ADMIN`,
`BPF`, `SYS_PTRACE`, ...) is outside every level but `privileged`, so a
namespace label alone cannot approve one capability without approving
everything. Capabilities are therefore one of the main reasons for the
admission policy backend (§3.4).

Reading the declaration after options settle has no cycle: the first reader is
the Namespace object, built in the instance step, and options settle one step
earlier from a call that never reads namespaces. The function gets `config`
only. Other `meta` keys stay fixed.

### 3.2 Non-pod risks use the same declaration

`cluster-admin` and `raw-pvc` are too coarse. The declaration names the RBAC
reach that is a risk in itself: binding `cluster-admin`, the `escalate`,
`bind` and `impersonate` verbs, reading Secrets cluster-wide, `nodes/proxy`,
and creating pods in a namespace that allows privileged pods (which is root on
the node). Kix derives most of these from the rendered RBAC, so a package
declares them only to give the reason. A raw volume stays a declared need, and
the scope validator that refuses it today (`scope/validators.nix:299-303`)
reads the approval instead.

### 3.3 The cluster approves, in one section

The cluster definition gets one approvals section. It is not the scorecard:
scorecard exceptions suppress findings, accept wildcards, and are capped at
`warning` by default, so they cannot carry consent.

```nix
approvals."logging/vector" = {
  hostPath.paths = [ "/var/log" ];
  runAsRoot = true;
};
approvals."vpn/tailscale".capabilities.add = [ "NET_ADMIN" ];
```

- Approvals match exactly: an instance, a control, and for hostPath the paths.
- An approval nothing uses is reported, so approvals do not outlive their
  workload.
- No cluster setting can lower an approval failure to a warning, the same
  class as `podSecurity.*` findings today (`scorecard.nix:1146`).
- **This is the same concept as doc 193's grants.** A platform cluster's
  grant to a consumer is an approval whose holder is the consumer. In a
  consumer cluster, the platform interface supplies the approvals
  (`eval/consumers.nix:547-558` already stamps the level today), and the
  consumer cannot widen them.

### 3.4 Enforcement backends

The approved controls are enforced by whichever mechanism the target has. The
target fact already exists, `cluster.capabilities.podSecurityEnforcement`
(`kix/lib/modules.nix:523`), and nothing reads it yet.

1. **Namespace labels (first backend).** Kix labels every namespace it owns
   with the level its approved controls need, pins `enforce-version` to the
   Kubernetes version `pod-security.nix` implements (or the build check and
   admission drift apart on an upgrade), and sets `warn` and `audit` to the
   cluster floor.
2. **Generated admission policy (second backend).** A
   `ValidatingAdmissionPolicy` per approval enforces what levels cannot:
   hostPath paths, host network without privileged, single capabilities
   such as `NET_ADMIN` without privileged, and one workload rather than a
   whole namespace. Doc 193 needs this for virtual-cluster grants. It
   comes after labels because every conformant cluster has Pod Security, and
   the policies need tests against each spec version.
3. **Targets with their own mechanism.** Inside a virtual cluster, vCluster
   sets one level and reverts relabels (doc 192), so the inner build checks
   against the cluster contract's `podSecurity` fact. OpenShift has security
   context constraints. API server exemptions are invisible to Kix, so
   "unknown" warns.

### 3.5 Pods created at runtime

An operator creates pods where its custom resource lives, such as database
pods, VM launchers and backup helpers. The operator's contract publishes the
controls those pods break, so the consumer's namespace derives its need from
the dependency, and the approval names the consumer. Without this, the
`restricted` default refuses exactly these pods and the build sees nothing.

### 3.6 Namespaces Kix does not own

Kix renders a Namespace for every namespace with an instance, including
`kube-system`. The distribution's own pods (kube-proxy, CSI drivers) live
there. Kix never derives a label for a distribution-owned namespace; the
cluster must set one explicitly, or leave it unlabelled with a warning. One
namespace per privileged workload is the right push elsewhere, but some
platforms admit node-critical priority only in `kube-system`
(`modules.nix:556`).

### 3.7 The floor

A cluster option sets the level that needs no approval, default `baseline`.
Doc 115's `cluster.podHardening.profile` is the same knob and should be one
option. A cluster that sets `restricted` approves each root container too.

## 4. Options considered

| Option | Why not chosen |
|---|---|
| Namespace level as the declaration (this doc's first draft) | Lossy: `baseline` also allows privilege escalation, 13 capabilities and no seccomp; packages already claim `privileged` to cover hostPath. A level is a backend output, not a need. |
| Generated admission policy as the only mechanism | Precise, but late refusals, a test burden per spec version, and some targets lack it. Kept as the second backend. |
| Per-instance approvals checked only at build time | Do not reach runtime pods (vCluster, operators). |
| Packages keep approving, with a lock that stops when an upgrade adds a risk | Keeps consent with the package author. Exact approvals make the lock unnecessary: a new need fails the build. |

## 5. What breaks

- Every package with `meta.unsafe` or `meta.podSecurity` moves to declared
  controls. cilium, smartctl-exporter and grafana declare no level today, so
  their change is in the package as well as the cluster.
- Every cluster that runs such a package adds approvals. `error`: the build
  names each one.
- Every namespace Kix owns gets an `enforce` label. A runtime-created pod that
  needs more, with no published need, is refused at its next restart. That is
  `silent`. The record says how to look: `kubectl label --dry-run=server
  --overwrite ns <ns> pod-security.kubernetes.io/enforce=<level>` lists
  current pods that would fail. It misses pods not running now, and
  enforcement never evicts: a Deployment is accepted and its ReplicaSet fails
  later.
- An inactive optional instance stops widening its namespace's level. Today it
  does (`eval/cluster.nix:230-235` reads every merged instance), which is a
  bug.

## 6. Order of work

1. Fix the inactive-instance bug.
2. The declaration in spec terms, as a function of `config`; per-instance
   checks of rendered pods against it; derived levels. Custom scorecard rules,
   which receive `meta`, get the resolved form.
3. The approvals section, the refusal that names an approval, and unused
   approvals. Retire `meta.unsafe`, `meta.podSecurity` and the scorecard grant
   path.
4. The label backend: every owned namespace labelled, `enforce-version`
   pinned, the floor option merged with doc 115's profile, distribution
   namespaces explicit.
5. Operator contracts publish the needs of the pods they create.
6. Packages: every holder of `meta.unsafe` or `meta.podSecurity`, then vcluster
   offers privileged tenants.
7. The admission policy backend, starting with hostPath paths, host network
   without privileged, and single capabilities, which log agents,
   node-exporter and VPN agents need. Doc
   193's grants use it.

## 7. Open questions

1. **Spelling.** `meta.needs` and `approvals."<ns>/<name>"`, or reuse doc 156's
   consumer grant syntax for both?
2. **Floor default.** `baseline` keeps ordinary root images working with no
   approval. `restricted` is safer and turns every root image into an
   approval. Which default does Kix want to stand behind?
3. **RBAC list.** Which RBAC reaches count as risks in the first version?
4. **Ephemeral containers.** `pod-security.nix` skips them; admission checks
   them. Does `kubectl debug` need an approval path?
