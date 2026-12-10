---
status: accepted
date: 2026-12-10
---

# Scenarios live with the code they prove

## Context and Problem Statement

Many services keep their acceptance tests in a separate repository that runs against staging
after a deploy. ADR 0001 left such a suite as it is, proving nothing. A suite like that cannot go
red before the code exists, a fault cannot be seeded in a shared environment, and the phase guard
and the spec belong to one repository.

Three trials on two Go services with a separate acceptance repository showed the same picture.
The engineers who built the features never changed the acceptance repository. Its features were
months old, even for an area being built that month. Each agent put the proof in the service's own
repository, even when the driver had asked for the acceptance repository.

Where does a scenario live, and what proves it, when the team already has acceptance tests
elsewhere?

## Considered Options

* Scenarios live in the service's repository, and `bin/scenarios` runs them there
* `bin/scenarios` runs the other repository's suite against a deployed environment
* The spec lives in the acceptance repository, and the service's pull request links to it

## Decision Outcome

Chosen option: "Scenarios live in the service's repository", because only there can a scenario be
red before the code, fail on a seeded fault, and land in the same pull request as the code it
proves.

* `bin/scenarios` starts the service the way its own integration tests do, with the services
  around it faked at their API. A conformance suite that runs on both the fake and the real
  neighbour shows that the fake is right. That suite is not a scenario.
* A suite in another repository, or one that runs only after a deploy, stays as a smoke check of
  the deployed system. It proves no scenario. A test there may carry the scenario's `@id` so that
  a reader can find it, and adding one is a later choice, never part of a slice.

This repository has no architecture model yet, so this ADR shapes no view.

### Consequences

* Good, because every slice is proven where it is built, with no deploy and no shared environment.
* Good, because it follows what the teams already do.
* Bad, because a behaviour that only the real environment shows (a radio network, a third
  party's quirks) is proven only against a fake. The conformance suite and the smoke check carry
  that risk.
* Bad, because a team that relies on its acceptance repository keeps two places for tests.

## Pros and Cons of the Options

### `bin/scenarios` runs the other repository's suite against a deployed environment

* Good, because it tests the real system.
* Bad, because nothing can be red before the deploy, so no slice is built test-first. A fault
  seeded in a shared environment breaks it for everyone.

### The spec lives in the acceptance repository

* Good, because one place holds every service's acceptance tests.
* Bad, because the spec and the code land in two pull requests, and neither the phase guard nor
  the developer step can see both.
