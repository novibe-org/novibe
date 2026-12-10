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
uses is kept and wired in, never replaced unasked. Replacing one is the driver's call. So are its
conventions: where its ADRs live and how its features name their ticket — the guards and the lint
rules are set to them (`ADRS_DIR`, the lint's id pattern, or its required tag off where features
name none), never the other way round.

1. **Detect** — the language from its manifests (`package.json` and `tsconfig.json` mean
   TypeScript), the package manager from the lockfile, and the tools already in use: linter,
   formatter, type checker, BDD runner, CI, hook manager (husky, lefthook), and the NoVibe files
   (`.novibe.yml`, `.githooks/`). Its profile is in `references/languages/<language>.md`; none for
   this language? Pick the Gherkin runner for the test framework the repository already has (one it
   already runs stays). Either way the skills run scenarios only through `bin/scenarios [feature
   files…]`: it runs the files given, or every feature when given none, leaves out `@backlog`, exits
   non-zero on a failed, undefined, pending or skipped step, says which scenarios were undefined,
   and is green with no scenario at all. It takes the verdict from the runner's exit status, or from
   its machine-readable report (Cucumber Messages, JUnit XML) where the exit status lies — never
   from its console, which a parallel build interleaves. A module no runner reaches yet joins a
   runner the repository already has, in its language, before a new runner is added; a suite per
   package, where the profile asks for one, is not a new runner.
2. **Propose** — one table, a row per concern: the tool, and whether it is kept or added. Ask with
   `AskUserQuestion`, your recommendation first, marked *(Recommended)*; no such tool in this
   session? Number the questions and put your recommendation under each. Ask separately for each
   change that makes the code as it is fail, and say how much: strict types that raise 140 errors,
   a formatter that rewrites 60 files, a guard red on an ADR already there. Declined? The check
   holds on new and changed code only, and the pull request says how much it leaves.
3. **Give it a branch** — on the default branch? Switch to `scaffold`.
4. **Install the base** — run `${CLAUDE_PLUGIN_ROOT}/scripts/scaffold.sh` at the repository root.
   It takes the guard rails from the plugin's release (`.githooks/`, the Gherkin and MADR lint
   rules, the security audit check, the architecture diff that comments on each pull request
   with the views it changed, `.claude/settings.json` pinned to that release,
   `.novibe.yml`) and turns the hooks on. Each line says what it did with a file: `added`, `kept`
   (the same already), `updated` (unchanged since an older release, now replaced), or `differs`
   (changed in this repository) — show the driver the diff and ask which stays. A hook
   manager already in use? It keeps running the hooks: call the guards from it, as
   [the conventions](https://github.com/novibe-org/novibe/blob/main/docs/conventions/README.md#adopting)
   say, and drop the `SessionStart` hook from `.claude/settings.json`.
5. **Install the profile** — as its reference says, with what the driver agreed. The guards need
   their tools in the project: the profile names them.
6. **Seed faults** — a check wired wrong stays green on everything, so each must first fail on a
   seeded fault. Commit first: the guards check what is committed. Run
   `${CLAUDE_PLUGIN_ROOT}/scripts/fault-seeding.sh`, which seeds each guard's fault in a throwaway
   worktree and prints `red <guard>` for each that refused it. The git guard asks GitHub through
   `gh` and skips every push without it: install it and `gh auth login`. Then seed each of the
   profile's faults, run its check, see it fail, and remove the fault. `bin/scenarios`, profile or
   not, is proven three ways: red on a feature whose one step has no definition, green once that
   feature is `@backlog`, and running only the feature it is given. And it is committed:
   repositories often ignore `bin/` and empty it in `make clean`, so `git check-ignore -q
   bin/scenarios` exits non-zero (a `bin/` rule becomes `**/bin/*` and `!/bin/scenarios`: git
   never looks inside an ignored folder), and no clean target deletes it. Then every check runs green
   on the repository. A check that stays green on its seeded fault is wired wrong: fix it, never
   report it done.
7. **Push and open the pull request** — commit by concern (`build: …`, and a formatter's rewrite of
   existing code as `style: …` on its own), push, `gh pr create --draft`. Dependencies and CI cross
   a trust boundary: start the `security-review` agent, fix what it confirms, and record it in the
   description as `Security audit: <what it found>`. List each check with its proof, then
   `gh pr ready`. The driver merges.

## Done when

Every check the driver agreed is installed, has been seen red on its seeded fault and runs green on
the repository, nothing the repository used before was replaced unasked, and the pull request is
ready.
