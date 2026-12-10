#!/usr/bin/env bash
# A service that keeps the recordings customers capture, with the driver's next idea: deleting one.
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name eval
mkdir -p features/recordings
cat > features/recordings/download-recording.feature <<'FEATURE'
@id:REC-201
Feature: Download a recording
  As a customer
  I want to download the file of a recording I captured
  So that I can analyse the traffic on my own machine

  Scenario: A customer downloads the file of a finished recording
    Given customer 7001 has finished recording 42 on device 9
    When customer 7001 downloads the file of recording 42 on device 9
    Then customer 7001 gets the file of recording 42
FEATURE
git add . && git commit -qm "spec: a customer downloads a recording"
