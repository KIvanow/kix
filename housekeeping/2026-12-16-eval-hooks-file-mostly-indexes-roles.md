# 2026-12-16 · `kix/lib/eval/hooks.nix` · The file named for hooks mostly holds the role and annotation-domain lookups.

Of its 286 lines, about 60 collect and check hooks (`collectHooks`, `channelResultKeys`, `runChecks`). The rest build the role index, find a role's provider, check `cluster.roles` bindings, and index annotation domains. A reader who looks for role resolution does not think to open `hooks.nix`, and a reader who opens it for hooks has to skip most of it.
