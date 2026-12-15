+++
kind = "added"
library = ["scope.createdPods"]
+++
Packages can now give a reason for each control a workload's pods use that gives them access to the node, such as a hostPath volume, host networking, `privileged`, an added capability, or running as root. Kix reads these controls from the rendered pod template. Write `needs = { hostPath = "<reason>"; }` on a workload builder call, or `needs."<Kind>/<name>"` on `scope.helm.importChart` and `kix.helmChart`. For pods an operator creates at runtime, which Kix never renders, declare their controls with `scope.createdPods` in `build`. The build fails when a reason names an unknown control, is empty, or names a control the pods do not use. Nothing else changes yet: Kix does not ask a cluster to approve these controls.
