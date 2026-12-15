+++
kind = "error"
id = "K5870"
library = ["namespaces.<name>.podSecurity", "meta.podSecurity"]
packages = ["experimental/cilium", "experimental/smartctl-exporter"]
+++
Kix now enforces the `baseline` Pod Security level on every namespace it deploys a package into, and on every namespace the cluster declares in `namespaces`, unless an instance or the cluster sets another level. Before, such a namespace carried no level, and Kubernetes let any pod run there. The build now fails with `[K5870]` on a pod that uses host access outside `baseline`, such as the host network, privileged mode, a hostPath volume, or a capability outside the baseline set. To fix it, set `meta.podSecurity = "privileged"` in the package, or set `namespaces.<name>.podSecurity = "privileged"` in the cluster definition. `kube-system`, `kube-public`, `kube-node-lease`, and namespaces that hold only imports stay unlabelled. The `cilium` and `smartctl-exporter` packages now set `meta.podSecurity = "privileged"`.
