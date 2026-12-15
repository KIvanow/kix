+++
kind = "error"
id = "K5870"
library = ["namespaces.<name>.podSecurity", "meta.podSecurity"]
packages = ["experimental/cilium", "experimental/smartctl-exporter"]
+++
If a build fails with `[K5870]`, remove the pod or container setting listed in the error, or allow it by setting `namespaces.<name>.podSecurity = "privileged"` in your cluster definition. Kix now enforces the `baseline` Pod Security Standard (`pod-security.kubernetes.io/enforce: baseline`) on every namespace where it deploys a package, unless `namespaces.<name>.podSecurity`, a deployed package's `meta.podSecurity`, or a platform interface sets another level. Previously, those namespaces had no Pod Security label, so Kubernetes allowed any pod in them. Builds now fail with `[K5870]` when a pod there uses settings outside `baseline`, such as `hostNetwork`, a privileged container, a `hostPath` volume, or a Linux capability outside the `baseline` set. Kix leaves `kube-system`, `kube-public`, `kube-node-lease`, the namespaces in `networkPolicy.platformNamespaces`, and namespaces where it deploys no package unlabeled. `experimental/cilium` and `experimental/smartctl-exporter` now set `meta.podSecurity = "privileged"`.
