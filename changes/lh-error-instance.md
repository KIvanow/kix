+++
kind = "fixed"
+++
Errors that the resource builders, their checks, and `kix.expose` raise while a package builds now name the instance that raised them and its package. Before, some of these errors named no instance, and an error raised in a scope from `scope.forNamespace` named an instance in the other namespace that does not exist. In `kix check -o json` these errors now carry the `instance` and `package` fields, and their messages no longer start with the instance name.
