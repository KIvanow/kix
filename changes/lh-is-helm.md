+++
kind = "error"
id = "K9719"
library = ["scorecard.levels", "scorecard.exceptions"]
remove-in = "0.14"
+++
Kix no longer gives the warning `library.helmConnectionsUnverified`. Edge analysis already counts every Service a chart workload names as a connection, and the warning offered no fix. Remove `library.helmConnectionsUnverified` from `scorecard.levels` and `scorecard.exceptions`: a setting that still names it stops the build with `[K9719]`. Kix also no longer reads `meta.isHelm`, so a package that sets it builds as before and can drop the key.
