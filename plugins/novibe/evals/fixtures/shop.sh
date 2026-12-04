case_dir=$(cd "$(dirname "$0")" && pwd)
plugin_dir=$(cd "$case_dir/../.." && pwd)
git init -q -b main
git config user.email eval@example.com
git config user.name eval
mkdir -p .githooks src bin features/orders features/step_definitions
echo '# This repository works the NoVibe way' > .novibe.yml
sed -n 's/^ *"version": *"\([^"]*\)".*/\1/p' "$plugin_dir/.claude-plugin/plugin.json" > .githooks/VERSION
cat > package.json <<'JSON'
{ "name": "shop", "private": true, "devDependencies": { "@cucumber/cucumber": "^11.0.0" } }
JSON
cat > bin/scenarios <<'RUN'
#!/usr/bin/env bash
exec npx cucumber-js "${@:-features}"
RUN
chmod +x bin/scenarios

session() {
  cp "$case_dir/session.md" .
  git add session.md && git commit -qm "docs: the slice's session"
  git diff main..slice -- . ':(exclude)session.md' > slice.diff
}
