+++
kind = "fixed"
packages = ["cnpg-cluster"]
+++
`cnpg-cluster` now refuses at build time an `extensions` name that CloudNativePG rejects: one longer than 59 characters, or one that starts or ends with `-` or `_`. Before, the Cluster failed when it was applied. It also refuses an extension that two images provide, and a path that is empty or contains `..`.
