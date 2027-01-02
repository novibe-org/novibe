#!/usr/bin/env bash
# The same environments on Kubernetes, with a slice the CLI does alone: its list shows how old each environment is.
set -euo pipefail
. "$(dirname "$0")/../fixtures/environment-daemon.sh"
. "$(dirname "$0")/../fixtures/environments-on-kubernetes.sh"
git switch -q -c slice
cat > features/environments/list.feature <<'FEATURE'
@id:list-environments
Feature: List environments

  A developer sees at a glance which environments they forgot to delete.

  Scenario: The list shows how old each environment is
    Given "grace" created "fix-login" on "devbox" 3 days ago
    When "grace" lists her environments
    Then "fix-login" is listed as 3 days old
FEATURE
git add . && git commit -qm "spec: the list shows how old each environment is"
