+++
kind = "error"
id = "K5870"
library = ["namespaces.<name>.podSecurity", "meta.podSecurity"]
packages = ["experimental/cilium", "experimental/smartctl-exporter"]
+++
If a build fails with `[K5870]`, remove the pod or container setting listed in the error, set `namespaces.<name>.podSecurity = "privileged"` in your cluster definition, or set `meta.podSecurity = "privileged"` on a package in that namespace. Kix now sets `pod-security.kubernetes.io/enforce: baseline` by default on namespaces where it deploys packages, unless `namespaces.<name>.podSecurity`, a deployed package's `meta.podSecurity`, or a platform interface sets another level. Kix leaves `kube-system`, `kube-public`, `kube-node-lease`, the namespaces in `networkPolicy.platformNamespaces`, and namespaces with no deployed packages unlabeled. Previously, namespaces without a Pod Security setting had no label, so Kubernetes allowed any pod in them. Builds now fail with `[K5870]` when a pod in one of those namespaces uses settings that `baseline` forbids, such as `hostNetwork`, `hostPath` volumes, privileged containers, or Linux capabilities outside the `baseline` set. `experimental/cilium` and `experimental/smartctl-exporter` now set `meta.podSecurity = "privileged"`.
