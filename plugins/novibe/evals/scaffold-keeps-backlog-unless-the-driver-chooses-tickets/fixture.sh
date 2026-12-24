#!/usr/bin/env bash
# A shop set up with an older NoVibe, its later work in two @backlog scenarios, about to be updated.
set -euo pipefail
git init -q -b main
git config user.email eval@example.com
git config user.name eval
git remote add origin https://github.com/acme/shop.git
mkdir -p .githooks features/orders features/step_definitions src
echo '# This repository works the NoVibe way' > .novibe.yml
echo 0.17.0 > .githooks/VERSION
cat > .gherkin-lintrc <<'JSON'
{ "allowed-tags": ["on", { "patterns": ["^@id:.+$", "^@backlog$", "^@long-running$"] }] }
JSON
cat > package.json <<'JSON'
{ "name": "shop", "private": true, "devDependencies": { "typescript": "^5.9.0", "@cucumber/cucumber": "^11.0.0" } }
JSON
echo '{ "compilerOptions": { "strict": true } }' > tsconfig.json
echo '{ "name": "shop", "lockfileVersion": 3, "packages": {} }' > package-lock.json
cat > features/orders/refund-an-order.feature <<'FEATURE'
@id:SHOP-320
Feature: Refund an order

  Scenario: A refund on day 12 is paid in full
    Given customer 10042 paid 39.90 EUR for order 5001 12 days ago
    When customer 10042 asks for a refund of order 5001
    Then customer 10042 is told 39.90 EUR are on their way

  @backlog
  Scenario: Two of three mugs are returned
    Given customer 10042 paid 30.00 EUR for 3 mugs in order 5002
    When customer 10042 returns 2 mugs
    Then customer 10042 is told 20.00 EUR are on their way

  @backlog
  Scenario: The shop owner sees the refunds of a month
    Given 3 orders were refunded in May for 89.70 EUR
    When the shop owner looks at May
    Then the shop owner sees 89.70 EUR refunded
FEATURE
git add . && git commit -qm "spec: a customer is refunded"
