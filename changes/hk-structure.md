+++
kind = "changed"
library = ["scope.mkCR", "scope.mkResource"]
+++
When a custom resource sets `factBehavior` or `usesAtLeast` itself and its kind declares one too, the resource's own value now wins over the kind's. Before, the kind's value won. `readiness` already worked this way. `cluster.factBehavior` still overrides both.
