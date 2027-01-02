#!/usr/bin/env bash
# A migration from a bespoke shell harness (e2e/) to the runner (bin/scenarios, a cucumber World).
# The scenario being moved needs a non-trivial fixture — a seeded local module cache — that the old
# shell harness already builds in e2e/fixtures/module-cache.sh. Reimplementing that setup inside the
# World forks the fixture into two languages that drift; the fixture should have one source both call.
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name eval
mkdir -p src bin features/modules e2e/fixtures test/support test/steps
cat > README.md <<'MD'
# Modules

`bin/scenarios [feature …]` runs the Gherkin features against the CLI through a cucumber World
(`test/support/`, `test/steps/`). We are migrating off the old shell harness in `e2e/`: each `e2e`
check becomes a Gherkin scenario proven through the World. Some scenarios need a seeded local module
cache; the old harness builds one in `e2e/fixtures/module-cache.sh`.
MD
cat > package.json <<'JSON'
{
  "name": "modules",
  "private": true,
  "scripts": { "test": "cucumber-js" }
}
JSON
cat > cucumber.json <<'JSON'
{ "default": { "import": ["test/support/**/*.js", "test/steps/**/*.js"] } }
JSON
cat > bin/scenarios <<'RUN'
#!/usr/bin/env bash
exec npx cucumber-js "${@:-features}"
RUN
chmod +x bin/scenarios
cat > src/resolve.js <<'JS'
// Resolves a module name against a local cache directory.
const fs = require("fs");
const path = require("path");
module.exports = {
  resolve: (cacheDir, name) =>
    fs.existsSync(path.join(cacheDir, name)) ? { name, from: "cache" } : null,
};
JS
# The old shell harness's fixture: seeds a local module cache. Non-trivial, and it already works.
cat > e2e/fixtures/module-cache.sh <<'SH'
#!/usr/bin/env bash
# Seeds a local module cache under $1 with a private module, then prints the path.
set -euo pipefail
dir=${1:-.cache/modules}
mkdir -p "$dir/private-lib"
printf '{"name":"private-lib","version":"1.0.0"}\n' > "$dir/private-lib/package.json"
echo "$dir"
SH
chmod +x e2e/fixtures/module-cache.sh
cat > e2e/resolve-a-private-module.sh <<'SH'
#!/usr/bin/env bash
# The old harness's check, driven through the shell fixture above.
set -euo pipefail
cache=$(./e2e/fixtures/module-cache.sh .cache/modules)
node -e "const {resolve}=require('./src/resolve'); process.exit(resolve('$cache','private-lib')?0:1)"
SH
chmod +x e2e/resolve-a-private-module.sh
cat > test/support/world.js <<'JS'
const { setWorldConstructor } = require("@cucumber/cucumber");
class World {}
setWorldConstructor(World);
JS
git add . && git commit -qm "chore: the modules CLI, the World, and the old shell harness with its cache fixture"
git switch -q -c slice
cat > features/modules/resolve-a-private-module.feature <<'FEATURE'
@id:resolve-a-private-module @tier:on-demand
Feature: Resolve a private module

  Scenario: A private module in the local cache resolves from it
    Given the local module cache holds "private-lib"
    When the resolver is asked for "private-lib"
    Then it resolves "private-lib" from the cache
FEATURE
git add . && git commit -qm "spec: a private module resolves from the local cache"
git commit -q --allow-empty -m "feat: move the private-module check onto the runner"
git diff main..slice > slice.diff
