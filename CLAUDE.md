# NoVibe

The NoVibe method: a Claude Code plugin (`plugins/novibe/`), its conventions (`docs/conventions/`) and
the git hooks that enforce them (`.githooks/`). Many repositories use it, so a change to a skill, a
guard or a lint rule changes how other teams work: say in the pull request what changes for them.

**NoVibe is for every kind of project**, and most who use it don't use agentbox. A lesson from one project goes
into a skill, an agent or a reference as the general lesson ("logic in the client that belongs on the server"),
never as that project's solution ("a controller on the host"). A tool or platform may be named as an example
or an option, never as how things are done. Check before the commit: does it make sense for a web shop?

Read before changing:

- a skill or an agent, or before adding an eval: [the evals' README](plugins/novibe/evals/README.md). A case
  reproduces something that went wrong in a real session; no such session, no case. Judge with
  `--judge-model sonnet`.
- a guard, a lint rule or a workflow: its page in [the conventions](docs/conventions/README.md).

`plugin.json` and `.githooks/VERSION` carry the same version, raised only in a `chore: release` pull
request.
