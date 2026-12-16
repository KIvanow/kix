# 2026-12-16 · `kix/lib/eval/checks/pod-security.nix` · Pod Security errors name the instance twice.

Each record sets `instance`, which the CLI prints before the message, and the message then spells out `instances.<ns>.<name>.approve` again. The output reads as "shop/app: `instances.shop.app.approve` lists settings...". The setting path belongs in `clusterOption`, which the error format already has, and the message can then say "`approve` lists settings...".
