+++
kind = "silent"
+++
A workload whose own `topologySpreadConstraints` match the ones Kix would derive no longer gets a PodDisruptionBudget from Kix. Kix now treats these constraints as written by the package author, the same as any other constraints a package sets. When no PodDisruptionBudget in the instance selects the workload's pods, Kix warns with `library.spreadWithoutDisruptionBudget`. If you see this warning after upgrading, add a PodDisruptionBudget for the workload, or remove its `topologySpreadConstraints` so Kix derives both again. None of the packages that ship with Kix are affected.
