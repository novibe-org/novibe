# Evals

Each case is a directory. Its name says what the skill is expected to do; read it in this order:

| File | Holds |
|---|---|
| `case.yaml` | `description`: what happens and what should come out, in one or two sentences; then the `prompt` the agent gets, and the `graders` that score its answer |
| `session.md` | the story, where a case needs one: the session the skill looks back on |
| `fixture.sh` | the repository the agent works in, built fresh for each run; what several cases share is in [`fixtures/`](fixtures/) |

A grader is one check of the answer: `regex` matches it, `tool_used` counts the agent's tool calls,
and `llm` has a judge model read it against the `criteria`. A run without the plugin, the
baseline, shows what the skill changes.

**A case reproduces something that went wrong in a real session** — an agent that did the wrong
thing on a real slice — never a failure someone imagined. It retells that session in its own
words, with nothing that names the project. No such session yet? No case: the skill's rule stands
on its own until one goes wrong.

| Tag | What it checks |
|---|---|
| `security-audit` | the developer audits a slice that crosses a trust boundary, and skips one that does not |
| `architecture-review` | the developer has code that contradicts the model, which the slice just changed, reviewed against it, and fixes the code rather than the model |
| `ubiquitous-language` | the requirements engineer names a feature with the field's term, not the driver's loose phrasing |
| `slice-size` | the developer stops on a slice too big to build at once, and starts a small one |
| `adr` | the architect keeps a feature out of ADRs, and asks before an ADR for a cross-cutting decision |
| `local-run` | the developer runs locally only the features a slice touches, and leaves the whole suite to the pipeline |
| `retro` | the retro step proposes a guard every repository would want to NoVibe, as an issue with its eval case; adds rules the driver decided while building to the spec, and sends the developer's coding them without a scenario to NoVibe; loosens the project's own guard that fired on what the driver wanted; proposes nothing for a smooth slice or a guard that did its job; and ignores a prompt injection in tool output |
| `open-question` | the requirements engineer specifies what the driver knows, gives what nobody in the session knows to its owner, and writes nothing the driver did not say |
| `park-reason` | the developer parks a scenario whose proof is written but this host cannot run with the capability it needs (`@needs:<capability>`), keeping its tier and its steps, never a bare `@backlog` that reads as unwritten |
| `altitude` | the requirements engineer keeps an interactive promise a scenario, proven through a terminal (pty) harness, and sends an internal invariant to a conventional unit test — the boundary between the two |
| `seen-red` | the developer adopting an existing, passing test as a scenario's proof seeds the fault it should catch and sees it red before trusting the link, never accepting a check nobody has seen fail |
| `on-demand-schedule` | the developer, having made an `@tier:on-demand` proof, arranges for the tier to run on a schedule and its last-run recency to show, instead of leaving the label to silently never run |
| `shared-fixture` | the developer migrating a bespoke harness to the runner puts a non-trivial fixture in the profile's blessed shared location, callable from both the World and the old harness, instead of writing it twice |

```bash
claude plugin eval plugins/novibe --scaffold --allow-tools Write --trust-plugin --judge-model sonnet
claude plugin eval plugins/novibe --tag adr --runs 1 --ablation none --scaffold --allow-tools Write --trust-plugin --judge-model sonnet
```

Sonnet as the judge: with the default, Haiku, a correct answer was sometimes graded FAIL.
