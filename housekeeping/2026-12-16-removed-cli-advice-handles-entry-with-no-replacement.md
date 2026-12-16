# 2026-12-16 · `cli/kix-cli/src/removed.rs` · `Removed::advice` handles a removal with no replacement, and no entry has ever had one.

Every removed command and flag sets `new`, so the `if !new.is_empty()` branch and the matching "advice is empty" arms of `message` and `refusal` never run. Once the overdue refusals are gone the tables are empty and the whole type waits for its next user. Untested branches like these drift from the text the next refusal needs.
