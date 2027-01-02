#!/bin/sh
[ "${ALLOW_PHASE:-}" = "1" ] && exit 0
# The default branch is the remote's, not always main.
remote=${1:-origin}
default=$(git symbolic-ref -q --short "refs/remotes/$remote/HEAD" 2>/dev/null) && default=${default#"$remote/"}
[ -n "$default" ] || default=$(git ls-remote --symref "$remote" HEAD 2>/dev/null | sed -n 's#^ref: refs/heads/\(.*\)	HEAD$#\1#p')
[ -n "$default" ] || default=main
[ "$(git symbolic-ref --short HEAD 2>/dev/null)" = "$default" ] && exit 0
base=$(git merge-base "$remote/$default" HEAD 2>/dev/null) || {
  echo "pre-push: no $remote/$default to compare with, so the phases are not checked." >&2
  exit 0
}

# A spec: commit touches only the spec, an arch: commit only the model and ADRs, any other neither.
# A merge is held to the same rule for what its conflict resolution changed.
features=${FEATURES_DIR:-features}
model=${ARCHITECTURE_DIR:-docs/architecture}
adrs=${ADRS_DIR:-docs/adrs}
shallow=$(git rev-parse --git-path shallow)
# One path a line, as it is: -z, as git quotes an unusual one, ? for a line break in it, and bytes, as it need not be UTF-8.
changed_files() {
  if [ "$2" -eq 2 ]; then
    git show --remerge-diff --no-renames --format= --name-only -z "$1"
  elif grep -qx "$1" "$shallow" 2>/dev/null; then
    git diff-tree --no-commit-id --name-only -z -r "$1"
  else
    git diff-tree --root --no-commit-id --name-only -z -r "$1"
  fi | LC_ALL=C tr '\n\0' '?\n'
}
found=$(mktemp "${TMPDIR:-/tmp}/nvphase.XXXXXX")
git rev-list "$base"..HEAD | while read -r sha; do
  # A repository that puts the ticket first keeps it: "PROJ-12: spec: …", "[PROJ-12] spec: …".
  case "$(git log -1 --format=%s "$sha" | sed -E 's/^(\[?[A-Z][A-Z0-9_]*-[0-9]+\]?[:,]?[[:space:]]*)+//')" in
    spec:*|spec\(*) phase=spec ;;
    arch:*|arch\(*) phase=arch ;;
    *) phase=code ;;
  esac
  parents=$(($(git rev-list --parents -n 1 "$sha" | wc -w) - 1))
  if [ "$parents" -gt 2 ]; then
    echo "  $(git log -1 --format='%h %s' "$sha")  ->  git cannot show what it changed itself: merge one branch at a time" >>"$found"
    continue
  fi
  changed_files "$sha" "$parents" | while IFS= read -r file; do
    [ -n "$file" ] || continue
    case "$file" in
      "$features"/*) kind=spec ;;
      "$model"/*|"$adrs"/*) kind=arch ;;
      *) kind=code ;;
    esac
    [ "$kind" = "$phase" ] || echo "  $(git log -1 --format='%h %s' "$sha")  ->  $file" >>"$found"
  done
done
if [ -s "$found" ]; then
  echo "pre-push: these commits touch files outside their phase:" >&2
  cat "$found" >&2
  rm -f "$found"
  echo "pre-push: spec: for $features, arch: for $model and $adrs, any other commit for the rest." >&2
  echo "pre-push: split the commit, or override: ALLOW_PHASE=1 git push" >&2
  exit 1
fi
rm -f "$found"
exit 0
