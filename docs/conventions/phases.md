# Phases

**A commit belongs to one phase.** The spec, the design and the code are decided in that order,
and each by its own step — so a commit says which one it is, and touches nothing else.

| Commit | May touch |
|---|---|
| `spec: …` | `features/` |
| `arch: …` | `docs/architecture/` and `docs/adrs/` |
| anything else | everything except those |

A repository that puts the ticket first keeps it: `PROJ-12: spec: …` and `[PROJ-12] spec: …` are
`spec:` commits too.

A requirement that turns out wrong while building is fixed, not worked around: it becomes its own
`spec:` commit, where the driver sees it.

A merge is held to it for what its conflict resolution changed. Git cannot show that for a merge of more than
two branches at once, so merge them one at a time.

`pre-push` refuses a pushed commit that touches files outside its phase — `FEATURES_DIR`,
`ARCHITECTURE_DIR` and `ADRS_DIR` if yours live elsewhere, `ALLOW_PHASE=1` to override.
