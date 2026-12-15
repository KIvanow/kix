# 2026-12-04 · `changes/0.10.0/`, `changes/0.11.0/` · No released change record sets `remove-in`, so `change-records.py due` lists nothing.

About 76 ids from released records still appear in error code under `kix/` and `cli/`: 75 from 0.10.0 and `K3665` from 0.11.0. Some are refusals of an old name, which should leave after one minor release. Many are permanent errors that carry the id of the change that added them, such as the `*-k8s-range` checks. Nobody has sorted one kind from the other, so the release check cannot name what is overdue. To list them, load the records with `change_records.load` and print each released record whose id is in `ids_in_source(root)`.

- Hit again 2026-12-15 while removing the K6417, K4732 and K5132 refusals. Making `due` list every `error` record without `remove-in` one minor release after it shipped lists 95 records for 0.13, most of them permanent checks, so `release 0.13` would refuse until each is marked. The script cannot tell a refusal from a permanent check without a field that says which.

Decision required from Adam: either add a field such as `permanent = true` and have `check` require every new `error` record to set it or `remove-in`, then sort the 95 old records once; or keep `due` as it is and set `remove-in` by hand on each refusal found in the sort.
