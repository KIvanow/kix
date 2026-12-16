+++
kind = "error"
library = ["kix.mergeEnv"]
id = "K1058"
+++
In custom packages, fix each `owned` entry of `kix.mergeEnv` so that it sets either `from` or `reason`, but not both, and no attributes other than `vars`, `names`, `fix`, and `id`. `kix.mergeEnv` now checks its entries the same way `kix.mergeArgs` does, and fails the build with `[K1058]` if an entry has a typo such as `name` for `names`, which previously reserved nothing. An entry may now set `id` to a change record id, which starts the errors for its variables, as in `kix.mergeArgs`.
