+++
kind = "error"
id = "K1515"
permanent = true
library = ["meta.roles", "meta.scope", "kix.mkImport"]
+++
Kix now refuses a package that claims a role in `meta.roles` and sets `meta.scope = "namespace"`, and a `kix.mkImport` that sets both `roles` and `scope = "namespace"`. A role has one provider for the whole cluster. Before, such a claimant still acted as that provider in every namespace, for example as the DNS that workloads in every namespace waited for, while its scope kept other namespaces from using it. Remove the namespace scope, or remove the role.
