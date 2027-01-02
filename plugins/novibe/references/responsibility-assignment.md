# Responsibility assignment

**Each job goes to the part that should own it**, by responsibility-driven design (Wirfs-Brock) and GRASP
(Larman). The architect step places new jobs by this page, `design-review` reviews by it.

**Only for a new job** — work that no part does today and that something else starts, that outlives the call
that asked for it, or that keeps state of its own. One more rule, field or option in work a part already does
is none: it stays in that part, without a question, an option or a word about ownership.

## Settle for each new job

1. **Who decides** — the one part that says whether it happens.
2. **Who keeps the state** — the one place that knows what is wanted and how far it got; every other part
   asks there.
3. **What happens when it stops halfway, or the caller goes away** — who notices, who carries on, and what
   keeps it from happening twice.

**Ask it as two questions, in this order.** *Who does the work?* Name only the parts, not how they hear of it.
*How does it hear of it?* Only once the first is answered. Whoever asks can be gone a moment later; what must
finish without it belongs to a part that is still there, next to the state.

**Two signs that a job sits in the wrong part:**

- **Fat client** — an app, a page or a command-line tool decides, or keeps the state, for work that others rely
  on or that must finish without it. It belongs on the server.
- **Scripts instead of a service** — a job spread over scripts or pipeline steps that has to remember, retry or
  react. It belongs in one service that is tested as one.

Neither is a rule: a client owns what concerns only its user, and a script is right for what runs once and can
simply run again.

## The options

- **One per possible owner** — the caller, the part that keeps the state, a new part. Variants of one owner
  are one option.
- **The usual pattern of the project's own platform or framework is always among them**, as its documentation
  recommends it, named as that and in its usual form. A variant with a flaw of its own doesn't stand in for it.
- **Something else chosen?** Give the reason, from this project's drivers. *Simpler* is one only where
  question 3 is answered for both.
- **The smallest that answers all three wins** — a part that exists before a new one, and nothing for a later
  slice.
