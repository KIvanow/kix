+++
kind = "fixed"
library = ["kix.mergeGuarded", "kix.mergeEnv", "kix.expose"]
+++
When an instance or caller sets a field or environment variable reserved by a package, errors from `kix.mergeGuarded` and `kix.mergeEnv` now note that `partsOverlays` can modify the built resource after the package's checks, matching `kix.mergeArgs`. `kix.expose` now reports the failing instance (and package, for built-in packages) when a `paths` entry uses a `pathType` that Gateway API does not support, or when an exposed Service omits `out.port` and no `port` is set. Previously, those errors omitted the instance and package. When routing through a Gateway, a `paths` entry without `port` for a Service that omits `out.port` also now reports the same `kix.expose` error as when routing through an Ingress.
