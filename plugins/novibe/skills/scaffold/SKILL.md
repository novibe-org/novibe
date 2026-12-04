---
name: scaffold
description: "Set a repository up to work the NoVibe way: the guard rails from the plugin's release, and the BDD runner, linter, formatter and type checker of its language's profile, each check proven to refuse a sample of the mistake it exists to catch. Keeps the tools already there. Use once per repository, before its first slice, or when the developer step finds no runner."
---

# Scaffold

**In:** a repository, new or existing.
**Out:** the repository set up the NoVibe way, every check proven, on a pull request.

**A check nobody has seen fail checks nothing** — a guard skips quietly when its tool is missing,
and a linter can be wired to lint nothing. Every check is proven red on a sample of the mistake it
exists to catch, and green on the repository as it is, before anyone relies on it.

**What is already there stays** — a linter, formatter, runner or hook manager the repository
uses is kept and wired in, never replaced unasked. Replacing one is the driver's call.

1. **Detect** — the language from its manifests (`package.json` and `tsconfig.json` mean
   TypeScript), the package manager from the lockfile, and the tools already in use: linter,
   formatter, type checker, BDD runner, CI, hook manager (husky, lefthook), and the NoVibe files
   (`.novibe.yml`, `.githooks/`). Its profile is in `references/languages/<language>.md`; none for
   this language? The base below only, and say so.
2. **Propose** — one table, a row per concern: the tool, and whether it is kept or added. Ask with
   `AskUserQuestion`, your recommendation first, marked *(Recommended)*; no such tool in this
   session? Number the questions and put your recommendation under each. Ask separately for each
   change that makes the code as it is fail, and say how much: strict types that raise 140 errors,
   a formatter that rewrites 60 files.
3. **Give it a branch** — on the default branch? Switch to `scaffold`.
4. **Install the base** — run `${CLAUDE_PLUGIN_ROOT}/scripts/scaffold.sh` at the repository root.
   It takes the guard rails from the plugin's release (`.githooks/`, the Gherkin and MADR lint
   rules, the security audit check, `.claude/settings.json` pinned to that release,
   `.novibe.yml`) and turns the hooks on. Each line says what it did with a file: `added`, `kept`
   (the same already), or `differs` — show the driver the diff and ask which stays. A hook
   manager already in use? It keeps running the hooks: call the guards from it, as
   [the conventions](https://github.com/novibe-org/novibe/blob/main/docs/conventions/README.md#adopting)
   say, and drop the `SessionStart` hook from `.claude/settings.json`.
5. **Install the profile** — as its reference says, with what the driver agreed. The guards need
   their tools in the project: the profile names them.
6. **Prove** — a check wired wrong stays green on everything, so each must first fail on a
   sample with exactly the mistake it exists to catch. Commit first: the guards check what is
   committed. Run `${CLAUDE_PLUGIN_ROOT}/scripts/prove-guards.sh`, which feeds each guard its
   sample in a throwaway worktree and prints `red <guard>` for each that refused it. The git guard
   asks GitHub through `gh` and skips every push without it: install it and `gh auth login`. Then
   add each of the profile's samples, run its check, see it fail, and delete the sample. Then every
   check runs green on the repository. A check that stays green on its sample is wired wrong: fix
   it, never report it done.
7. **Push and open the pull request** — commit by concern (`build: …`, and a formatter's rewrite of
   existing code as `style: …` on its own), push, `gh pr create --draft`. Dependencies and CI cross
   a trust boundary: start the `security-review` agent, fix what it confirms, and record it in the
   description as `Security audit: <what it found>`. List each check with its proof, then
   `gh pr ready`. The driver merges.

## Done when

Every check the driver agreed is installed, has been seen red on its sample and runs green on
the repository, nothing the repository used before was replaced unasked, and the pull request is
ready.
