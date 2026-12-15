+++
kind = "fixed"
library = ["scope.helm.importChart", "kix.helmChart"]
+++
A Helm chart that renders a CronJob now builds. Before, `scope.helm.importChart` and `kix.helmChart` passed the CronJob to `scope.mkResource`, which refuses workload kinds, so the build failed. A chart CronJob now gets the same pod checks and network policy as the chart's other workloads. When network policy is on, its pod template must have labels, because the policy uses them to find its pods.
