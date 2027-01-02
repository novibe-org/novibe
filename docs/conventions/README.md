# Conventions

The rules of working this way, and why. Each is enforced by a file in the place its tool reads
it, and this repository is set up with all of them — so a guard that stops working stops working
here first. **Take what you want**; every guard stands alone.

| Convention | Asks for | Enforced by |
|---|---|---|
| [Claude Code](claude-code.md) | every Claude session, wherever it runs, turns the guards on | [`.claude/settings.json`](../../.claude/settings.json) |
| [Git](git.md) | a branch per slice, and what must not be committed or pushed | [`.githooks/pre-commit.d/conflict.sh`](../../.githooks/pre-commit.d/conflict.sh), [`.githooks/pre-push.d/git.sh`](../../.githooks/pre-push.d/git.sh) |
| [Code](code.md) | comments state a constraint the code cannot express | [`.githooks/pre-push.d/code.sh`](../../.githooks/pre-push.d/code.sh) |
| [Gherkin](gherkin.md) | what a feature file carries, the tag vocabulary, and that every proof is pinned to a tier and every parked scenario says why | [`.githooks/pre-push.d/gherkin.sh`](../../.githooks/pre-push.d/gherkin.sh), [`.githooks/pre-push.d/scenarios.sh`](../../.githooks/pre-push.d/scenarios.sh), [`.gherkin-lintrc`](../../.gherkin-lintrc) |
| [Issue tracker](issue-tracker.md) | the project says where work for later goes: `@backlog` scenarios, GitHub Issues or Jira | the `requirements-engineer` step, by [`.novibe.yml`](../../.novibe.yml) |
| [LikeC4](likec4.md) | the architecture model validates, and a pull request shows the reviewer what it changed in it | [`.githooks/pre-push.d/likec4.sh`](../../.githooks/pre-push.d/likec4.sh), [`novibe-org/likec4-architecture-diff-action`](https://github.com/novibe-org/likec4-architecture-diff-action) |
| [MADR](madr.md) | an ADR is plain MADR, with a number of its own | [`.githooks/pre-push.d/madr.sh`](../../.githooks/pre-push.d/madr.sh), [`.madrlintrc.json`](../../.madrlintrc.json) |
| [Phases](phases.md) | a commit is spec, design or code — never a mix | [`.githooks/pre-push.d/phases.sh`](../../.githooks/pre-push.d/phases.sh) |
| [Ubiquitous language](../../plugins/novibe/references/ubiquitous-language.md) | one word per concept, decided in the spec and taken over by the model and the code | the `requirements-engineer`, `architect` and `developer` steps |
| [Research](research.md) | a change that brings something new is researched first, so NoVibe decides more and asks less; the project says when | the `requirements-engineer` and `architect` steps, by [`.novibe.yml`](../../.novibe.yml), and the hook that keeps [`internal-researcher`](../../plugins/novibe/agents/internal-researcher.md) to reading |
| [Code review](code-review.md) | a slice is reviewed by agents before its pull request goes ready, and the driver merges | the [`developer`](../../plugins/novibe/skills/developer/SKILL.md) step, checked by [its evals](../../plugins/novibe/evals/) |
| [Security](security.md) | a credential is never committed in the first place, and every slice records whether it needed a security audit | [`.githooks/pre-commit.d/security.sh`](../../.githooks/pre-commit.d/security.sh), [`.github/workflows/security-audit.yml`](../../.github/workflows/security-audit.yml) |

## Adopting

Point an assistant at this repository — *"set up the git and gherkin conventions from
novibe-org/novibe here"*. Each convention says what it asks for and which file enforces it, which
is enough to wire it the way that project already runs hooks: husky, lefthook, a framework, or
plain `core.hooksPath`.

By hand it is the same thing. Every guard is a standalone script that exits non-zero when it
refuses, so call the ones you want from your own `pre-push` or `pre-commit` — as
[`.githooks/pre-push`](../../.githooks/pre-push) does here.

A guard of your own goes into `pre-commit.d/` or `pre-push.d/` as an executable: the entry hooks
run every one they find after NoVibe's, with the same arguments and, for `pre-push`, the same
refs on stdin. The entry hooks then stay as released, so an upgrade replaces them instead of
reporting them changed.

Every guard is overridable except one: the credential path check refuses and means it, because a
bypass on that one is the only thing it exists to prevent. The rest take an override, since a
guard you cannot override is a guard people delete.

## On GitHub

**A hook can be skipped, a required check can't.** `git push --no-verify` and every `ALLOW_…` variable leave
no trace, so [`.github/workflows/guards.yml`](../../.github/workflows/guards.yml) runs the guards that need
only the repository again on every pull request, drafts too: `code`, `phases`, `conflict` and `security`. Its check,
`guards`, is red when one refuses, until the description says why, on a line of its own per guard:

```
Guard override: phases — the client is generated from the spec
```

The check then passes and shows the reason. An override without one, or hidden in a comment, doesn't count, and `security` takes none.

- **The guards are the default branch's**, never those the pull request brings, so a changed guard takes effect
  once it is merged. So is the `.gitattributes` they read. The workflow itself is the pull request's: a change to
  it shows in the diff you approve.
- **GitHub keeps a check per commit, not per pull request.** Two pull requests with the same last commit may share
  the result, so an override can show on the other one.
- **`conflict` and `security` read what the pull request adds as a whole.** A credential added in one commit and
  removed in a later one is not found; it has been pushed, so revoke it.
- **Not run there**: `git`, which judges a push, and `gherkin`, `likec4`, `madr` and a repository's own guards,
  which may need its tools.
- **Settings** such as `FEATURES_DIR` or `COMMENT_GLOBS` are read from the repository's
  [Actions variables](https://docs.github.com/en/actions/how-tos/write-workflows/choose-what-workflows-do/use-variables)
  of the same name.

Only a required check refuses the merge: in a ruleset for the default branch, *Require status checks to pass*,
with `guards`, `recorded` and your CI's jobs. Never require `architecture-diff`: it runs only when the
model changes, and a required check that does not run blocks the pull request for ever.
