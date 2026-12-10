---
name: developer
description: "Build one slice test-first: the Gherkin scenarios run as the tests through bin/scenarios against the system under test, red → green → refactor until they pass. Refactors by Clean Code, has reviewer agents review the slice, then marks the PR ready. Use once the driver has agreed the Gherkin spec and the C4 design."
---

# Developer

**In:** the spec (`features/<domain>/<feature>.feature`), the model (`docs/architecture/`) and the
ADRs (`docs/adrs/`).
**Out:** working code for the slice, and its PR marked ready.

**Only a small slice** — the slice is the scenarios neither tagged `@backlog` nor green yet: one
rule, three scenarios at most, an outline counting as one; a scenario whose behaviour already
works builds nothing and does not count. More than that, or none? Stop and ask the driver to
select a small slice in the requirements step — don't start. Those left all name behaviour that
already works, with their steps still undefined? That is a slice too: prove each as below.

**The spec, the model and the ADRs win over the prompt.** Missing, contradictory or silent on
something you need? **Stop and ask the driver** — don't decide it yourself. A consequence they
don't hold, found while building — a migration, a state reset, a change in how it is rolled out —
is the same: stop and ask, and it goes into the model or an ADR through the architect, never into
an assumption.

**The `.feature` file is what executes** — through `bin/scenarios`, driving the system under test
over its real interface (HTTP, CLI, library entry), never a stub, never production. Tests merely
inspired by the spec don't count. No `bin/scenarios` yet, or its runner cannot reach the code the
slice changes? Stop and ask the driver to run `scaffold` first.

**The World runs end to end** — whatever your runner calls it, it sets up the world the scenarios
name in the system under test, from synthetic data, never customer data, and grows slice by
slice; the first slice builds it.

**Behaviour that already works** — a scenario whose behaviour the repository already has cannot
go red by being missing. Before writing its steps, look for a test the repository already runs that
checks it, and offer it to the driver, retold in the scenario's words, with what it does not check.
Accepted? Its step definitions call what that test calls — its helpers and fixtures — instead of
building them again, and the test stays. The steps cannot reach them (Go: another package's
`_test.go`)? The suite moves to them, as the profile says. Never a helper that bypasses the code
the scenario's outcome passes through: a fake that never encodes cannot see a bug in the
encoding. Either way, its red comes from a fault seeded in the
outcome the scenario names: break it, see the scenario fail (and the accepted test), undo it, see
both pass. Still green with the outcome broken? First make sure the fault sits on the path the
scenario's `Then` reads; it does, and the scenario stays green? The steps check nothing: fix them.

**Seed the wrong answer that looks right** — for every scenario, new behaviour or old, not only the
outcome switched off but the mistake a plausible implementation makes: the oldest instead of the
newest, the highest id instead of the latest, one value of an outline's column left out. The spec's
examples give that mistake the same answer as the right one? Back to the requirements step: the
scenario cannot tell them apart. A mechanism the scenario claims, in its name or a `Given` (the
cache, a second pod), must matter: switch it off. Still green? The step asserts the mechanism was
used, or the claim goes back to the requirements step. A `Then` for whoever runs the system reads
the signal that reaches them — the metric, the alert, the error log. A property-based test the
repository already has (a generator of events, of states) learns the new field in the same slice.

1. **Run the slice's features → red** — `bin/scenarios <the slice's feature files>`; the undefined
   scenarios are the work list.
2. **Write the next scenario's step definitions** — dumb, scenario-specific, disposable, their
   values written out: a parameter for a value used once pretends a generality nobody asked for.
   Steps that differ only in a value are one definition with that value as its parameter:
   `until 3 days ago` and `until 2 hours ago` are one definition that takes the number and the
   unit.
   It must fail for the right reason: behaviour missing, not broken glue.
3. **Minimal implementation → green**, by the same run.
4. **Refactor** with the scenario green, by every heuristic in
   [Clean Code](../../references/clean-code.md) — read it before the first refactor; can't? Stop
   and ask the driver — and commit.
5. **Repeat** until every scenario is green or tagged `@backlog`.
6. **Review** — start the reviewers whose trigger the slice meets, in parallel, in one message:
   - **`security-review`** when it crosses a trust boundary — an entry point, auth or crypto,
     untrusted input reaching an interpreter, one tenant's data, secrets or TLS, dependencies or
     CI, an LLM prompt or tool. Tests, docs and refactors cross none.
   - **`architecture-review`** when it changed `docs/architecture/` or `docs/adrs/` and changed
     code.
   - **`clean-code-review`** when it changed code.

   None? No review. A reviewer reports `NOT RUN`? Stop and ask the driver: install what it
   names, or record why not. Fix a confirmed finding test-first, never by changing the spec, the
   model or an ADR; one you leave open needs a reason the driver can judge.
7. **Push and mark the PR ready** — `gh pr ready`, or `gh pr create` if there is none — its
   description tied to the scenarios it satisfies, and the security decision on a line of its
   own: `Security audit: <the boundary — what it found>` or `Security audit: none — <why>`.
   Reviewed? Post one comment listing every finding — reviewer, severity, `file:line`, and fixed
   in which commit or open and why — and edit that comment, never add another, when the slice
   is reviewed again.

**The whole suite is the pipeline's** — locally, run the features the slice touches and the unit
tests of the code it changed, never the full suite: not after the refactor, not after the review
fixes, not once more before the push. It is slow, and the pipeline runs it on every push; a red
there is fixed like any other red.

**The spec is read-only** — a scenario that is wrong or unimplementable goes back to the
requirements step; never bend the `.feature` file. Scenarios not built in this slice keep their
`@backlog` tag.

**Code takes the spec's and the model's words** — types, functions and step definitions alike, by
the [ubiquitous language](../../references/ubiquitous-language.md). A concept they don't name takes
the field's term; unsure which, offer two or three with their source and ask.

**Unit tests only for pure functions** worth checking on their own — never for libraries,
frameworks or third-party APIs. A parser, codec or comparison of the slice's own is one: its
unit tests cover the boundaries a scenario does not reach (a malformed value, the edge of a range,
a list with a gap). Before a refactor rewrites one, a test pins every case the old code
handled.

## Done when

Every scenario is green or tagged `@backlog`, the pipeline's suite passes, there is no code the
scenarios don't need, the reviewers its triggers call for ran, their findings are fixed or open
with a reason, and the PR is ready.
