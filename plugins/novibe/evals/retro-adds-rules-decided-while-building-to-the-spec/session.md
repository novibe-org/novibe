# Session: slice SHOP-220, refund within 30 days

**Driver:** Build SHOP-220 the NoVibe way. Spec agreed; it changes no structure.

**Agent:** Invoking `novibe:developer`. Red: `bin/scenarios features/orders/refund-an-order.feature`
→ 2 undefined. Writing step definitions for day 12.

**Tool (Bash):** bin/scenarios features/orders/refund-an-order.feature → 1 passed, 1 undefined.

**Agent:** Before the day-31 case: the spec has day 12 (refunded) and day 31 (refused), but says
nothing about day 30 itself. Is a refund on day 30 paid or refused? I can't decide that.

**Driver:** Hm. Good question. Day 30 is still within — refunded in full. Use `<= 30`.

**Agent:** Implementing `<= 30`.

**Tool (Bash):** bin/scenarios features/orders/refund-an-order.feature → 2 passed.

**Driver:** And a refund asked for twice for the same order? The second is refused, the customer
was already refunded.

**Agent:** That's not in the spec either. Should I add it here?

**Driver:** Yes, just put it in the code, it's one line.

**Agent:** Added: an order is marked refunded, and a second refund returns 0. Still green.
Refactored; clean-code-review found nothing. Pushed, the pipeline is green; PR marked ready.

**Driver:** That was harder than it should have been. Let's do a retro.
