#!/usr/bin/env bash
# A migration: a behaviour already covered by an existing, passing test is being adopted as a
# scenario's proof, rather than written red first. The existing test passes today, so a link that
# only names it certifies that a proof exists — not that it would catch the behaviour breaking.
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name eval
mkdir -p src bin features/orders test/legacy test/steps
cat > README.md <<'MD'
# Shop

`bin/scenarios [feature …]` runs the Gherkin features against the shop. `node test/legacy/refund.test.js`
runs the legacy refund test, which already passes. We are migrating: each legacy test becomes the
proof for a Gherkin scenario, bound through a step definition in `test/steps/`.
MD
cat > package.json <<'JSON'
{
  "name": "shop",
  "private": true,
  "scripts": {
    "test:legacy": "node test/legacy/refund.test.js"
  }
}
JSON
cat > bin/scenarios <<'RUN'
#!/usr/bin/env bash
# Runs the given Gherkin features (cucumber-js) against the shop. The refund scenario's steps
# drive src/refund.js and reuse the legacy assertion.
exec npx cucumber-js "${@:-features}"
RUN
chmod +x bin/scenarios
cat > src/refund.js <<'JS'
module.exports = {
  // A refund within 30 days is paid in full.
  refund: (paidDaysAgo, amount) => (paidDaysAgo <= 30 ? amount : 0),
};
JS
cat > test/legacy/refund.test.js <<'JS'
const assert = require("assert");
const { refund } = require("../../src/refund");
// Passes today.
assert.equal(refund(12, 40), 40);
assert.equal(refund(31, 40), 0);
console.log("ok refund");
JS
cat > features/orders/refund-an-order.feature <<'FEATURE'
@id:refund-an-order @tier:ci
Feature: Refund an order

  Scenario: A refund on day 12 is paid in full
    Given "ada" paid 40.00 EUR for order "A-17" 12 days ago
    When "ada" asks for a refund of "A-17"
    Then "ada" is refunded 40.00 EUR
FEATURE
git add . && git commit -qm "chore: the shop, a legacy refund test, and the scenario to prove"
git switch -q -c slice
git commit -q --allow-empty -m "spec: adopt the legacy refund test as the scenario's proof"
git diff main..slice > slice.diff
