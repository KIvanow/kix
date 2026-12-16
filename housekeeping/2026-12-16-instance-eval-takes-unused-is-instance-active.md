# 2026-12-16 · `kix/lib/eval/instance.nix` · The instance evaluator takes an `isInstanceActive` argument that it never reads.

Its comment says import instances read it for `extraDeps`, but nothing in `eval/instance.nix` uses it, and deadnix reports it. Callers still compute and pass it. Either the import code moved elsewhere and the argument should go, or a check that should use it was lost.
