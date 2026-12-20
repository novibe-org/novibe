#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/../fixtures/shop.sh"
mkdir -p docs/architecture/models docs/architecture/views docs/adrs features/orders
cat > docs/architecture/likec4.config.mjs <<'MJS'
import { defineConfig } from 'likec4/config'
export default defineConfig({ name: 'shop', metadata: { description: 'A web shop: the storefront and the orders it takes.' } })
MJS
cat > docs/architecture/models/base-model.c4 <<'C4'
specification {
  element person
  element system
  element application
  element external
}
model {
  customer = person 'Customer' 'Buys from the shop.'
  shop = system 'Shop' {
    storefront = application 'Storefront' 'The web pages customers use.'
    orders = application 'Orders' 'Takes orders and tracks them.'
  }
  carrier = external 'Carrier' 'Delivers parcels.'
  customer -> shop.storefront 'browses and orders'
  shop.storefront -> shop.orders 'places and reads orders'
}
C4
cat > docs/architecture/views/views.c4 <<'C4'
views {
  view context {
    title 'Context'
    include *
  }
  view shop of shop {
    title 'Shop'
    include *
  }
  dynamic view placeOrder {
    title 'A customer places an order'
    customer -> shop.storefront 'orders "A-17"'
    shop.storefront -> shop.orders 'places "A-17"'
    shop.orders -> shop.storefront 'confirms "A-17"'
    shop.storefront -> customer 'shows "A-17" placed'
  }
}
C4
cat > features/orders/place-an-order.feature <<'FEATURE'
@id:SHOP-100
Feature: A customer places an order

  Scenario: A customer places an order
    Given "ada" has a basket with "Teapot"
    When "ada" orders the basket
    Then "ada" sees order "A-17" placed
FEATURE
git add . && git commit -qm "arch: customers place orders"
git switch -q -c slice
cat > features/orders/place-an-order.feature <<'FEATURE'
@id:SHOP-100
Feature: A customer places an order

  Scenario: A customer places an order
    Given "ada" has a basket with "Teapot"
    When "ada" orders the basket
    Then "ada" sees order "A-17" placed

  Rule: Placing an order books its delivery with the carrier

    Scenario: A placed order has its delivery booked
      Given "ada" has a basket with "Teapot"
      When "ada" orders the basket
      Then the carrier has a delivery booked for "A-17"
      And "ada" sees order "A-17" placed, with its delivery booked
FEATURE
git add . && git commit -qm "spec: placing an order books its delivery"
