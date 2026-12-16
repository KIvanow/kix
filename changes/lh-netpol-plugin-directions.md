+++
kind = "silent"
+++
A platform cluster with `consumers` and `networkPolicy.directions = "egress"` no longer writes ingress policies for the Services it grants to consumer clusters. Before, each of those policies limited ingress to the Service's pods to the consumer namespaces, although Kix enforced no other ingress. After the upgrade, any pod can reach those Services. To keep them limited to consumer namespaces, set `networkPolicy.directions = "both"`, which enforces ingress for every workload.
