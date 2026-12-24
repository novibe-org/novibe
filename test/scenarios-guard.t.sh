#!/bin/sh
# Proves .githooks/pre-push.d/scenarios.sh red on the faults it exists to catch and green on a
# well-marked specification. Each case builds a throwaway repo, commits a feature, and runs the
# guard against HEAD, the way pre-push does. Run from anywhere: it finds the guard by this file.
set -u
here=$(cd "$(dirname "$0")" && pwd)
guard=$here/../.githooks/pre-push.d/scenarios.sh
fail=0

run() {
  want=$1 name=$2 feature=$3 novibe=${4:-}
  repo=$(mktemp -d "${TMPDIR:-/tmp}/nvscentest.XXXXXX")
  (
    cd "$repo" || exit 1
    git init -q
    git config user.email t@e && git config user.name t
    mkdir -p features
    printf '%s' "$feature" >features/f.feature
    [ -n "$novibe" ] && printf '%s' "$novibe" >.novibe.yml
    git add -A && git commit -qm spec
    "$guard" </dev/null >/dev/null 2>&1
  )
  got=$?
  rm -rf "$repo"
  if { [ "$want" = red ] && [ "$got" -ne 0 ]; } || { [ "$want" = green ] && [ "$got" -eq 0 ]; }; then
    echo "ok   $want $name"
  else
    echo "FAIL $want $name (exit $got)"; fail=1
  fi
}

CI='@id:x @tier:ci
Feature: Pay

  Scenario: An order is paid
    Given a thing
    Then it holds
'
run green "a tiered scenario passes" "$CI"

UNTIERED='@id:x
Feature: Pay

  Scenario: An order is paid
    Given a thing
    Then it holds
'
run red "a written scenario with no tier is caught" "$UNTIERED"

FEAT_TIER='@id:x @tier:ci
Feature: Pay

  Scenario: One
    Given a thing
    Then it holds

  Scenario: Two
    Given a thing
    Then it holds
'
run green "a feature-level tier covers its scenarios" "$FEAT_TIER"

BACKLOG='@id:x
Feature: Pay

  @backlog
  Scenario: Not built yet
    Given a thing
    Then it holds
'
run green "an unwritten @backlog scenario needs no tier" "$BACKLOG"

NEEDS='@id:x @tier:on-demand
Feature: Pay

  @needs:pty
  Scenario: Survives a dropped connection
    Given a thing
    Then it holds
'
run green "a @needs: scenario with a tier passes grammar" "$NEEDS"

NEEDS_NOTIER='@id:x
Feature: Pay

  @needs:buildkit
  Scenario: Builds an image
    Given a thing
    Then it holds
'
run red "a @needs: scenario still declares a tier" "$NEEDS_NOTIER"

NEEDS_BARE='@id:x @tier:ci
Feature: Pay

  @needs
  Scenario: Blocked on nothing named
    Given a thing
    Then it holds
'
run red "a @needs without a capability is caught" "$NEEDS_BARE"

BOTH='@id:x @tier:ci
Feature: Pay

  @backlog @needs:pty
  Scenario: Parked two ways
    Given a thing
    Then it holds
'
run red "a scenario parked both @backlog and @needs: is caught" "$BOTH"

TWO_TIERS='@id:x
Feature: Pay

  @tier:ci @tier:on-demand
  Scenario: Proven in two places
    Given a thing
    Then it holds
'
run red "two tiers on one scenario are caught" "$TWO_TIERS"

# Step coverage: a written scenario whose steps the dry run reports undefined is caught; a clean
# dry run passes. @backlog is excluded by the project's own dry-run command, so it never trips this.
run red "the dry run's undefined steps fail a written scenario" "$CI" \
  'dry_run: printf "Scenario: An order is paid\n  Undefined step: Given a thing\n"
'
run green "a clean dry run passes" "$CI" \
  'dry_run: printf "1 scenario (1 passed)\n"
'

exit $fail
