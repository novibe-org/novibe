# Gherkin

**One `Feature:` per file, and every feature carries an `@id:`.** A plan, a backlog or a portal
refers to features by that id, never by path, so a file can be renamed or its scenarios moved
without breaking every reference to it.

**No comments in a feature file.** What a scenario means belongs in the `Feature:` narrative,
which is prose by design and is what a reader and any renderer both show. Where a scenario came
from is a tag, which can be queried and linted; a comment can be neither.

**No solutions in the spec.** A scenario says what someone can do and what they get, not which
button they press or which status code comes back. `no-restricted-patterns` refuses the words
that give a solution away — a starter list: a project whose product *is* an API drops the API
words from its copy.

The vocabulary is a small, fixed set, and a tag outside it fails the lint, so it cannot grow by
accident. Two of them answer different questions about a scenario — *where its proof runs* and
*why it is not running yet* — and they are orthogonal: a scenario may carry both.

| | |
|---|---|
| `@id:<key>` | identity, required on every feature — the planning tool's ticket, or a slug without one; a scenario planned on its own may carry its own |
| `@tier:ci` | its proof runs on every push: fast and deterministic, the inner loop and CI both pay for it |
| `@tier:on-demand` | its proof is infrastructure-bound (containers, an image build, a real terminal) — too slow or too heavy for every push, so it runs on demand, scheduled or before a release |
| `@backlog` | unwritten: no proof yet, future by declaration, not by absence; a project that names an `issue_tracker` in `.novibe.yml` writes a ticket instead |
| `@needs:<capability>` | written but blocked: the steps exist, only the host capability to run them is missing — `@needs:buildkit`, `@needs:pty` |

**Every scenario that has a proof carries exactly one tier** — on the scenario, its `Rule:` or the
feature, whichever fits; a scenario parked `@backlog` has no proof, so it needs none. The
[`scenarios` guard](../../.githooks/pre-push.d/scenarios.sh) checks this, that a parked scenario says why (`@backlog` *or*
`@needs:`, never both, and `@needs:` always names a capability), and — when the profile declares a
dry run — that a written scenario's steps are defined even while `@needs:` holds its execution
back. The tier is *where* a proof runs; the park reason is *why* it is not running yet; the
[cockpit](https://github.com/novibe-org/cockpit) reads both, so an on-demand proof last run
locally never reads as freshly green, and a scenario blocked on a capability never reads as
unfinished.

Add to `allowed-tags` what your project actually needs — where a rule came from, who owns it,
whatever you will really filter on. A rewrite needs several of its own, and the
`novibe-rewrite` plugin says what they are for.

## The linter

[`@novibe-org/gherkin-lint-plus`](https://github.com/novibe-org/gherkin-lint-plus), our fork of
[`krrish377/gherkin-lint-plus`](https://github.com/krrish377/gherkin-lint-plus):

```sh
npm i -D @novibe-org/gherkin-lint-plus
npx gherkin-lint-plus -c .gherkin-lintrc features
```

It carries `required-feature-tags`, `no-dupe-feature-tags` and `no-comments`, which the rest of
the flow depends on.

`pre-push` runs it when the linter is installed and there is a `features/` directory —
`FEATURES_DIR` if yours is elsewhere, `ALLOW_LINT=1` to override.
