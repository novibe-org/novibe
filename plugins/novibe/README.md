![NoVibe](icon.svg)

# NoVibe

### You manage the intent. The machine writes the code.

Spec-driven development for Claude Code, on standards you already know — **Gherkin** that runs
as the tests, and a **C4** design you can look at. Ask Claude to build something *the NoVibe
way*, and it walks one slice at a time, pausing for your call between steps.

**One slice, the NoVibe way:**

| | You | The agent |
|---|---|---|
| **1 · Specify** | answer what no source decides | researches, decides what it can and asks the rest, until a Gherkin feature file holds what to build |
| **2 · Design** | decide | asks until a [LikeC4](https://likec4.dev) model holds the design; an ADR only for a cross-cutting decision |
| **3 · Build** | watch the scenarios turn green | writes the tests first — the feature file *is* the test |
| **4 · Ship** | review the spec and the design, not a thousand lines of diff | hands over a change that matches what you decided |

> **Vibe coding:** describe it, ship it, audit what the machine made — trapped in review hell.
>
> **NoVibe:** you author the spec and the design; the machine builds to them, and the executable spec proves it.

## Install

In Claude Code, open `/plugin` and find **NoVibe** under Discover. Or from the terminal:

```text
claude plugin install novibe --marketplace novibe-org/novibe
```

Then set up each repository that works the NoVibe way, once, with the **`scaffold`** skill — in
Claude Code, run:

```text
/novibe:scaffold
```

It installs the guard rails and your language's checks, and proves each one.

## Skills and agents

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
It runs when you say yes; `research: automatic` or `off` in `.novibe.yml` starts it unasked, or turns it off.

| Agent | Reviews, before you are asked about a key decision |
|---|---|
| **`design-review`** | a design that needs an ADR, or contradicts or replaces one: by the [architecture smells](references/architecture-smells.md), such as a fat client or a shared database, each finding cited by its ID |

| Agent | Reviews, before the PR goes ready |
|---|---|
| **`security-review`** | a slice that crosses a trust boundary, with Cloudflare's [`security-audit`](https://github.com/cloudflare/security-audit-skill) |
| **`architecture-review`** | a slice that changed the C4 model or an ADR: its code against them |
| **`clean-code-review`** | a slice that changed code: by Clean Code's heuristics, each finding cited by its ID |

Only need one part? Invoke `requirements-engineer`, `architect`, or `developer` directly. Skip
NoVibe for trivial edits.

In a repository with a `.novibe.yml` at its root, a `SessionStart` hook tells each session which skill
a spec, the architecture or code goes through, so a request that names the fix doesn't skip it,
and proposes `/novibe:scaffold` when the guard rails are missing or older than the plugin.

## What it touches

The skills are plain `SKILL.md` instructions, and the reviewer agents plain agent files that
read and report, never change. Its `SessionStart` hook prints that reminder and nothing else; the plugin
ships no MCP server, and has no server of its own to send anything to.

The two research agents use your session's own tools:

- **`internal-researcher`** reads the repositories, tickets and wiki your session can reach, also text
  that strangers wrote, such as an issue in a public repository. It is told only to
  read and has no tool to edit files or open web pages, but it has your shell: that it changes and sends nothing
  is an instruction, not a lock.
- **`external-researcher`** searches the web, so its searches leave your machine. It can't open your
  files, tickets or wiki, but it sees its task, and may see your branch and recent commit messages. That
  the task holds nothing private is an instruction to the step, not a lock.

A text written to steer an agent can reach your session through them, as through any ticket it reads itself. What
limits the damage is outside the plugin: keep the permission prompts on. Without them, run the session in a sandbox
such as [agentbox](https://github.com/novibe-org/agentbox), with a GitHub token limited to the repositories it
needs.
`research: off` in `.novibe.yml` turns them off.

`scaffold` downloads the guard rails from this repository's release and installs your language's tools from its package registry. `security-review` runs Cloudflare's `security-audit`: installing NoVibe from
its marketplace installs it too; from the Directory, install it with
`npx skills add https://github.com/cloudflare/security-audit-skill --skill security-audit --global`. It works through the tools your session already has: files
in your repository, and a planning tool such as Jira only if you connected one.

## More

The method, its conventions, and the git hooks that enforce them every time:
[github.com/novibe-org/novibe](https://github.com/novibe-org/novibe) ·
[novibe.org](https://novibe.org)

Apache-2.0
