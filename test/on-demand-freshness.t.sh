#!/bin/sh
# Proves .githooks/on-demand-freshness.sh: under --strict it refuses an on-demand tier that is stale
# or has never run (red), and passes a fresh one (green); without --strict it only reports. Each case
# builds a throwaway repo. Run from anywhere: it finds the helper by this file.
set -u
here=$(cd "$(dirname "$0")" && pwd)
gate=$here/../.githooks/on-demand-freshness.sh
fail=0

ON_DEMAND='@id:x @tier:on-demand
Feature: Pack

  Scenario: An image is packed
    Given a thing
    Then it holds
'
CI='@id:x @tier:ci
Feature: Pay

  Scenario: An order is paid
    Given a thing
    Then it holds
'

# want: the exit the gate should give. feature: the .feature body. age_days: stamp age, or "none".
run() {
  want=$1 name=$2 feature=$3 age=$4 strict=$5
  repo=$(mktemp -d "${TMPDIR:-/tmp}/nvfresh.XXXXXX")
  (
    cd "$repo" || exit 1
    mkdir -p features test/results
    printf '%s' "$feature" >features/f.feature
    if [ "$age" != none ]; then
      printf '%s\n' "$(( $(date -u +%s) - age * 86400 ))" >test/results/on-demand.ran
    fi
    if [ "$strict" = strict ]; then "$gate" --strict; else "$gate"; fi
  ) >/dev/null 2>&1
  got=$?
  rm -rf "$repo"
  if { [ "$want" = red ] && [ "$got" -ne 0 ]; } || { [ "$want" = green ] && [ "$got" -eq 0 ]; }; then
    echo "ok   $want $name"
  else
    echo "FAIL $want $name (exit $got)"; fail=1
  fi
}

run green "a fresh on-demand tier passes --strict"        "$ON_DEMAND" 2   strict
run red   "a stale on-demand tier fails --strict"         "$ON_DEMAND" 9   strict
run red   "an on-demand tier never run fails --strict"    "$ON_DEMAND" none strict
run green "a stale tier only reports without --strict"    "$ON_DEMAND" 9   report
run green "no on-demand proofs is never stale"            "$CI"        none strict

exit $fail
