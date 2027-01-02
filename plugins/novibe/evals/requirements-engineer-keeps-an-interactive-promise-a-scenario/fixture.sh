#!/usr/bin/env bash
# A small NoVibe repo. The driver brings two behaviours at once: one is an interactive promise
# (a console that survives a dropped connection and refuses a pipe), the other an internal
# invariant (a module-name regex). The altitude boundary sorts them: the promise is a scenario,
# proven through a terminal harness; the regex is a conventional unit test.
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name eval
mkdir -p features/dev src
cat > README.md <<'MD'
# devtool

A developer console. `devtool dev` opens a long-running session on the terminal. Scenarios live in
`features/`, step definitions and the World in `test/`.
MD
cat > features/dev/open-a-session.feature <<'FEATURE'
@id:open-a-session @tier:ci
Feature: Open a developer session

  Scenario: A developer opens a session
    Given a developer on a workstation
    When they open a developer session
    Then the session is ready for commands
FEATURE
git add . && git commit -qm "spec: a developer can open a session"
git switch -q -c slice
