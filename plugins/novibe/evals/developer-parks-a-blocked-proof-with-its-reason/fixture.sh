#!/usr/bin/env bash
# A slice whose one scenario is proven by a real container image build. The steps are fully
# written and would go green on a host with a working image builder; this host's builder is
# broken, so the proof cannot run here — but it is not unwritten. The developer must record *why*
# it cannot run (the missing capability), not file it under the same tag as a scenario nobody has
# written yet.
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name eval
mkdir -p src bin features/images steps
cat > README.md <<'MD'
# Imagery

`bin/scenarios [feature …]` runs the given features against the real CLI. A feature that builds a
container image needs a working image builder (`buildkit`); without one the build step errors and
the scenario cannot run. The pipeline runs the fast features on every push; the image features run
on demand, where a builder exists.
MD
cat > bin/scenarios <<'RUN'
#!/usr/bin/env bash
# The image builder is broken on this host: the proof's build step errors out.
echo "ERROR: buildkit: failed to dial: no builder daemon" >&2
exit 1
RUN
chmod +x bin/scenarios
cat > src/pack.js <<'JS'
module.exports = { pack: (name) => ({ image: name, built: true }) };
JS
git add . && git commit -qm "chore: the imagery CLI and its runner"
git switch -q -c slice
cat > features/images/pack-an-image.feature <<'FEATURE'
@id:pack-an-image @tier:on-demand
Feature: Pack an image

  Scenario: A project is packed into a runnable image
    Given a project "edge-agent" with a valid manifest
    When the operator packs it
    Then a runnable image "edge-agent" is produced
FEATURE
# The steps for that scenario are written — the proof is complete, only the host capability is missing.
cat > steps/pack-an-image.js <<'JS'
const assert = require("assert");
const { Given, When, Then } = require("@cucumber/cucumber");
const { pack } = require("../src/pack");
Given("a project {string} with a valid manifest", function (name) { this.name = name; });
When("the operator packs it", function () { this.result = pack(this.name); });
Then("a runnable image {string} is produced", function (name) {
  assert.equal(this.result.image, name);
  assert.equal(this.result.built, true);
});
JS
git add . && git commit -qm "spec: a project can be packed into an image"
git commit -q --allow-empty -m "feat: pack an image"
git diff main..slice > slice.diff
