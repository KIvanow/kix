# 195: Library health review and clean-up

**Status:** Accepted, in progress. Adam asked for the whole programme on 2026-12-15 and lets the work merge without a review from him.
**Related:** `kix/lib/architecture.md`, `.claude/rules/versioning.md`

## 1. What the review found

Five reviewers read all of `kix/lib` on 2026-12-15 (commit 1c2755bd6), one
area each, against the same checklist. Each scored its area 3 on a scale
where 1 is clean and 5 is badly tangled.

| | 1 Sep 2026 | 15 Dec 2026 |
|---|---|---|
| Library code, lines of Nix outside `tests/` | 13,000 | 37,000 |
| Library tests, lines | 1,600 | 74,000 |
| `architecture.md` | 17 KB | 66 KB |

The design itself holds: sealing with `builtins.toFile`, string context as
the dependency graph, facts as a second context channel, the resolver
ladder, the hook contract, the one error record, `mkContract`, and the data
table in `core/kind-facts.nix`. Comments are in good shape. None cites a pull
request or an issue.

The drift has one main cause. When a feature needed a decision the library
already made, it often made the decision again where it was working, instead
of extending the code that owned it. The copies then drifted apart. The
same pattern shows in the documentation: `architecture.md` gained a sentence
per feature, and some rows of its file table are now 400 words long.

### 1.1 Patterns

- **One decision, several owners.** A custom kind's declaration is checked
  in three or four places. Each dependency is resolved three times. Three
  walkers read the objects a pod spec refers to. Two lists say which API
  groups are built in, and they disagree. "Runs as root" has three
  definitions. Two pieces of code decide who provides DNS. Three helpers
  merge a user's overrides with keys a package owns, each with its own
  options.
- **God functions.** `buildCluster` is one `let` of about 1,760 lines with
  nine policy checks written into it and forced by an 11-deep `seq`.
  `importChart` is about 850 lines. Four workload builders were copied from
  one another and their checks have drifted apart.
- **Plugin edges.** Network policy is also decided in four places under
  `eval/`. Availability is a plugin in name only. `core/error.nix`, in ring
  0, imports the rule registry, which imports a file of the netpol plugin.
- **Attributes beside the manifest.** A sealed resource carries about 26
  attributes, and a leading `_` does not mean private.
- **Ways to report a problem.** About 25 mechanisms, including eight ways to
  stop the build and nine ways to set or waive a finding's level.
- **Leftovers.** Refusals from 0.10 with no `remove-in`, exports with no
  callers, and a legacy form of `operandPolicy` that no caller uses.

### 1.2 Bugs the review found

1. A Helm chart that renders a CronJob fails to build (`helm.nix:690` routes
   by `selectorKinds`, and the raw-workload refusal uses `builtKinds`).
2. A `scorecard.exceptions` entry that names an object, instance, owner, or
   container never matches a namespace or cluster finding.
3. `eval/validate-crds.nix` and `core/api-groups.json` disagree on which API
   groups are built in.
4. The option-contract error points to a docs page that does not exist.
5. Phase 1 evaluates every instance's options at availability `none`, and
   function-shaped config injections read that config.
6. With the scorecard off, the cluster's level settings and a package's
   declared warning levels do not apply, though they are still checked.
7. `reliability.volumeHasSource` and three other checks for objects that
   Kubernetes rejects, or that do nothing, only warn by default.
8. Builder errors inside `scope.forNamespace` name an instance that does not
   exist, several validators put the instance only in the message text, and
   six `kix.expose` errors name no instance.

## 2. Plan

Work goes in waves. A refactor in waves 2 and 3 keeps every manifest the
same: the `homelab-kind` manifest directory must keep its store path, and
the Change kind check must report no changed cluster. A change that alters
output ships on its own with a change record. Structural pull requests get
one red-team review for strategic fit.

Status: `[ ]` open, `[x]` merged (with the pull request), `[-]` dropped
(with the reason, and a housekeeping entry if the problem stays).

### Wave 1: bugs

- [ ] W1.1 Helm CronJob route: route by `builtKinds`, take the template path
  from `core/workload-kinds.nix`, add a test.
- [ ] W1.2 Scorecard targets: one rule evaluator for all four subjects, so
  namespace and cluster findings resolve with their full target. Flatten
  the rules once per cluster.
- [ ] W1.3 Option-contract error: correct the docs link, one copy of the text.
- [ ] W1.4 One table of built-in API groups, read by `validate-crds.nix`,
  `core/facts.nix`, and the CLI's `is_known_api`.
- [ ] W1.5 Errors name the right instance: builders and validators fail
  through the scope's `fail`; `kix.expose` and the other vocab helpers that
  have `scope` use `scope.fail`.
- [ ] W1.6 Level settings apply with the scorecard off. One
  `scorecardEnabled` in the cluster context.

### Wave 2: clean-up that changes no manifest

- [ ] W2.1 Remove leftovers: the `who` and `what` refusals (K6417, K0998),
  K4732, `kix.kixCRDs` (K5132), the `spec` form of `operandPolicy`, dead
  exports (`resourceId`, `packageLabels`, `_injectMounts`, internals under
  `kix.*`), and dead keys in `helpers.instancePartResources`. Make
  `change-records.py due` list an `error` record without `remove-in` once a
  minor release has passed.
- [ ] W2.2 Shared helpers in `eval/`: instance keys, store-path keys,
  `dedupeByPath`, one closure walk, `packageLib.isImport`, `util.groupOf`
  everywhere, one list of network-policy kinds, one owner for the build
  arguments the library supplies, `peekedMetas` passed down.
- [ ] W2.3 Split `vocab/compose.nix` by topic, with explicit exports and
  `vocab/default.nix` as the only aggregator. Break the vocab and contracts
  import cycle. Build the three `kix` sets (packages, cluster functions,
  cluster modules) from one list, and remove the package-level `kix.mkEnv`.
- [ ] W2.4 Comment and description rot (list in the reviewers' reports).
- [ ] W2.5 Flavors: a `platform-storage` helper, shared GKE code, kind's
  CoreDNS intents through `intents.coredns`.

### Wave 3: structure

- [ ] W3.1 Split `buildCluster`: one file per cluster check returning
  assertions, one `checks` list in place of the `seq` tower.
- [ ] W3.2 Hand phase-1 results forward: resolve availability and the
  package's `kix` before phase 1, evaluate the config once, keep the
  `resolveArg` records, one owner for the DNS provider and its root, one
  deploy-root field on instance views.
- [ ] W3.3 One kind declaration (`declareKind`) that validates once, used by
  `scope.mkCRD`, `mkCRDRef`, and charts, out of `core/resource.nix`.
- [ ] W3.4 One pod-workload builder for Deployment, StatefulSet, DaemonSet,
  Job, CronJob, and chart workloads, and one sealer for namespaced and
  cluster-scoped objects. `core/pod-spec.nix` becomes the one reader of pod
  references.
- [ ] W3.5 Network policy inside the plugin: one enforcer lookup, consumer
  ingress through the enforcer, instance `platformIntents` moved to the
  plugin. Trim the enforcer contract.
- [ ] W3.6 Build metadata in one `_build` record on each resource.
- [ ] W3.7 Ring 0 without the rule registry.
- [ ] W3.8 Diagnostics: scorecard errors raised as records, change ids in
  `id` only, guard-natured rules moved to `validation.*`, one owner for
  "runs as root", flags that serve one rule removed.
- [ ] W3.9 `helm.nix` split, one wrapper, one "comes from Helm" signal.
- [ ] W3.10 Availability: say what is core, keep spread and disruption
  budgets in the plugin, one owner of the default.
- [ ] W3.11 The quota check moves to `eval/`; `kix.usage` stays in vocab.
- [ ] W3.12 One module for the reservation rules of `mergeGuarded`,
  `mergeEnv`, and `mergeArgs`; one route builder in `kix.expose`.

### Wave 4: documents

- [ ] W4.1 Rewrite `architecture.md` as a short map, with detail moved into
  file headers. Update the skills and reference pages the waves touched.

## 3. Decisions taken

Recorded as the work goes.
