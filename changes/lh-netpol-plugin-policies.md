+++
kind = "changed"
+++
On the `kind` flavor with `networkPolicy.enable = true`, the CoreDNS policies are renamed from `coredns-egress` and `coredns-ingress` to `kind-coredns-egress` and `kind-coredns-ingress`, matching the `k3s` and `rke2` flavors. They now belong to the cluster rather than the `platform-dns` instance, so workloads that use DNS no longer wait for them during a deploy. The first deploy after the upgrade creates the new policies and deletes the old ones. On a platform cluster with `consumers`, the ingress policy for each granted Service (`kix-consumer-<consumer>-<instance>`) now comes from the cluster's network policy enforcer, so with Cilium it is a `CiliumNetworkPolicy` instead of a `NetworkPolicy`, and it carries `kix.run/derived-by = "netpol"`.
