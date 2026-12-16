+++
kind = "silent"
library = ["meta.roles"]
+++
Workloads now wait only for the instance that claims the `dns` role before they deploy. An instance named `dns`, or one with the alias `dns`, no longer counts as the cluster's DNS unless its package sets `meta.roles = [ "dns" ]`. If your cluster's DNS comes from a custom package or an import without that role, add `roles = [ "dns" ]` to its `meta` or to `kix.mkImport`. Until you do, workloads deploy without waiting for DNS, and the build warns that the cluster has no DNS instance. Packages and flavors that ship with Kix already claim the role.
