# 2026-12-16 · `kix/lib/eval/cluster.nix`, `kix/lib/eval/checks/` · The cluster's own checks run inline in `buildCluster`, not through the `clusterProcessors` checks channel that plugins use.

The checks now live in `eval/checks/` (approve-only instances, pins, `factBehavior`, Pod Security, quotas, `holdsData`, shared objects, untracked references), but `buildCluster` still calls each one by hand. Some join the ordered list of checks that throw one at a time, and some join the assertions that are collected and reported together. `architecture.md` says new cross-cutting concerns belong in plugins, and `hooks.clusterProcessors` has a `checks` channel that none of these use. So there are two ways to add a cluster check and no rule for which to pick.

Decision required from Adam: which of these checks should become `clusterProcessors` hooks, and which stay core. `discussions/archive/195_lib_health.md` frames the clean-up.
