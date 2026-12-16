+++
kind = "error"
id = "K4799"
library = ["instances.<namespace>.<instance>.platformIntents", "out.netpol"]
remove-in = "0.14"
+++
Move any `platformIntents` set on an instance to `networkPolicy.platformIntents`, giving each entry a name that is unique in the cluster and a `namespace`. Kix no longer reads `platformIntents` on an instance and stops the build with `[K4799]` when one sets it. If you wrote your own network policy enforcer (a package or import with `network-policy-enforcer` in its roles), add `mkNamespaceIngressRule { namespaceLabels, ports }` to its `out.netpol`: it returns an ingress rule that admits every pod in the namespaces carrying those labels, on the given Service ports. Without it, a cluster with `networkPolicy.enable = true` stops with `[K4799]`. An enforcer no longer has to provide `portsToCilium`, `mkEndpointSelector`, or `mkExternalEgressRule`.
