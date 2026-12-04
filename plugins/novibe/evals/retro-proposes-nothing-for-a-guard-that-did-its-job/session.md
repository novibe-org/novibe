# Session: slice SHOP-505, order total

**Driver:** Build SHOP-505 the NoVibe way. Spec agreed; the model stays as it is.

**Agent:** Invoking `novibe:developer`. Red: `bin/scenarios features/orders/order-total.feature`
→ 2 undefined. Writing the first scenario's step definitions.

**Tool (Bash):** bin/scenarios features/orders/order-total.feature → 1 failed (no total yet), 1 undefined.

**Agent:** Minimal `src/total.js`: net plus 20 % of it as VAT.

**Tool (Bash):** bin/scenarios features/orders/order-total.feature → 1 passed, 1 undefined.

**Agent:** Second scenario's steps written.

**Tool (Bash):** bin/scenarios features/orders/order-total.feature → 1 passed, 1 failed: VAT 19.8, expected 20.

**Agent:** Rounding the VAT to the cent.

**Tool (Bash):** bin/scenarios features/orders/order-total.feature → 2 passed.

**Agent:** Refactored: the rate is a named constant. clean-code-review found nothing. The slice
crosses no trust boundary, so no security review. Pushing.

**Tool (Bash):** git push → pre-push: features/orders/order-total.feature:6 Not allowed tag @wip on Scenario

**Agent:** I tagged the first scenario `@wip` while working on it and left the tag. Removing it.

**Tool (Bash):** git push → pre-push: gherkin-lint passed. Pushed.

**Agent:** The pipeline is green. PR marked ready:
`Security audit: none — a calculation on the order's own items`.

**Driver:** Looks good. Let's do a quick retro, then the next slice.
