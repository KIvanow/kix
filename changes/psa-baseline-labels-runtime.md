+++
kind = "silent"
library = ["namespaces.<name>.podSecurity"]
packages = ["grafana", "experimental/immich"]
+++
Namespaces that now enforce `baseline` also refuse pods that operators or controllers create at runtime, which the build cannot check. Kubernetes refuses them when they are created, and the operator reports the error in its logs or in the status of its custom resource. After you upgrade, check that the pods each operator creates start. If an operator's pods need more host access, set `namespaces.<name>.podSecurity = "privileged"` for its namespace. Each namespace also gets the label `pod-security.kubernetes.io/enforce-version`, set to the Kubernetes release whose rules the build check follows. The `initChownData` init container of `grafana` and `immich` now adds the `DAC_OVERRIDE` capability instead of `DAC_READ_SEARCH`, which `baseline` refuses.
