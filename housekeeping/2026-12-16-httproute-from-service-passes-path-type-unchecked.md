# 2026-12-16 · `kix/lib/vocab/expose.nix` · `kix.httpRoute.fromService` writes any `pathType` into the HTTPRoute unchecked.

`kix.expose` maps a `paths` entry's `pathType` through `gatewayPathType`, which turns the Ingress names `Prefix` and `Exact` into Gateway API values and refuses others. `httpRoute.fromService` skips that step and copies its `pathType` argument as is. An author who passes `pathType = "Prefix"`, the Ingress spelling, builds without a warning, and the API server rejects the HTTPRoute at deploy.
