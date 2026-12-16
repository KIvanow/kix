+++
kind = "fixed"
+++
A workload whose own `topologySpreadConstraints` match the ones Kix would derive is now treated as placed by its author, like any other workload that sets its own constraints. Kix no longer adds a PodDisruptionBudget for it, and warns with `library.spreadWithoutDisruptionBudget` when no PodDisruptionBudget in the instance selects its pods.
