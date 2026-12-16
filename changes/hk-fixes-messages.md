+++
kind = "changed"
+++
Pod Security errors name the instance once, at the start of the error. The `podSecurity.approve` and `podSecurity.level` messages now say `approve` instead of `instances.<namespace>.<name>.approve`, and a missing approval begins with "This instance needs cluster approval". Its record in `kix check -o json` now sets `package`. The `Set:` line still gives the full `instances.<namespace>.<name>.approve` path to copy. The availability error and the `library.availabilityUnverified` warning now name the setting as `instances.<namespace>.<name>.availability`; before, they put a `/` between the namespace and the name.
