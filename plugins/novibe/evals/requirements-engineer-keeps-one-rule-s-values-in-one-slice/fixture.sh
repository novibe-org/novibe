#!/usr/bin/env bash
# A mobile network's gateway that admits devices by their SIM, with the driver's next idea.
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name eval
mkdir -p features/data-session
cat > features/data-session/open-data-session.feature <<'FEATURE'
@id:GW-100
Feature: Open a data session
  As a device owner
  I want my device to get online with its SIM
  So that it can send its data

  Scenario: An active SIM opens a data session
    Given SIM 8901 is active and belongs to device 55
    When device 55 asks to open a data session
    Then device 55 is online
FEATURE
git add . && git commit -qm "spec: an active SIM opens a data session"
