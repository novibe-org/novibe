<div align="center">

<img src=".github/icon.svg" alt="" width="120" height="120" />

# NoVibe

### You manage the intent. The machine writes the code.

Spec-driven development for Claude Code, on standards you already know —
**Gherkin** that runs as the tests, a **C4** design you can look at, and **git hooks** that hold
every time.

</div>

<div align="center">

In Claude Code, open `/plugin` and find **NoVibe** under Discover — it is in the
[Anthropic Directory](https://claude.ai/directory). Or from the terminal:

</div>

```text
claude plugin install novibe --marketplace novibe-org/novibe
```

Then set up each repository that works the NoVibe way, once, with the **`scaffold`** skill — in
Claude Code, run:

```text
/novibe:scaffold
```

It installs the guard rails and your language's checks, and proves each one.

<div align="center">

Then ask Claude to build something *the NoVibe way*.

[![Plugin version](https://img.shields.io/badge/dynamic/json?url=https%3A%2F%2Fraw.githubusercontent.com%2Fnovibe-org%2Fnovibe%2Fmain%2Fplugins%2Fnovibe%2F.claude-plugin%2Fplugin.json&query=%24.version&label=Claude%20Code%20plugin&color=d97757&style=flat-square&logo=claude&logoColor=white)](plugins/novibe/)
[![License: Apache 2.0](https://img.shields.io/badge/License-Apache_2.0-3b82f6?style=flat-square)](LICENSE)
[![Manifesto](https://img.shields.io/badge/manifesto-novibe.org-6e56cf?style=flat-square)](https://novibe.org)

</div>

**One slice, the NoVibe way:**

| | You | The agent |
|---|---|---|
| **1&nbsp;·&nbsp;Specify** | answer what no source decides | researches, decides what it can and asks the rest, until a Gherkin feature file holds what to build |
| **2&nbsp;·&nbsp;Design** | decide | asks until a LikeC4 model holds the design; an ADR only for a cross-cutting decision |
| **3&nbsp;·&nbsp;Build** | watch the scenarios turn green | writes the tests first — the feature file *is* the test |
| **4&nbsp;·&nbsp;Ship** | review the spec and the design, not a thousand lines of diff | git hooks and a required check refuse what the conventions forbid |

> **Vibe coding:** describe it, ship it, audit what the machine made — trapped in review hell.
>
> **NoVibe:** you author the spec and the design; the machine builds to them, and the executable
> spec proves it.

## ✨ What you get

| | |
|---|---|
| [**The plugin**](plugins/novibe/) | a guided flow for your coding agent, and the specialists it runs — a Claude Code plugin; the skills are plain `SKILL.md` |
| [**Conventions**](docs/conventions/) | the rules that keep an agentic workflow honest |
| [**Guard rails**](.githooks/) | git hooks that enforce them, every time |

Alongside: [cockpit](https://github.com/novibe-org/cockpit) — the driver's view of the spec, what
the tests proved and the plan; [agentbox](https://github.com/novibe-org/agentbox) to run sessions.

## 🧭 The plugin

| Invoke | What it does for you |
|---|---|
| **`novibe`** | drives a change end to end — spec → design → tests — one step at a time |
| **`requirements-engineer`** | researches, decides what a source settles and asks you the rest, until the feature file holds *what* to build |
| **`architect`** | for a slice that brings a new component, framework or technology, or a job no part owns yet: asks you the same way until the C4 model holds the design and each new job has an owner; an ADR only when it matters |
| **`developer`** | builds it test-first — red → green — until the spec's scenarios pass |
| **`retro`** | after a slice that was harder than it should have been: finds where the agent struggled and proposes where each lesson goes — a guard, the spec, an issue for NoVibe |
| **`scaffold`** | sets a repository up once: the guard rails, and its language's BDD runner, linter, formatter and type checker, each proven by fault seeding |

For a change that brings something new, the requirements and the architecture step can research before
they ask: the **`internal-researcher`** agent finds what is already decided, tried and
built, in your organisation's repositories, tickets and wiki; the **`external-researcher`** agent finds
the standards and laws that apply and compares how others solved it. What that
settles is decided and listed in the draft pull request with its source; you are asked only the rest.
It runs when you say yes; [one setting](docs/conventions/research.md) starts it unasked, or turns it off.

The `developer` step starts the reviewer agents a slice calls for, in parallel, on your Claude
subscription, and fixes what they find before the PR goes ready.

| Agent | Reviews, before you are asked about a key decision |
|---|---|
| **`design-review`** | a design that needs an ADR, or contradicts or replaces one: by the [architecture smells](plugins/novibe/references/architecture-smells.md), such as a fat client or a shared database, each finding cited by its ID |

| Agent | Reviews, before the PR goes ready |
|---|---|
| **`security-review`** | a slice that crosses a trust boundary, with Cloudflare's [`security-audit`](https://github.com/cloudflare/security-audit-skill) |
| **`architecture-review`** | a slice that changed the C4 model or an ADR: its code against them |
| **`clean-code-review`** | a slice that changed code: by Clean Code's heuristics, each finding cited by its ID |

In a repository with a `.novibe.yml` at its root, a `SessionStart` hook tells each session which skill
a spec, the architecture or code goes through, so a request that names the fix doesn't skip it,
and proposes `/novibe:scaffold` when the guard rails are missing or older than the plugin.

## 🚀 Use

Ask Claude to build something **the NoVibe way** (or invoke `novibe`). It walks the flow one
step at a time and **pauses for your call between steps** — the spec and the model are the
contract; code is their consequence. Give each slice its own session:

1. **Specify** it as business scenarios.
2. **Design** it in the [LikeC4](https://likec4.dev) model, its views layered after
   [arc42](https://arc42.org/overview/). A complex design decision? Visualize and review it with
   `npx likec4 serve docs/architecture`.
3. **Build** it test-first — point it at the spec, the model and the ADRs; don't restate the
   decisions in your prompt, or it builds what you wrote instead of what was reviewed. Reviewer
   agents review the slice before its PR goes ready.
4. **Ship** it — read the spec, the design and the review comment on the pull request, and merge
   it yourself. Merging is your decision; no agent merges.

Was the slice harder than it should have been? Invoke `retro` before you leave its session, and
the next slice won't trip over the same thing.

Only need one part? Invoke `requirements-engineer`, `architect`, or `developer` directly.
Skip NoVibe for trivial edits.

## 🖥️ Runtime

Where your agents run is your choice — locally, in a container, or in the cloud. One slice per
session keeps slices apart; isolating them, with worktrees or separate sessions, is up to you.
We use [agentbox](https://github.com/novibe-org/agentbox): one container per session.

## 🗺️ Planning

Feature files live in the repository, grouped by domain — what the system does, never an epic.
**The plan doesn't:** epics, priorities and how a slice is split change all the time, so they
belong in a planning tool — Jira, [cockpit](https://github.com/novibe-org/cockpit), whatever you
already use. Tag a feature, or a scenario planned on its own, with its ticket as its id
(`@id:<ticket>`) and the tool keeps the rest.

The vision, the epic and why it matters usually come first, in that tool; NoVibe splits it down
into slices. Ask `requirements-engineer` to create the slice's ticket under the epic — or the epic
itself — when your tool is connected. More of this will be automated.

What a slice leaves for later stays in the feature file, tagged `@backlog`. Rather have it as tickets,
to prioritise and pick up? Name your issue tracker in `.novibe.yml`, and NoVibe offers those instead:

```yaml
issue_tracker: github
```

or

```yaml
issue_tracker: jira
project: PAY
```

[Issue tracker](docs/conventions/issue-tracker.md) says how to connect each. `@backlog` scenarios you
already have stay valid; `/novibe:scaffold` offers to move them.

## 📚 Examples

| | |
|---|---|
| [**cockpit**](https://github.com/novibe-org/cockpit) | a whole project built the NoVibe way — its [features](https://github.com/novibe-org/cockpit/tree/main/features), its [architecture model](https://github.com/novibe-org/cockpit/tree/main/docs/architecture), its [ADRs](https://github.com/novibe-org/cockpit/tree/main/docs/adrs), the guard rails, and every change committed spec → design → tests |

## 🪝 Guard rails

A skill is guidance: an agent follows it most of the time, not every time. What has to hold every
time is enforced by a git hook instead — deterministic, whatever the agent made of its skill, and
just as much for fast merges and machine-written diffs. These are the guards this repository uses
itself; take the ones you want. Each guard stands alone and takes an explicit override — except
the credential-path check:

| | Refuses |
|---|---|
| [git](docs/conventions/git.md) | a push to a merged or closed pull request, a rewrite of a branch whose pull request is open, and a branch stacked on another open one |
| [code](docs/conventions/code.md) | a diff that is mostly added comments |
| [security](docs/conventions/security.md) | a commit of a file whose path looks like a credential — the one guard without an override — and, on GitHub, merging a ready PR that does not record its security audit decision |
| [gherkin](docs/conventions/gherkin.md) | a feature file without an `@id:`, with an unknown tag, with comments, or naming a click, a button or an endpoint |
| [likec4](docs/conventions/likec4.md) | an architecture model that does not validate |
| [madr](docs/conventions/madr.md) | an ADR that is not MADR, or that shares its number with another |
| [phases](docs/conventions/phases.md) | a `spec:` commit touching more than the spec, an `arch:` commit more than the model and ADRs, and any other commit touching either |

Claude sessions turn the hooks on themselves, wherever they run, through
[`.claude/settings.json`](.claude/settings.json), from the default branch: a change to a guard takes
effect once it is merged. Pushing without Claude? Once per clone, and again after such a change:

```bash
git show refs/remotes/origin/HEAD:.githooks/install.sh | sh
```

**Run `/novibe:scaffold`** — the `scaffold` skill installs them from the plugin's release and proves
each one. Or adopt them by hand, copying from where each file already lives, at a
[release](#releases) tag rather than `main`:

| Copy | For |
|---|---|
| [`.novibe.yml`](.novibe.yml) | marks the repository as NoVibe, so each session is told which skill a change goes through; a comment is enough; `issue_tracker` turns work for later into tickets, `research` says when to research |
| [`.githooks/`](.githooks/) | the entry hooks, and the guards in `pre-push.d/` and `pre-commit.d/` |
| [`.gherkin-lintrc`](.gherkin-lintrc) | the feature-file lint |
| [`.madrlintrc.json`](.madrlintrc.json) | the ADR lint |
| [`.claude/settings.json`](.claude/settings.json) | the hook that turns the guards on, and the plugin |
| [`.github/workflows/guards.yml`](.github/workflows/guards.yml) | the check that the guards held on each PR, also when the hooks were skipped, or that its description says why one was overridden — make it a required check |
| [`.github/workflows/security-audit.yml`](.github/workflows/security-audit.yml) | the check that a ready PR records its security audit decision — make it a required check |
| [`.github/workflows/architecture-diff.yml`](.github/workflows/architecture-diff.yml) | a comment on each PR with the views it changed in the architecture model |

Hooks can be skipped, so `guards.yml` runs those that need only the repository
[again on GitHub](docs/conventions/README.md#on-github).

[`docs/conventions/`](docs/conventions/) says what each rule is for.

## Releases

Each version of the plugin is a [release](https://github.com/novibe-org/novibe/releases), tagged
`vX.Y.Z` with the `version` in [`plugin.json`](plugins/novibe/.claude-plugin/plugin.json). Its
notes list the pull requests since the last one, and those titled as breaking, `feat!: …`, come
first.

Pin a repository to a release, and a change to a skill or a hook reaches it when you change the
`ref`, rather than in the next session. Put the [latest release](https://github.com/novibe-org/novibe/releases/latest)'s
tag in place of `vX.Y.Z`:

```json
"extraKnownMarketplaces": {
  "nv-plugins": {
    "source": { "source": "github", "repo": "novibe-org/novibe", "ref": "vX.Y.Z" }
  }
}
```

[`.githooks/VERSION`](.githooks/VERSION) says which release a copy of the hooks came from. Bump it
with `plugin.json`; a pull request where the two differ fails its check, and merging a new version
publishes its release.

<div align="center">

**Learn more at [novibe.org](https://novibe.org)** · be the driver.

</div>
