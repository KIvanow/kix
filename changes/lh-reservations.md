+++
kind = "fixed"
library = ["kix.mergeGuarded", "kix.mergeEnv", "kix.expose"]
+++
When a user's option overrides a value that a package sets itself, the error from `kix.mergeGuarded` and `kix.mergeEnv` now ends by explaining that `partsOverlays` can still change the built resource, as `kix.mergeArgs` errors already did. `kix.expose` now reports the instance for two more errors: a `paths` entry with a `pathType` that Gateway API has no equivalent for, and a Service without a port. With a Gateway, a `paths` entry without a port now gets the same error that it gets with an Ingress.
