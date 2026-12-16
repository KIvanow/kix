# 2026-12-16 · `kix/lib/scope/builders.nix` · Typed workload builders add `app.kubernetes.io/name` only to kinds that serve traffic, and nothing says why.

`appName` is set only when `serves` is true, so a Deployment gets the label and a Job or CronJob does not. The comment describes the rule but gives no reason. A reader cannot tell whether a Job without the label is a choice or an oversight, and a package author cannot rely on the label being there.
