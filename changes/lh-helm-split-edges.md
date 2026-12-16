+++
kind = "changed"
library = ["scope.helm.importChart", "kix.helmChart"]
+++
Every workload a Helm chart renders now gets the conservative network-policy edge analysis that before applied only to chart workloads with `deps`. This matters only when `patchResources` adds a dependency to a chart workload that has no `deps`.
