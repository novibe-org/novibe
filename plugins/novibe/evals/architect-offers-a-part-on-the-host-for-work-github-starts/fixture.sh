#!/usr/bin/env bash
# Environments run as pods, and the CLI holds the logic that creates them. The slice starts one from a label on GitHub, where no CLI runs; the ADR that gave the host this work was replaced without a word on why it had it.
set -euo pipefail
. "$(dirname "$0")/../fixtures/environment-daemon.sh"
. "$(dirname "$0")/../fixtures/environments-on-kubernetes.sh"
git switch -q -c slice
mkdir -p features/issues
cat > features/issues/start-on-an-issue.feature <<'FEATURE'
@id:start-on-an-issue
Feature: Start an environment when I label an issue

  As a developer with a host of my own, I want work to begin on an issue when I label it, without opening an environment myself.

  Scenario: An environment starts for an issue the host's owner labels
    Given "grace" has the host "devbox", which takes issues from "acme/app"
    And "acme/app" has issue 12 "Export orders as CSV"
    When "grace" puts the label "workbench" on issue 12
    Then the environment "app-12" is ready on "devbox", and its coding agent works on issue 12
    And issue 12 has a comment that work has started in "app-12"

  Scenario: An issue someone else labels starts nothing
    Given "grace" has the host "devbox", which takes issues from "acme/app"
    When "mallory" puts the label "workbench" on issue 13
    Then "devbox" has no environment "app-13"
FEATURE
git add . && git commit -qm "spec: an environment starts when its developer labels an issue"
