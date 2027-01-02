#!/bin/sh
[ "${ALLOW_SCENARIOS:-}" = "1" ] && exit 0
features=${FEATURES_DIR:-features}
git cat-file -e "HEAD:$features" 2>/dev/null || exit 0

# Every scenario that has a proof carries exactly one tier — @tier:ci runs on every push,
# @tier:on-demand is infrastructure-bound and runs on demand — and every parked scenario says
# why it is parked: @backlog is unwritten, @needs:<capability> is written but blocked on a host
# capability (@needs:buildkit, @needs:pty). The two are orthogonal: tier says where a proof runs,
# the park reason says why it is not running yet. A scenario parked @backlog needs no tier (it has
# no proof); one tagged @needs:<capability> is written, so it still declares its tier and still
# needs its steps — only its execution is deferred. The specification is checked as committed.
tree=$(mktemp -d "${TMPDIR:-/tmp}/nvscen.XXXXXX")
found=$(mktemp "${TMPDIR:-/tmp}/nvscen.XXXXXX")
git archive HEAD "$features" | tar -x -C "$tree"

find "$tree/$features" -name '*.feature' | sort | while IFS= read -r file; do
  awk -v FILE="${file#"$tree/"}" '
    function scan(arr, n,   i, t) {
      s_tier = 0; s_bl = 0; s_nd = 0; s_ndbad = 0
      for (i = 1; i <= n; i++) {
        t = arr[i]
        if (t == "@tier:ci" || t == "@tier:on-demand") s_tier++
        else if (t == "@backlog") s_bl = 1
        else if (t == "@needs" || t ~ /^@needs:/) { s_nd = 1; if (t !~ /^@needs:[a-z0-9][a-z0-9-]*$/) s_ndbad = 1 }
      }
    }
    function snap(prefix,   i) {
      scan(pt, pn)
      if (prefix == "feat") { feat_tier = s_tier; feat_bl = s_bl; feat_nd = s_nd; feat_ndbad = s_ndbad }
      else                  { rule_tier = s_tier; rule_bl = s_bl; rule_nd = s_nd; rule_ndbad = s_ndbad }
      pn = 0
    }
    function v(msg) { print FILE ":" NR ": " msg }
    BEGIN { pn = 0; feat_tier = feat_bl = feat_nd = feat_ndbad = 0; rule_tier = rule_bl = rule_nd = rule_ndbad = 0 }
    # A tag line: accumulate its tags, newest scope wins when a keyword follows.
    /^[[:space:]]*@/ {
      n = split($0, toks, /[[:space:]]+/)
      for (i = 1; i <= n; i++) if (toks[i] ~ /^@/) { pn++; pt[pn] = toks[i] }
      next
    }
    /^[[:space:]]*$/ { next }                         # blank lines keep pending tags
    /^[[:space:]]*#/ { next }                         # a comment is for the linter to catch, not us
    /^[[:space:]]*Feature:/      { snap("feat"); rule_tier = rule_bl = rule_nd = rule_ndbad = 0; next }
    /^[[:space:]]*Rule:/         { snap("rule"); next }
    /^[[:space:]]*Background:/   { pn = 0; next }
    /^[[:space:]]*(Scenario|Scenario Outline|Scenario Template|Example):/ {
      scan(pt, pn); pn = 0
      own_tier = s_tier; own_bl = s_bl; own_nd = s_nd; own_ndbad = s_ndbad

      # Effective park: the most specific scope that parks it governs.
      if (own_bl || own_nd)      { bl = own_bl; nd = own_nd; ndbad = own_ndbad }
      else if (rule_bl || rule_nd) { bl = rule_bl; nd = rule_nd; ndbad = rule_ndbad }
      else                       { bl = feat_bl; nd = feat_nd; ndbad = feat_ndbad }

      if (bl && nd) v("is parked both @backlog (unwritten) and @needs: (blocked) — it is one or the other")
      if (ndbad)    v("@needs: must name a capability, e.g. @needs:buildkit or @needs:pty")

      unwritten = (bl && !nd)
      if (!unwritten) {
        # Effective tier: own overrides rule overrides feature; exactly one must govern.
        if (own_tier > 0)      et = own_tier
        else if (rule_tier > 0) et = rule_tier
        else                   et = feat_tier
        if (et == 0) v("declares no proof tier — add @tier:ci or @tier:on-demand (on the scenario, its rule or the feature)")
        else if (et > 1) v("declares more than one proof tier — a scenario is proven in one place")
      }
      next
    }
    { pn = 0 }                                        # a step or narrative line ends a tag block
  ' "$file" >>"$found"
done

if [ -s "$found" ]; then
  echo "pre-push: the specification has scenarios whose proof is not pinned:" >&2
  sed 's/^/  /' "$found" >&2
  rm -rf "$tree" "$found"
  echo "pre-push: give each its tier and, if parked, its reason, or override: ALLOW_SCENARIOS=1 git push" >&2
  exit 1
fi
rm -rf "$tree" "$found"

# Step coverage: a written scenario — anything not parked @backlog — must have its steps defined,
# even when it is @needs:-blocked from running. When the profile declares a dry run in .novibe.yml
# (dry_run: a command that lists undefined or pending steps, with @backlog excluded), run it: any
# undefined step is a written scenario missing its proof. No dry run declared? The developer step
# and the runner cover it; grammar above is all this guard can check.
[ "${ALLOW_SCENARIOS_STEPS:-}" = "1" ] && exit 0
dry=$(git show "HEAD:.novibe.yml" 2>/dev/null | sed -n 's/^[[:space:]]*dry_run:[[:space:]]*//p')
[ -n "$dry" ] || exit 0
out=$(mktemp "${TMPDIR:-/tmp}/nvscen.XXXXXX")
if sh -c "$dry" >"$out" 2>&1 && ! grep -qiE 'undefined|pending' "$out"; then
  rm -f "$out"
  exit 0
fi
echo "pre-push: a written scenario is missing step definitions — its steps are undefined:" >&2
grep -iE 'undefined|pending' "$out" | sed 's/^/  /' >&2
rm -f "$out"
echo "pre-push: write the steps, park it @backlog if it is not written yet, or override: ALLOW_SCENARIOS_STEPS=1 git push" >&2
exit 1
