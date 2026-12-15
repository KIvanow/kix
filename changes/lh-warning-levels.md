+++
kind = "silent"
library = ["scorecard.enable", "scorecard.levels", "scorecard.exceptions", "scorecard.maxDefaultLevel", "meta.warnings"]
+++
`scorecard.enable = false` now turns off only the scorecard rules and the scorecard report. Before, it also made Kix ignore the levels and exceptions you set for `library.*` and `package.*` warnings, and the level a package declares in `meta.warnings`, so every such warning was listed as a warning. Now those settings apply with the scorecard on or off. If a cluster turns the scorecard off, check its `scorecard.levels`, `scorecard.exceptions`, and `scorecard.maxDefaultLevel`: a warning set to `error`, or one a package declares at `error` while `maxDefaultLevel` is `error`, now fails the build, and a warning set to `off` or `info`, or accepted by an exception, no longer appears in the build output. To keep the old result, remove those settings.
