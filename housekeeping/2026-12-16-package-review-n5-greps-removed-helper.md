# 2026-12-16 · `.claude/skills/package-review/SKILL.md` · Check N5's search pattern lists `mkEndpointSelector`, which no longer exists.

The N5 line of the grep table searches for `mkEndpointSelector`. No file under `kix/` defines or calls it now. The pattern still finds the other terms, so the check works, but a reviewer may think the helper is something to look for. `2026-10-02-operandpolicy-callers-repeat-intent-translation.md` names `netpol.mkEndpointSelector` too.
