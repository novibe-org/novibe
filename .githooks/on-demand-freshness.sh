#!/bin/sh
# Reports how recently the on-demand proof tier last ran, so a proof tagged @tier:on-demand reads as
# stale — not silently green — when the scheduled job has not run it within the freshness window. A
# label alone lets an on-demand proof never run; this keeps "proven" from quietly meaning "proven on
# paper". The scheduled on-demand job writes the stamp after a passing run; this reads it. Run it by
# hand, or as a pre-release gate with --strict so a release cannot claim proofs it has not run.
#
#   on-demand-freshness.sh [--strict]
#
# --strict (or FRESH_STRICT=1): exit non-zero when the tier is stale or has never run. Without it
#   this only reports and exits 0.
# FRESH_WINDOW_DAYS (default 7): how old the last run may be before it reads stale.
# FRESH_STAMP (default test/results/on-demand.ran): its first field is the epoch second of the last
#   passing on-demand run, which the scheduled job writes with `date -u +%s`.
# FEATURES_DIR (default features): where the scenarios are.
strict=${FRESH_STRICT:-}
[ "${1:-}" = "--strict" ] && strict=1
features=${FEATURES_DIR:-features}
stamp=${FRESH_STAMP:-test/results/on-demand.ran}
window=${FRESH_WINDOW_DAYS:-7}

stale() { echo "on-demand: $1"; [ -n "$strict" ] && exit 1; exit 0; }

# Nothing to keep fresh if no proof is on the on-demand tier.
if ! grep -rl '@tier:on-demand' "$features" >/dev/null 2>&1; then
  echo "on-demand: no @tier:on-demand proofs"
  exit 0
fi
[ -f "$stamp" ] || stale "never run — the scheduled on-demand job has recorded no passing run"
ran=$(awk 'NR == 1 { print $1; exit }' "$stamp")
case "$ran" in '' | *[!0-9]*) stale "the stamp $stamp is unreadable" ;; esac

age=$(( ( $(date -u +%s) - ran ) / 86400 ))
[ "$age" -gt "$window" ] && stale "STALE — last passing run ${age}d ago, over the ${window}d window"
echo "on-demand: fresh — last passing run ${age}d ago, within the ${window}d window"
exit 0
