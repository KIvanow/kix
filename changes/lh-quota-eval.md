+++
kind = "fixed"
+++
The `[K9285]` quota errors now give their advice on a `Fix:` line, like other Kix errors, instead of a closing "To fix this" sentence, and no longer start with `kix:`. Kix now reads the `K9285` id from the error itself rather than from the message text. An invalid value in a `kix.usage` helper, such as `kix.usage.add [ { "requests.storage" = "lots"; } ]`, now also comes with a `Fix:` line.
