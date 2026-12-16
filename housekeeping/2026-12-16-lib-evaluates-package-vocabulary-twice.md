# 2026-12-16 · `kix/lib/eval/default.nix` · The evaluator imports the package vocabulary a second time instead of taking it from its caller.

`kix/lib/default.nix` builds `kixlib = import ./vocab { inherit lib; }`, and `eval/default.nix` builds its own with the same line. The two are separate values, so a change that makes the vocabulary depend on an argument has to be made in both places. `eval/default.nix` already receives `helm` from its caller and could take `kixlib` the same way.
