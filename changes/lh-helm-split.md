+++
kind = "error"
library = ["kix.wrapHelmResource", "scope.helm.wrapHelmResource"]
id = "K5369"
remove-in = "0.14"
+++
Remove any use of `kix.wrapHelmResource` or `scope.helm.wrapHelmResource` from cluster definitions and packages. Reading either one now fails evaluation with `[K5369]`. The function wrapped a single chart object and skipped the settings that `importChart` applies to every object. To get chart objects, render the chart with `scope.helm.importChart` and take the objects from the result. To get only the chart's CustomResourceDefinitions, use `scope.helm.importChartCrds`.
