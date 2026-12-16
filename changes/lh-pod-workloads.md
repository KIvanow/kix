+++
kind = "fixed"
library = ["scope.mkJob", "scope.mkHelmWorkload", "scope.mkClusterResource", "hooks.workloadInterceptors"]
+++
A Job built with `scope.mkJob` whose pod template label gives a `spec.selector.matchLabels` key another value now fails the build, as a Deployment does, instead of failing when Kubernetes rejects it at deploy. A workload from a Helm chart whose `spec.selector.matchLabels` its pod template labels do not carry now fails the build for the same reason. The `podSpec` that a `hooks.workloadInterceptors` hook returns for a CronJob now goes into `spec.jobTemplate.spec.template.spec`. Before, Kix wrote it to `spec.template`, a field CronJobs do not have, so Kubernetes dropped it. The built-in hooks return no `podSpec` for CronJobs. A cluster-scoped custom resource whose kind ends endpoint connections, such as an External Secrets `ClusterSecretStore`, now deploys after the cluster's DNS provider, as a namespaced one already did.
