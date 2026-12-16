+++
kind = "error"
id = "K4515"
library = ["scorecard.levels", "scorecard.exceptions", "kix.rules"]
remove-in = "0.14"
+++
Remove `reliability.volumeHasSource` from `scorecard.levels`, `scorecard.exceptions`, and any rule set built from `kix.rules`. The rule is now the always-on check `validation.volumeHasSource`, which no setting changes. A setting that still names the old rule stops the build with `[K4515]`, and `kix.rules.reliability.volumeHasSource` fails with `attribute 'volumeHasSource' missing`.
