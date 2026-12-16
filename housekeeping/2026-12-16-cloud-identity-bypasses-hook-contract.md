# 2026-12-16 · `kix/lib/scope/builders.nix` · Cloud identity is built into the resource builders because the workload hook cannot add pod labels or annotations.

The builders render a workload's cloud identity inline: the pod labels and annotations, the egress the identity needs, and the ServiceAccount side. `architecture.md` says cross-cutting features belong in plugins, but `workloadInterceptors` can change only the pod spec, so this feature cannot move. Each new identity feature adds more code to the builders.

Decision required from Adam: widen the `workloadInterceptors` contract to return pod metadata and workload annotations, then move cloud identity to a plugin, or keep it in the builders. The library review behind `discussions/archive/195_lib_health.md` lays out the option.
