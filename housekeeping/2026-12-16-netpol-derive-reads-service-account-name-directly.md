# 2026-12-16 · `kix/lib/plugins/netpol/derive.nix` · Network policy derivation reads `serviceAccountName` from the pod spec by itself.

The derivation takes `serviceAccountName or "default"` straight from each workload's pod spec. `kix/lib/core/pod-spec.nix` already lists a pod spec's references, the ServiceAccount among them. Two readers of one field can disagree, for example on a ServiceAccount from another namespace or on the default. The derivation could read the pod-spec references instead.
