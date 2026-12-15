# 2026-12-15 · `kix/lib/eval/cluster.nix` · Pods in a cluster processor's output skip both Pod Security checks.

`clusterHookResources` belong to no instance, so `podSecurityAssertions` neither checks them against an instance's `approve` nor against their namespace's level. No cluster processor returns a pod-creating kind today, but a module that added a DaemonSet would get past the approval check. Refuse pod kinds in cluster-processor output, or check them against `cluster.podSecurity` with no approvals.
