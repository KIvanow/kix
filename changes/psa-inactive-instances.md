+++
kind = "fixed"
+++
If a build now fails `podSecurity.level` in a namespace with an unused `optional = true` instance, update the pod or container fields listed in the error, set `meta.podSecurity` on the failing instance's package, or move that instance to another namespace. Kix now ignores unused `optional = true` instances (those that no deployed instance depends on) when deriving a namespace's `pod-security.kubernetes.io/enforce` label from `meta.podSecurity`. Previously, an unused optional instance's `meta.podSecurity` could set or widen that label (for example, to `privileged`) even though Kix deployed nothing for it. It could also fail the build when `namespaces.<name>.podSecurity` set a stricter level.
