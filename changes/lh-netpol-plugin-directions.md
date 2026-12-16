+++
kind = "fixed"
+++
A platform cluster with `consumers` and `networkPolicy.directions = "egress"` no longer writes ingress policies for the Services it grants to consumer clusters. Previously, each such policy isolated the Service's pods for ingress, so only the consumer namespaces could reach them, although Kix enforced no other ingress.
