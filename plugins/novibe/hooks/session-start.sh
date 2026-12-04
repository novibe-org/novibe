#!/bin/sh
# Only in a repository that says it works the NoVibe way.
project=${CLAUDE_PROJECT_DIR:-.}
[ -f "$project/.novibe.yml" ] || exit 0

cat <<'TEXT'
This repository works the NoVibe way. Before writing a spec, the architecture or code, invoke the
skill for that step, even when the request names the fix:
- a spec (`features/`): `novibe:requirements-engineer`
- the architecture (`docs/architecture/`, `docs/adrs/`): `novibe:architect`
- code: `novibe:developer`
A new feature or behaviour, from idea to code: `novibe:novibe`. A typo, a question or a doc
change needs none.
TEXT

plugin=$(sed -n 's/^ *"version": *"\([^"]*\)".*/\1/p' "${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json")
installed=$(cat "$project/.githooks/VERSION" 2>/dev/null || true)
if [ -z "$installed" ]; then
  echo "Its guard rails are not installed. Propose that the driver run \`/novibe:scaffold\` first."
elif [ "$installed" != "$plugin" ] &&
     [ "$(printf '%s\n%s\n' "$installed" "$plugin" | sort -V | head -n 1)" = "$installed" ]; then
  echo "Its guard rails are from v$installed, the plugin is v$plugin. Propose that the driver run \`/novibe:scaffold\` to update them."
fi
