+++
kind = "added"
packages = ["experimental/vcluster"]
library = ["kix.contracts.experimental.cluster"]
+++
New experimental package `vcluster` runs a vCluster virtual cluster (open-source build, 0.38.0) on the host cluster, one per instance. It publishes the new contract `kix.contracts.experimental.cluster`: the API server's in-cluster `endpoint`, a kubeconfig Secret in `credentials`, and `facts` about the inner cluster. At availability `none` the control plane is one replica on SQLite. At `pod` and above it is three replicas on three etcd members that the package deploys. Under default-deny network policy, tenant pods reach their own CoreDNS and API server. Traffic between tenant pods follows the NetworkPolicies written inside the virtual cluster.
