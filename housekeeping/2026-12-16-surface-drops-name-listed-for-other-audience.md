# 2026-12-16 · `kix/lib/surface.nix` · A builder that defines a name listed only for another audience loses it without an error.

`select` refuses a name in `own` that `audiences` does not list at all. A name that `audiences` lists, but for another audience, passes that check, and `select` then leaves it out of the set. A helper added to the cluster library's `own`, but listed as `packages` only, disappears from `kix` with no message. `select` could refuse any name in `own` that is not listed for the audience it builds.
