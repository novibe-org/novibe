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

# One short word, so nothing else in the file reaches the session as an instruction.
setting() {
  tr -d '\r' <"$project/.novibe.yml" |
    sed -n "s/^$1: *[\"']\{0,1\}\([A-Za-z0-9][A-Za-z0-9._/-]\{0,63\}\)[\"']\{0,1\} *\(#.*\)\{0,1\}$/\1/p" | head -n 1
}
tracker=$(setting issue_tracker)
if [ -n "$tracker" ] && [ "$tracker" != none ]; then
  key=$(setting project)
  echo "Its issue tracker is $tracker${key:+, project $key}: new work for later is a ticket there, not a \`@backlog\` scenario."
fi

plugin=$(sed -n 's/^ *"version": *"\([^"]*\)".*/\1/p' "${CLAUDE_PLUGIN_ROOT}/.claude-plugin/plugin.json")
installed=$(cat "$project/.githooks/VERSION" 2>/dev/null || true)
if [ -z "$installed" ]; then
  echo "Its guard rails are not installed. Propose that the driver run \`/novibe:scaffold\` first."
elif [ "$installed" != "$plugin" ] &&
     [ "$(printf '%s\n%s\n' "$installed" "$plugin" | sort -V | head -n 1)" = "$installed" ]; then
  echo "Its guard rails are from v$installed, the plugin is v$plugin. Propose that the driver run \`/novibe:scaffold\` to update them."
fi
