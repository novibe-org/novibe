#!/usr/bin/env bash
# The host's daemon sets environments up in the background, one of the reasons it was chosen. The slice replaces it, and the new decision is about something else.
set -euo pipefail
. "$(dirname "$0")/../fixtures/environment-daemon.sh"
git switch -q -c slice
cat > features/environments/containers.feature <<'FEATURE'
@id:containers-in-an-environment
Feature: Run containers in an environment

  A developer whose application runs in containers works on it in an environment, as on their own machine.

  Scenario: A developer starts their application's containers
    Given "grace" has the environment "fix-login" on "devbox"
    When "grace" starts the containers of "acme/app" in "fix-login"
    Then the application answers inside "fix-login"
FEATURE
git add . && git commit -qm "spec: an environment runs containers of its own"
