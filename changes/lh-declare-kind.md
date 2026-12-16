+++
kind = "fixed"
library = ["scope.mkCRD", "scope.mkCRDRef", "kix.mkImport", "scope.helm.importChart"]
+++
Errors in a custom kind's declaration now name the instance that declares it. This covers an unknown argument to `scope.mkCRD` or `scope.mkCRDRef`. A wrong `readiness` or `factBehavior` on `scope.mkCRD` now names the declaration as `scope.mkCRD <plural>.<group> in <namespace>/<instance>`, as the other `scope.mkCRD` errors do. When a chart's `kinds` entry sets `holdsData` to a function that returns something other than true or false, the error for a custom resource built from the chart's CRD handle now names that `kinds` entry.
