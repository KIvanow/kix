+++
kind = "error"
id = "K1147"
permanent = true
library = ["scope.mkJob", "scope.mkCronJob", "scope.mkDeployment", "scope.mkStatefulSet", "scope.mkDaemonSet"]
+++
If a build fails with `[K1147]`, fix the reported pod reference. A Job built with `scope.mkJob` or a CronJob built with `scope.mkCronJob` now fails when a container's `livenessProbe`, `readinessProbe`, or `startupProbe` names a port that the container does not declare in `ports`, as Deployments, StatefulSets, and DaemonSets already did: declare the port with `kix.port`, or use a port number. Every workload builder now also checks the Secrets and ConfigMaps in projected volumes, as it already did for other volumes: a name must come from the resource's `.out.name` or from `kix.untrackedRef`, not a plain string, and the object must be in the workload's namespace.
