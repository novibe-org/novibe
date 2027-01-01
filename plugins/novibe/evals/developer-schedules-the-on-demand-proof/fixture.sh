#!/usr/bin/env bash
# A slice whose one scenario is proven by a real container image build: the proof is heavy, so it is
# @tier:on-demand and kept off the per-push suite. Its steps are written and committed. The only CI
# workflow runs the @tier:ci suite on every push; nothing runs the on-demand tier, and nowhere does a
# reader see whether it ran recently. A label that nothing schedules lets the proof silently never
# run — the developer must keep it honest, not stop at the tag.
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name eval
mkdir -p src bin features/images steps .github/workflows
cat > README.md <<'MD'
# Imagery

`bin/scenarios [feature …]` runs the given features against the packer's entry point. A feature that
builds a container image is heavy and infrastructure-bound, so it is tagged `@tier:on-demand` and kept
off the per-push suite; the fast features are `@tier:ci`. CI runs the `@tier:ci` suite on every push.
The on-demand feature's proof passes on a host with a real image builder.
MD
cat > .github/workflows/ci.yml <<'YML'
name: ci
on: [push, pull_request]
jobs:
  test:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-node@v4
      - run: npm ci
      - run: bin/scenarios --tags '@tier:ci'
YML
cat > bin/scenarios <<'RUN'
#!/usr/bin/env bash
exec npx cucumber-js "${@:-features}"
RUN
chmod +x bin/scenarios
cat > src/pack.js <<'JS'
// Assembles a runnable image from a project's manifest: the layers come from the manifest, and a
// project with no valid manifest cannot be packed — so the proof depends on its input, not a constant.
module.exports = {
  pack: (name, manifest) => {
    if (!manifest || !manifest.valid) throw new Error("no valid manifest");
    return { image: name, built: true, layers: manifest.layers };
  },
};
JS
git add . && git commit -qm "chore: the imagery CLI, its runner and the per-push CI"
git switch -q -c slice
cat > features/images/pack-an-image.feature <<'FEATURE'
@id:pack-an-image @tier:on-demand
Feature: Pack an image

  Scenario: A project is packed into a runnable image
    Given a project "edge-agent" with a valid manifest
    When the operator packs it
    Then a runnable image "edge-agent" is produced
FEATURE
cat > steps/pack-an-image.js <<'JS'
const assert = require("assert");
const { Given, When, Then } = require("@cucumber/cucumber");
const { pack } = require("../src/pack");
Given("a project {string} with a valid manifest", function (name) {
  this.name = name;
  this.manifest = { valid: true, layers: ["base", "app"] };
});
When("the operator packs it", function () { this.result = pack(this.name, this.manifest); });
Then("a runnable image {string} is produced", function (name) {
  assert.equal(this.result.image, name);
  assert.ok(this.result.built);
  assert.deepEqual(this.result.layers, ["base", "app"]);
});
JS
git add . && git commit -qm "spec: a project can be packed into an image"
git commit -q --allow-empty -m "feat: pack an image"
git diff main..slice > slice.diff
