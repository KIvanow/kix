+++
kind = "error"
library = ["kix.operandPolicy", "kix.attachCtxDeep", "kix.buildConfigInjections", "kix.buildResolutionIndex", "kix.discoverBuildDeps", "kix.evaluateImportInstance", "kix.evaluateInstance", "kix.helmTemplateDerivation", "kix.isClusterScopedKind", "kix.mkActivation", "kix.mkImportResource", "kix.mkManifest", "kix.mkPackageInstance", "kix.resolveDeclaredDeps", "kix.resolveDepTargets", "kix.resourceId"]
id = "K9152"
remove-in = "0.14"
+++
`kix.operandPolicy` no longer takes `spec`, a whole Cilium policy spec, and a call that passes it fails with `[K9152]`. Pass `selector` with the pod labels the old spec's `endpointSelector` matched, and `ingress` and `egress` rules built with `scope.networkPolicyEnforcer.netpol`. The Kix library also stopped exporting fifteen internal functions that no package or cluster definition used: `kix.attachCtxDeep`, `kix.buildConfigInjections`, `kix.buildResolutionIndex`, `kix.discoverBuildDeps`, `kix.evaluateImportInstance`, `kix.evaluateInstance`, `kix.helmTemplateDerivation`, `kix.isClusterScopedKind`, `kix.mkActivation`, `kix.mkImportResource`, `kix.mkManifest`, `kix.mkPackageInstance`, `kix.resolveDeclaredDeps`, `kix.resolveDepTargets`, and `kix.resourceId`. Reading one fails with `[K9152]`. Remove the reference, because nothing replaces them.
