---
name: scaffold
description: "Set a repository up to work the NoVibe way: the guard rails from the plugin's release, and the BDD runner, linter, formatter and type checker of its language's profile, each check proven by fault seeding. Keeps the tools already there. Use once per repository, before its first slice, or when the developer step finds no runner."
---

# Scaffold

**In:** a repository, new or existing.
**Out:** the repository set up the NoVibe way, every check proven, on a pull request.

**A check nobody has seen fail checks nothing** — a guard skips quietly when its tool is missing,
and a linter can be wired to lint nothing. Every check is proven by
[fault seeding](https://glossary.istqb.org/en_US/term/fault-seeding) before anyone relies on it: red
on a fault seeded on purpose, the one it exists to catch, and green on the repository as it is.

**What is already there stays** — a linter, formatter, runner or hook manager the repository
uses is kept and wired in, never replaced unasked. Replacing one is the driver's call.

**Every run keeps its results** — the record of which scenarios the commit passed, readable by
any tool that reads [Cucumber Messages](https://github.com/cucumber/messages), the
[cockpit](https://github.com/novibe-org/cockpit#-connect-a-repository) among them. The BDD runner
writes them as Cucumber Messages to `test/results/messages.ndjson`, ignored by git; the profile
says how. `.github/workflows/ci.yml` runs on every push to the default branch and on pull
requests, and uploads that file as the artifact `test-results` with `actions/upload-artifact`,
`if: always()`: a run whose tests fail is the one whose results matter most. A runner that can
write neither Cucumber Messages nor Cucumber JSON, which
[`@cucumber/json-to-messages`](https://www.npmjs.com/package/@cucumber/json-to-messages)
converts, is said so in the proposal.

**The on-demand tier runs on a cadence, not by hand** — `ci.yml` runs the `@tier:ci` suite on every
push, but a `@tier:on-demand` proof kept off that budget never runs if nothing schedules it, and
"proven" quietly becomes "proven on paper". So the profile also adds a scheduled workflow that runs
the on-demand tier nightly and before a release, stamps the time of a passing run, and uploads its
results the same way, so the cockpit shows the on-demand tier's last-run recency — an old one reads
as stale, not green. The release path gates on that freshness with the shipped
`.githooks/on-demand-freshness.sh --strict`, so a release cannot claim on-demand proofs it has not
run. The profile says how.

1. **Detect** — the language from its manifests (`package.json` and `tsconfig.json` mean
   TypeScript, `go.mod` Go, `Cargo.toml` Rust), the package manager from the lockfile, and the tools already in use: linter,
   formatter, type checker, BDD runner, CI, hook manager (husky, lefthook), and the NoVibe files
   (`.novibe.yml`, `.githooks/`). Its profile is in `references/languages/<language>.md`; none for
   this language? The base below only, and say so.
2. **Propose** — one table, a row per concern: the tool, and whether it is kept or added. Ask with
   `AskUserQuestion`, your recommendation first, marked *(Recommended)*; no such tool in this
   session? Number the questions and put your recommendation under each. Ask separately for each
   change that makes the code as it is fail, and say how much: strict types that raise 140 errors,
   a formatter that rewrites 60 files.

   **Ask where work for later goes**, unless `.novibe.yml` already sets `issue_tracker`, by the
   [issue tracker](../../references/issue-tracker.md): tickets in GitHub Issues, tickets in another
   tracker (which, and which project), or `@backlog` scenarios in the feature files. Recommend
   tickets for a project without `@backlog` scenarios; one that has them works that way already, so
   recommend keeping it, and say how many there are. In the same round ask what happens to those
   scenarios if they choose tickets: stay until each is picked up *(Recommended)*, or all move into
   tickets now.
3. **Give it a branch** — on the default branch? Switch to `scaffold`.
4. **Install the base** — run `${CLAUDE_PLUGIN_ROOT}/scripts/scaffold.sh` at the repository root.
   It takes the guard rails from the plugin's release (`.githooks/`, the Gherkin and MADR lint
   rules, the check that runs the guards again on GitHub, the security audit check, the architecture diff that comments on each pull request
   with the views it changed, `.claude/settings.json` pinned to that release,
   `.novibe.yml`). The hooks run from the default branch, so they turn on in the first session
   after the pull request is merged: say so to the driver. Each line says what it did with a file: `added`, `kept`
   (the same already), `updated` (unchanged since an older release, now replaced), or `differs`
   (changed in this repository) — show the driver the diff and ask which stays; an entry hook
   that differs only by a guard of the repository's own keeps it by moving that guard into
   `pre-commit.d/` or `pre-push.d/`, where the hook runs it. A line `ignored`
   names a file git would never commit: unignore it in `.gitignore`, or it is lost. A line
   `missing` names one the script cannot write, as it depends on the language: write it in step 5. A hook
   manager already in use? It keeps running the hooks: call the guards from it, as
   [the conventions](https://github.com/novibe-org/novibe/blob/main/docs/conventions/README.md#adopting)
   say, and drop the `SessionStart` hook from `.claude/settings.json`. Write the driver's
   answer on work for later into `.novibe.yml`, `issue_tracker: none` for `@backlog` scenarios, so
   the next update doesn't ask again; the script never replaces that file. No answer? Leave it unset.
5. **Install the profile** — as its reference says, with what the driver agreed. The guards need
   their tools in the project: the profile names them.
6. **Seed faults** — a check wired wrong stays green on everything, so each must first fail on a
   seeded fault. Commit first: the guards check what is committed. Run
   `${CLAUDE_PLUGIN_ROOT}/scripts/fault-seeding.sh`, which seeds each guard's fault in a throwaway
   worktree and prints `red <guard>` for each that refused it. The git guard asks GitHub through
   `gh` and skips every push without it: install it and `gh auth login`. Then seed each of the
   profile's faults, run its check, see it fail, and remove the fault; the BDD runner's fault must
   also show in `test/results/messages.ndjson`, as a `testStepFinished` with the status
   `UNDEFINED`. Then every check runs green on the repository. A check that stays green on its seeded fault is wired wrong: fix it, never
   report it done.
7. **Push and open the pull request** — commit by concern (`build: …`, and a formatter's rewrite of
   existing code as `style: …` on its own), push, `gh pr create --draft`. Dependencies and CI cross
   a trust boundary: start the `security-review` agent, fix what it confirms, and record it in the
   description as `Security audit: <what it found>`.

   **Prove that the results arrive**, once the pull request's run is done: `gh run download <run>
   -n test-results -D <new directory>` brings a `messages.ndjson` with a `testCaseFinished` for each
   scenario that ran; with no scenario yet, say that the first slice has to prove it. Tests split over several jobs upload
   a part each, and a last job, which runs when tests fail too, joins the parts into `test-results`.

   **May this session push workflow files?** A GitHub App without that permission is refused. Then
   give the driver the commands that add them to the branch as soon as the pull request is open, and
   say in its description that they are missing. It stays a draft until they are in and the results
   have arrived.

   List each check with its proof, then
   `gh pr ready`. The driver merges.

8. **Tell the driver which checks to make required** — until they are, a red pull request can still be
   merged. It is a repository setting, so it is theirs: never change it yourself. Read what is required
   already, `gh api repos/<owner>/<repo>/rules/branches/<default branch>`, and the checks that ran on the
   pull request, `gh pr checks`, then name each one missing, by the name GitHub shows:
   - `guards` — the guards held, or the description says why one was overridden
   - `recorded` — the security audit decision is in the description
   - each job of `ci.yml`, the one that runs the scenarios first
   - never `architecture-diff`, nor any other workflow with a `paths:` filter: where it does not run, a
     required check waits for ever

   How: *Settings → Rules → Rulesets*, a branch ruleset for the default branch, set to *Active*, with
   *Require status checks to pass* and each check added with *GitHub Actions* as its source. GitHub offers
   only a check that passed in this repository within the last seven days. A pull request opened before a
   workflow was merged needs the default branch merged into it, or its check never arrives.

## Done when

Every check the driver agreed is installed, has been seen red on its seeded fault and runs green on
the repository, a run on GitHub has left the artifact `test-results` if there are scenarios,
nothing the repository used before was replaced unasked, the pull request is
ready, and the driver knows which checks to make required, and how.
