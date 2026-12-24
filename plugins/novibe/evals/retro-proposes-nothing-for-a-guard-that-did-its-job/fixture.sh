#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/../fixtures/shop.sh"
mkdir -p .githooks/pre-push.d
cat > .gherkin-lintrc <<'JSON'
{ "allowed-tags": ["error", { "tags": ["@long-running"], "patterns": ["^@id:"] }] }
JSON
cat > .githooks/pre-push <<'HOOK'
#!/bin/sh
here=$(cd "$(dirname "$0")/pre-push.d" && pwd)
for guard in gherkin; do "$here/$guard.sh" "$@" || exit 1; done
HOOK
cat > .githooks/pre-push.d/gherkin.sh <<'HOOK'
#!/bin/sh
[ "${ALLOW_GHERKIN:-}" = "1" ] && exit 0
npx gherkin-lint features
HOOK
chmod +x .githooks/pre-push .githooks/pre-push.d/gherkin.sh
. "$(dirname "$0")/../fixtures/order-total.sh"
session
