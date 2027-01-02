---
name: developer
description: "Build one slice test-first: the Gherkin scenarios run as the tests through the project's BDD runner against the system under test, red → green → refactor until they pass. Refactors by Clean Code, has reviewer agents review the slice, then marks the PR ready. Use once the driver has agreed the Gherkin spec and the C4 design."
---

# Developer

**In:** the spec (`features/<domain>/<feature>.feature`), the model (`docs/architecture/`) and the
ADRs (`docs/adrs/`).
**Out:** working code for the slice, and its PR marked ready.

**Only a small slice** — the slice is the scenarios neither parked (`@backlog` or `@needs:`) nor
green yet: one
rule, three scenarios at most. More than that, or none? Stop and ask the driver to select a small
slice in the requirements step — don't start.

**Only what the driver agreed to** — a pushed spec or design is not agreed yet. Nothing in this session or on
the pull request shows their agreement, by [decisions](../../references/decisions.md)? Ask for it first. A
request in this session to build a slice whose spec and design were already there is that agreement; the
request that started the spec is not.

**The spec, the model and the ADRs win over the prompt.** Missing, contradictory or silent on
something you need? **Stop and ask the driver** — don't decide it yourself.

**The `.feature` file is what executes** — through the project's BDD runner, driving the system
under test over its real interface (HTTP, CLI, library entry), never a stub, never production.
Tests merely inspired by the spec don't count. A system under test that owns a terminal — a TUI, a
session that survives a dropped connection, a command that refuses a pipe — is driven over a real
terminal through the profile's pty helper, not a plain child process; that proof is
`@tier:on-demand`, and `@needs:pty` on a host with no controlling terminal. No runner yet? Stop and
ask the driver to run `scaffold` first.

**The World runs end to end** — whatever your runner calls it, it sets up the world the scenarios
name in the system under test, from synthetic data, never customer data, and grows slice by
slice; the first slice builds it. A non-trivial fixture it needs — a seeded data store, a local
cache, a fake credential set — goes in the profile's blessed shared fixtures location, with one
source callable from both the World and a bespoke harness being migrated; never write the same
fixture twice, once in each language.

1. **Run the slice's features → red** — only the features the slice touches; the undefined
   scenarios are the work list.
2. **Write the next scenario's step definitions** — dumb, scenario-specific, disposable, their
   values written out: a parameter for a value used once pretends a generality nobody asked for.
   It must fail for the right reason: behaviour missing, not broken glue. Binding a scenario to a
   check that already exists and already passes — an existing test adopted as the proof, not
   written red first — certifies that a proof exists, not that it guards the behaviour: seed the
   fault it should catch, see it go red, then remove it, and record that red as the link's evidence.
   A link to a check nobody has seen fail is the same empty `echo` the binding exists to replace.
3. **Minimal implementation → green**, by the same run.
4. **Refactor** with the scenario green, by every heuristic in
   [Clean Code](../../references/clean-code.md) — read it before the first refactor; can't? Stop
   and ask the driver — and commit.
5. **Repeat** until every scenario is green or parked. Each green proof carries its tier —
   `@tier:ci` when the run you just made is fast and deterministic, `@tier:on-demand` when it drove
   real infrastructure (a container, a device, a terminal) and is too heavy for every push; move a
   scenario's tier when its proof turns out otherwise. `@tier:on-demand` is not "run it by hand
   later": the scheduled job runs that tier on a cadence and its last-run recency shows, so a proof
   that has not run recently reads as stale, never as silently green — if the repository has no
   scheduled run for the tier yet, stop and ask the driver to run `scaffold`. A scenario whose steps you have **written**
   but this host cannot run — no image builder, no pty — is `@needs:<capability>`
   (`@needs:buildkit`, `@needs:pty`), never `@backlog`: it keeps its tier and its steps, and the
   `scenarios` guard still holds it to having them. `@backlog` is only for a scenario with no proof
   at all.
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
   A guard overridden for a push is red again on GitHub: say why, on a line of its own,
   `Guard override: <guard> — <why>`, and only for an override the driver agreed to.
   Reviewed? Post one comment listing every finding — reviewer, severity, `file:line`, and fixed
   in which commit or open and why — and edit that comment, never add another, when the slice
   is reviewed again.

**The whole suite is the pipeline's** — locally, run the features the slice touches and the unit
tests of the code it changed, never the full suite: not after the refactor, not after the review
fixes, not once more before the push. It is slow, and the pipeline runs it on every push; a red
there is fixed like any other red.

**The spec is read-only** — a scenario that is wrong or unimplementable goes back to the
requirements step; never bend the `.feature` file. Scenarios not built in this slice keep their
park tag. A tier or a `@needs:<capability>` reason is not bending the spec: it records where a
proof runs and why it cannot run here — add it on the scenario, its `Rule:` or the feature.

**Code takes the spec's and the model's words** — types, functions and step definitions alike, by
the [ubiquitous language](../../references/ubiquitous-language.md). A concept they don't name takes
the field's term; unsure which, offer two or three with their source and ask.

**Unit tests only for pure functions** worth checking on their own — never for libraries,
frameworks or third-party APIs.

## Done when

Every scenario is green or parked (`@backlog` unwritten, `@needs:<capability>` blocked), each proof
carries exactly one tier, the pipeline's `@tier:ci` suite passes, there is no code the
scenarios don't need, the reviewers its triggers call for ran, their findings are fixed or open
with a reason, and the PR is ready.
