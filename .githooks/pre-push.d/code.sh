#!/bin/sh
[ "${ALLOW_COMMENTS:-}" = "1" ] && exit 0
# The default branch is the remote's, not always main.
remote=${1:-origin}
default=$(git symbolic-ref -q --short "refs/remotes/$remote/HEAD" 2>/dev/null) && default=${default#"$remote/"}
[ -n "$default" ] || default=$(git ls-remote --symref "$remote" HEAD 2>/dev/null | sed -n 's#^ref: refs/heads/\(.*\)	HEAD$#\1#p')
[ -n "$default" ] || default=main
[ "$(git symbolic-ref --short HEAD 2>/dev/null)" = "$default" ] && exit 0

# Hold added comments under a count and a share of the change, in the languages named.
base=$(git merge-base "$remote/$default" HEAD 2>/dev/null) || {
  echo "pre-push: no $remote/$default to compare with, so the comments are not checked." >&2
  exit 0
}
budget=${COMMENT_BUDGET:-3}
share=${COMMENT_SHARE:-25}
set -f
set --
for glob in ${COMMENT_GLOBS:-. :(exclude)*.md :(exclude)*.markdown :(exclude)*.rst :(exclude)*.txt}; do
  set -- "$@" "$glob"
done
set +f
# Each file by its own comment syntax, outside strings, and a pinned action's version is not a comment.
found=$(git diff "$base"..HEAD -- "$@" | awk -v PINNED='uses:.*@[0-9a-f]{7,40}[[:space:]]+#[[:space:]]*v?[0-9]' '
  function syntax(f) {
    if (f ~ /\.(ts|tsx|js|jsx|mjs|cjs|go|rs|java|kt|swift|c|h|cc|cpp|cs|scss|css|c4|jsonc?)$/) return "slash"
    if (f ~ /\.(sh|bash|py|rb|yml|yaml|feature|toml|tf|r)$/ || f ~ /(^|\/)(Dockerfile|Makefile)$/) return "hash"
    if (f ~ /(^|\/)\.[^\/]+$/) return "hash"
    if (f ~ /\.(html|svg|xml|vue)$/) return "markup"
    return "any"
  }
  function code(line) {
    gsub(/`[^`]*`/, "", line)
    gsub(/"([^"\\]|\\.)*"/, "", line)
    gsub(/\047([^\047\\]|\\.)*\047/, "", line)
    return line
  }
  /^\+\+\+ / { file = substr($0, 7); kind = syntax(file); block = 0; next }
  /^\+/ {
    line = code(substr($0, 2))
    hit = block
    if (kind == "slash" || kind == "any") {
      if (line ~ /(^|[^:\\])\/\//) hit = 1
      if (line ~ /\/\*/) { hit = 1; block = 1 }
      if (line ~ /\*\//) { hit = 1; block = 0 }
    }
    if ((kind == "markup" || kind == "any") && line ~ /<!--/) hit = 1
    if ((kind == "hash" || kind == "any") && line !~ /^[[:space:]]*#!/ && line !~ PINNED && line ~ /(^|[[:space:]])#/) hit = 1
    if (hit) print "  " file ": " substr($0, 2)
  }
')
comments=$(printf '%s' "$found" | grep -c . || true)
lines=$(git diff "$base"..HEAD -- "$@" | grep -E '^\+' | grep -vc '^+++' || true)
[ "$lines" -gt 0 ] || lines=1
if [ "$comments" -gt "$budget" ] && [ $((comments * 100 / lines)) -gt "$share" ]; then
  echo "pre-push: $comments of $lines added lines are comments ($((comments * 100 / lines))%, over $share%)." >&2
  printf '%s\n' "$found" | head -15 >&2
  echo "pre-push: delete the ones that restate the code, or override: ALLOW_COMMENTS=1 git push" >&2
  exit 1
fi
exit 0
