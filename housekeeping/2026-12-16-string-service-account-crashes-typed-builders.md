# 2026-12-16 · `kix/lib/scope/builders.nix` · A pod spec with `serviceAccount` set to a string crashes the typed workload builders.

`_expandServiceAccount` treats `serviceAccount` as a resource and reads `.namespace` and `.out.name` from it. Kubernetes still accepts `serviceAccount` as a deprecated string alias for `serviceAccountName`, and a pod spec copied from upstream may use it. Kix then stops with a raw Nix type error that names no field and gives no fix.
