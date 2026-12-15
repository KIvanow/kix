# 2026-12-15 · `kix/lib/eval/instance.nix` · The check that refuses a PersistentVolumeClaim outside a package's root reads only the package's named parts.

`_rawClaimCheck` scans `_partResourcesFromParts`. A claim that a workload interceptor or an instance processor adds to an instance is not scanned, so it ships without the refusal. No hook adds a claim today. Scanning the instance's shipped resources minus its root would close the gap.
