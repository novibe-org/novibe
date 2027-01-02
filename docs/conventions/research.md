# Research

**A change that brings something new is researched before NoVibe asks**, so it can decide more and ask less: what the organisation
already decided and built, which laws and standards apply, how others solved it. One setting in
`.novibe.yml` says when.

| `research` | What happens |
|---|---|
| not set, or `manual` | NoVibe offers it before its first questions, and the driver decides |
| `automatic` | it starts by itself |
| `off` | never, and it isn't offered |

```yaml
research: automatic
```

- **Without it, NoVibe asks more**: it decides only what a source settles, and has fewer of them.
- **What it decided is in the draft pull request**, each with its source, where the driver agrees.
- **A small change is not researched**: a bug fix, a refactoring, one more rule in a feature that exists,
  a changed value or wording. The exception is one of high risk that the project itself does not settle. The step still reads the project's own features, model and ADRs.
- **It runs before the first questions**, the agents at the same time, so the questions build on what they
  found.
- **It costs**: minutes, and in our trials one to two dollars a feature by Claude Code's own count.
- **It searches the web** with questions in general terms.
- **It reads what strangers wrote**, such as issues in a public repository. Keep the permission prompts on, or run
  the session in a sandbox with a limited GitHub token.

The rules the steps follow are in [the plugin's reference](../../plugins/novibe/references/research.md).
