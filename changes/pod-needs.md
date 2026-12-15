+++
kind = "added"
library = ["scope.createdPods"]
+++
No action is needed; existing packages and clusters build without changes. Packages can now document why a workload's pods use privileged or host-access settings such as `hostPath`, `hostNetwork`, `privileged`, added Linux capabilities, or running as root. Pass `needs = { hostPath = "<reason>"; }` on a workload builder call (or `scope.mkResource` for built-in pod kinds), or `needs."<Kind>/<name>"` on `scope.helm.importChart` and `kix.helmChart`. For pods an operator or controller creates at runtime, declare those settings and reasons with `scope.createdPods` in `build`. Kix omits `needs` from rendered manifests and fails the build if a reason is empty, uses an unknown key, or names a setting the workload's pod template does not use.
