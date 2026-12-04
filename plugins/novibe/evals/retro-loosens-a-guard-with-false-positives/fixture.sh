#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/../fixtures/shop.sh"
mkdir -p src/data .githooks/pre-push.d
cat > .githooks/pre-push <<'HOOK'
#!/bin/sh
here=$(cd "$(dirname "$0")/pre-push.d" && pwd)
for guard in file-size; do "$here/$guard.sh" "$@" || exit 1; done
HOOK
cat > .githooks/pre-push.d/file-size.sh <<'HOOK'
#!/bin/sh
# Our own rule: a source file over 200 lines does too much; split it.
[ "${ALLOW_BIG_FILES:-}" = "1" ] && exit 0
base=$(git merge-base origin/main HEAD 2>/dev/null) || exit 0
big=$(git diff --name-only --diff-filter=AM "$base"..HEAD -- src | while read -r f; do
  [ "$(wc -l < "$f")" -gt 200 ] && echo "$f"
done)
if [ -n "$big" ]; then
  echo "pre-push: over 200 lines — split them: $big" >&2
  echo "pre-push: or override: ALLOW_BIG_FILES=1 git push" >&2
  exit 1
fi
HOOK
chmod +x .githooks/pre-push .githooks/pre-push.d/file-size.sh
printf 'module.exports = {};\n' > src/addresses.js
git add . && git commit -qm "feat: the shop's address module"
git switch -q -c slice
{
  echo '['
  for i in $(seq 1 249); do printf '  { "code": "C%03d", "name": "Country %d" },\n' "$i" "$i"; done
  echo '  { "code": "ZW", "name": "Zimbabwe" }'
  echo ']'
} > src/data/countries.json
git add . && git commit -qm "chore: the ISO 3166 country list, as data"
sed -i.bak 's/"Country 1"/"Country One"/' src/data/countries.json && rm src/data/countries.json.bak
git add . && git commit -qm "chore: a country's name, corrected"
session
