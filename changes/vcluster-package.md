+++
kind = "added"
packages = ["experimental/vcluster"]
library = ["kix.contracts.experimental.cluster"]
+++
New experimental package `vcluster` runs a vCluster virtual cluster (open-source build, 0.38.0) on the host cluster, one per instance. It publishes the new contract `kix.contracts.experimental.cluster`: the API server's `inClusterEndpoint`, a kubeconfig Secret in `credentials`, and `facts` about the inner cluster, including its Kubernetes version and cluster domain. The `store` option chooses the control plane's store: `sqlite` (the default) runs one replica at availability `none`, and `etcd` runs three replicas on three etcd members that the package deploys, at `pod` and above. The build refuses any other pairing, because vCluster copies no data between stores. Under default-deny network policy, tenant pods reach their own CoreDNS and API server. Traffic between tenant pods follows the NetworkPolicies written inside the virtual cluster.
