+++
kind = "fixed"
+++
Build errors from `scope` resource builders, resource validation checks, and `kix.expose` now report the instance being built, along with its package for built-in packages. In `kix check -o json`, these errors now set `instance` and `package`, and `message` no longer starts with the instance name. Previously, resource builders omitted `package`, and `kix.expose` and pod reference checks put the instance name in `message` instead of setting those fields. Checks on resources built through `scope.forNamespace` also reported the target namespace instead of the instance's own namespace.
