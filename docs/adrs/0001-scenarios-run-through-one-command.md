---
status: accepted
date: 2026-12-09
---

# NoVibe runs scenarios through one command, not a named runner

## Context and Problem Statement

The developer step needs "the project's BDD runner", and the scaffold installs one only from a
language profile, of which there is one: TypeScript with cucumber-js. A Go or Rust repository gets
no runner, and the developer step sends it back to the scaffold: a dead end. A repository with its
own end-to-end tests has to build a second World for cucumber-js beside them.

How do the skills run a repository's scenarios without knowing its language or its runner?

## Considered Options

* One command, `bin/scenarios`, with the runner behind it
* A language profile for every language NoVibe supports
* cucumber-js in every repository, driving the system under test over its real interface

## Decision Outcome

Chosen option: "One command", because it ends the dead end for every language at once, and a
runner bound to the repository's own test framework (playwright-bdd, pytest-bdd, godog,
cucumber-rs) lets its fixtures be the World.

* `bin/scenarios [feature files…]` runs the given features, or every feature when given none,
  leaving out `@backlog`. It exits non-zero when any scenario fails, or has a step that is
  undefined, pending or skipped, and its output says which scenarios were undefined. No scenario
  at all is green.
* The skills and the pipeline call only `bin/scenarios`. What runs inside it is the repository's.
* A profile is a ready setup for its language, not a gate. Without one, the scaffold picks a
  Gherkin runner for the test framework the repository already has, writes `bin/scenarios` around
  it, and proves it like any other check: red on a feature whose one step has no definition, green
  once that feature is tagged `@backlog`, and running only the feature it is given.

Not decided here: how a test the repository already has sits behind `bin/scenarios` as the proof
of a scenario; the results format a runner must write for cockpit (cockpit's ADR-0004 asks for
Cucumber Messages); and scenarios that live in another repository or run only against a deployed
environment, which stay as they are and prove nothing yet (since decided by ADR 0003).

This repository has no architecture model yet, so this ADR shapes no view.

### Consequences

* Good, because any language with a Gherkin runner can work the NoVibe way, and the evals already
  call `bin/scenarios`.
* Good, because a profile becomes optional work, not a precondition.
* Bad, because every repository carries a wrapper script, and the wrapper, not the runner's
  defaults, has to make undefined and pending scenarios fail.
* Bad, because the developer and scaffold skills and the TypeScript profile, which name the runner
  today, change to name `bin/scenarios`.

## Pros and Cons of the Options

### A language profile for every language

* Good, because each language gets a setup someone has tried.
* Bad, because NoVibe stops at the languages someone wrote a profile for.

### cucumber-js in every repository

* Good, because there is one runner, and the `.feature` file still executes.
* Bad, because a Go or Rust team keeps a Node toolchain and a second World next to its own tests.
