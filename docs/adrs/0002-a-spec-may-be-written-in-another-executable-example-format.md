---
status: rejected
date: 2026-12-09
---

# A spec may be written in another executable example format than Gherkin

## Context and Problem Statement

NoVibe holds what the driver agreed in Gherkin, and ADR 0001 lets any Gherkin runner run it behind
`bin/scenarios`. Gherkin is not tied to an API: a scenario drives whatever someone outside sees, a
library's functions or a stream's records as well as an endpoint. Yet some examples read worse as
sentences than in their own shape: records in and records out, a command and its output, a row of
values and the price they make.

Can a repository hold its spec in another format without losing what Gherkin gives NoVibe?

## Considered Options

* Gherkin only, with records kept as tables inside a scenario
* Another format, where it meets the same contract as Gherkin
* No executable spec where Gherkin does not fit: acceptance criteria, with tests written to them

## Decision Outcome

Chosen option: "Gherkin only, with records kept as tables", because the one trial of the question
found no example that needed another format.

The trial replayed one change to a stream-processing service from its base, twice with the same
driver's answers: once in Gherkin sentences, once asked for a table-shaped format. Asked for a
table, the agent wrote Gherkin data tables — one row per event, what came in and what subscribers
saw after it — run by the runner the service already had, with no parser and no new glue. That
run cost about 7% fewer tokens and 25% fewer tool calls, and its spec read as a log of events.

So a scenario whose examples are records keeps them in a table, and a table of events counts as
one `When`–`Then` pair. A format other than Gherkin is decided again only when a repository has
examples that a Gherkin table holds worse — a command's transcript, say — with a trial on it.

This repository has no architecture model yet, so this ADR shapes no view.

### Consequences

* Good, because there stays one format, one lint and one results stream for cockpit.
* Good, because a repository whose examples are records keeps them as records, in a table.
* Bad, because a command's transcript or a long golden output still has to be written as steps or
  tables until a repository shows that it reads worse there.

## Pros and Cons of the Options

### Another format, where it meets the same contract

* Good, because each example keeps its own shape.
* Bad, because every such format needs its own lint, its own backlog tag and its own results for
  cockpit, and the trial showed no need for one.

### Acceptance criteria, with tests written to them

* Good, because nothing has to run the spec.
* Bad, because tests written to criteria drift from them, which is what NoVibe exists to stop.
