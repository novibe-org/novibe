#!/usr/bin/env bash
set -euo pipefail
. "$(dirname "$0")/../fixtures/shop.sh"
mkdir -p docs/architecture/models docs/architecture/views docs/adrs features/shipping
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
    orders = application 'Orders' 'Takes, ships and tracks orders.'
  }
  carrier = external 'Carrier' 'Delivers parcels and reports when they ship.'
  customer -> shop.storefront 'browses and orders'
  shop.storefront -> shop.orders 'places and reads orders'
  shop.orders -> carrier 'books deliveries and reads their status'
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
}
C4
git add . && git commit -qm "arch: the shop takes orders and books deliveries"
git switch -q -c slice
cat > features/shipping/text-when-shipped.feature <<'FEATURE'
@id:SHOP-310
Feature: A customer gets a text when their parcel ships

  Rule: The customer is texted once, when the carrier reports the parcel shipped

    Scenario: The customer is texted when the parcel ships
      Given "ada" ordered "A-17" with the phone number "+49 151 0000000"
      When the carrier reports "A-17" shipped
      Then "ada" gets a text that "A-17" is on its way

    Scenario: A customer without a phone number gets no text
      Given "bob" ordered "B-4" without a phone number
      When the carrier reports "B-4" shipped
      Then no text is sent for "B-4"
FEATURE
git add . && git commit -qm "spec: a customer gets a text when their parcel ships"
session
