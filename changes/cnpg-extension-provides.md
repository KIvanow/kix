+++
kind = "error"
packages = ["cnpg-cluster"]
id = "K6279"
remove-in = "0.14"
+++
`cnpg-cluster` replaces `version` on each `extensions` entry with `provides`, which lists every extension the image holds with its version, so one image can provide several extensions. Kix stops the build when an entry still sets `version`. Write `provides = { vector = "0.8.5"; }` in place of `version = "0.8.5"`, keyed by the name you pass to `CREATE EXTENSION`. The entry's `name` now names only the image volume and its folder under `/extensions`, so you can keep it or rename it, for example to the image name.
