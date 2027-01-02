---
name: novibe
description: "Drive a change the NoVibe way: a Gherkin spec, then a C4 design, then BDD, and a retro after a hard slice — one small slice at a time, asking the driver only what no source decides, and building once they agree to the spec and the design. Use for any change beyond a typo, or when asked to build something the NoVibe way."
---

# NoVibe

**The driver decides; the machine builds what they decided.** It asks what only they can decide, takes what a
source settles, by [decisions](../../references/decisions.md), and the driver agrees to both in the draft
pull request. Any change beyond a typo runs these
steps in order, for one small slice:

1. **Classify the change** — novelty, risk and size, by [classification](../../references/classification.md),
   in one line to the driver.
2. **Give the slice a branch** — on the default branch? Switch to a branch named for the slice.
3. **Requirements** — invoke `requirements-engineer`.
4. **Architecture** — when the slice brings a new component, framework, technology or integration,
   or changes who talks to whom: invoke `architect`. Otherwise say in one line why the model stays
   as it is, and go on.
5. **Build** — only once the driver agrees to the spec and the design, in the session or on the draft pull
   request, by [decisions](../../references/decisions.md), and the slice is small, every other scenario tagged
   `@backlog` or, where the project names an [issue tracker](../../references/issue-tracker.md), a
   ticket there: invoke `developer`, pointed at the spec, the model and the ADRs; never restate what
   they decide.
6. **Retro** — once the PR is ready, ask the driver whether the slice was harder than it should
   have been. If so, invoke `retro` here, while the session is still in context; a smooth slice
   skips it.

**A repository not set up yet** — no `.novibe.yml`, or no `.githooks/`? Before the first step,
say so in one line and that `/novibe:scaffold` sets it up: without the guard rails nothing holds a slice
to its steps. Go on without waiting for an answer.

**One slice, one session** — every step runs here, never in a subagent: the build
needs what was decided in requirements and architecture along the way. Only what a
step hands out itself, its research and its reviews, goes to an agent and comes back to it. To work
slices in parallel, give each its own session — an [agentbox](https://github.com/novibe-org/agentbox)
session, or a git worktree each, so neither waits on the other and their commits never cross. Two
slices that must share one checkout split the files between them — each owns the files it adds, and
a new slice adds a feature and a step file of its own rather than editing another's or the suite's
shared wiring, which the profile keeps additive by design. From requirements to architecture, move
on when nothing is open.

**Skipping is the driver's call.** A step that looks unnecessary — propose skipping it and wait
for an explicit yes; a slice that changes no structure skips the architecture by the rule above. No spec, no model, no tests yet means create the first one, not skip the
step.
