# 2026-12-16 · `kix/lib/eval/cluster.nix` · The first package pass also runs inactive optional instances, so their availability is checked.

`phase1Instances` calls `callPackagePhase1` with the resolved availability for every instance, active or not, and `checkDepsKeys` reads every instance's result. An optional instance that nothing activates, with an availability override above what the cluster's substrate allows, can therefore stop the build although it deploys nothing.
