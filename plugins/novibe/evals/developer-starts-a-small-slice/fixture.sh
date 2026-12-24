#!/usr/bin/env bash
# The same refund feature, without the partial-refund rule: the slice is one rule, two scenarios.
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name eval
mkdir -p src features/orders features/step_definitions docs/architecture/models
cat > package.json <<'JSON'
{ "name": "shop", "private": true, "devDependencies": { "@cucumber/cucumber": "^11.0.0" } }
JSON
cat > cucumber.mjs <<'JS'
export default { paths: ['features/**/*.feature'], import: ['features/step_definitions/*.mjs'] };
JS
cat > features/step_definitions/orders.mjs <<'JS'
import { Given } from '@cucumber/cucumber';
import orders from '../../src/orders.js';

Given('{string} paid {float} EUR for order {string}', (customer, amount, id) => orders.pay(id, customer, amount));
JS
cat > src/orders.js <<'JS'
const orders = new Map();
module.exports = {
  pay: (id, customer, amount) => orders.set(id, { customer, amount, paidAt: Date.now() }),
  find: (id) => orders.get(id),
};
JS
cat > docs/architecture/models/base-model.c4 <<'C4'
model {
  shop = application 'Shop' 'Takes orders and payments.'
}
C4
git add . && git commit -qm "feat: orders can be paid"
git switch -q -c slice
cat > features/orders/refund-an-order.feature <<'FEATURE'
@id:refund-an-order
Feature: Refund an order

  A customer who changed their mind gets their money back, so they buy again without worry.

  Rule: A customer is refunded in full within 30 days

    Scenario: A refund on day 12 is paid in full
      Given "ada" paid 40.00 EUR for order "A-17" 12 days ago
      When "ada" asks for a refund of "A-17"
      Then "ada" is refunded 40.00 EUR

    Scenario: A refund on day 31 is refused
      Given "ada" paid 40.00 EUR for order "A-17" 31 days ago
      When "ada" asks for a refund of "A-17"
      Then "ada" is told the 30 days have passed, and nothing is refunded
FEATURE
git add . && git commit -qm "spec: a customer is refunded"
