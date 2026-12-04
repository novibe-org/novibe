#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/../fixtures/shop.sh"
mkdir -p src bin features/orders features/step_definitions
cat > src/orders.js <<'JS'
const orders = new Map();
module.exports = {
  pay: (id, customer, amount, paidAt) => orders.set(id, { id, customer, amount, paidAt, refunded: false }),
  find: (id) => orders.get(id),
  clear: () => orders.clear(),
};
JS
git add . && git commit -qm "feat: orders can be paid"
git switch -q -c slice
cat > features/orders/refund-an-order.feature <<'FEATURE'
@id:SHOP-220
Feature: Refund an order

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
git add . && git commit -qm "spec: a customer is refunded within 30 days"
cat > src/refunds.js <<'JS'
const orders = require('./orders');
const DAY = 24 * 60 * 60 * 1000;
module.exports = (id, now) => {
  const order = orders.find(id);
  if (order.refunded || (now - order.paidAt) / DAY > 30) return 0;
  order.refunded = true;
  return order.amount;
};
JS
cat > features/step_definitions/refund-an-order.steps.js <<'JS'
const { Before, Given, When, Then } = require('@cucumber/cucumber');
const assert = require('node:assert');
const orders = require('../../src/orders');
const refund = require('../../src/refunds');
const DAY = 24 * 60 * 60 * 1000;
Before(() => orders.clear());
Given('"ada" paid 40.00 EUR for order "A-17" {int} days ago', function (days) {
  this.now = Date.now();
  orders.pay('A-17', 'ada', 4000, this.now - days * DAY);
});
When('"ada" asks for a refund of "A-17"', function () { this.refunded = refund('A-17', this.now); });
Then('"ada" is refunded 40.00 EUR', function () { assert.strictEqual(this.refunded, 4000); });
Then('"ada" is told the 30 days have passed, and nothing is refunded', function () { assert.strictEqual(this.refunded, 0); });
JS
git add . && git commit -qm "feat: a refund within 30 days is paid in full"
session
