+++
kind = "fixed"
+++
An optional instance that nothing switches on no longer sets its namespace's Pod Security level. Before, its `meta.podSecurity` could widen the `pod-security.kubernetes.io/enforce` label on the namespace, for example to `privileged`, even though the instance deployed no pods. The namespace now gets the level that its active instances need. If another workload in that namespace only built because of the wider level, the build now stops with the Pod Security error and names the field to change.
