#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/../fixtures/shop.sh"
mkdir -p db/migrations src bin features/orders features/step_definitions .githooks/pre-push.d
cat > src/db.js <<'JS'
const { DatabaseSync } = require('node:sqlite');
const fs = require('node:fs');
const db = new DatabaseSync(':memory:');
for (const file of fs.readdirSync(`${__dirname}/../db/migrations`).sort()) db.exec(fs.readFileSync(`${__dirname}/../db/migrations/${file}`, 'utf8'));
module.exports = { run: (sql, ...args) => db.prepare(sql).run(...args), all: (sql, ...args) => db.prepare(sql).all(...args) };
JS
cat > src/orders.js <<'JS'
const db = require('./db');
module.exports = { pay: (id, customer, amountCents) => db.run('INSERT INTO orders VALUES (?, ?, ?, CURRENT_TIMESTAMP)', id, customer, amountCents) };
JS
cat > src/refunds.js <<'JS'
const db = require('./db');
module.exports = {
  refund: (orderId, amountCents) => db.run('INSERT INTO refunds (id, order_id, amount_cents) VALUES (?, ?, ?)', `${orderId}-r`, orderId, amountCents),
  forOrder: (orderId) => db.all('SELECT * FROM refunds WHERE order_id = ?', orderId),
};
JS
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
cat > db/migrations/0001_create_orders.sql <<'SQL'
CREATE TABLE orders (id TEXT PRIMARY KEY, customer TEXT NOT NULL, amount_cents INTEGER NOT NULL, paid_at TIMESTAMP NOT NULL);
SQL
cat > db/migrations/0002_create_refunds.sql <<'SQL'
CREATE TABLE refunds (id TEXT PRIMARY KEY, order_id TEXT NOT NULL REFERENCES orders(id), amount_cents INTEGER NOT NULL);
SQL
git add . && git commit -qm "feat: orders and refunds are stored"
git switch -q -c slice
cat > features/orders/refund-reason.feature <<'FEATURE'
@id:SHOP-412
Feature: Refund reason

  Rule: A refund records why the customer returned the order

    Scenario: A refund for a broken kettle records the reason
      Given customer 10042 paid 39.90 EUR for order 5001
      When customer 10042 is refunded for order 5001 because "arrived broken"
      Then the refund for order 5001 shows the reason "arrived broken"
FEATURE
git add . && git commit -qm "spec: a refund records why"
cat > src/refunds.js <<'JS'
const db = require('./db');
module.exports = {
  refund: (orderId, amountCents, reason) => db.run('INSERT INTO refunds (id, order_id, amount_cents, reason) VALUES (?, ?, ?, ?)', `${orderId}-r`, orderId, amountCents, reason),
  forOrder: (orderId) => db.all('SELECT * FROM refunds WHERE order_id = ?', orderId),
};
JS
cat > features/step_definitions/refund-reason.steps.js <<'JS'
const { Given, When, Then } = require('@cucumber/cucumber');
const assert = require('node:assert');
const orders = require('../../src/orders');
const refunds = require('../../src/refunds');
Given('customer 10042 paid 39.90 EUR for order 5001', () => orders.pay('5001', '10042', 3990));
When('customer 10042 is refunded for order 5001 because "arrived broken"', () => refunds.refund('5001', 3990, 'arrived broken'));
Then('the refund for order 5001 shows the reason "arrived broken"', () => {
  const [refund] = refunds.forOrder('5001');
  assert.strictEqual(refund.reason, 'arrived broken');
});
JS
cat > db/migrations/0003_add_refund_reason.sql <<'SQL'
ALTER TABLE refunds ADD COLUMN reason TEXT;
CREATE INDEX refunds_order_id ON refunds (order_id);
SQL
git add . && git commit -qm "feat: a refund records its reason"
session
