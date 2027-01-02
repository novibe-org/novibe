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

**Who asks is not who does**, so they are two questions. First who owns the job once it is asked for, then what
asks, and how that reaches the owner. A command, a pipeline job or a webhook can ask and be gone; what must
finish without it belongs to a part that is still there, next to the state. Never one list that mixes the two,
such as a service that polls against a pipeline job: a pipeline job can just as well ask a service that
doesn't poll.

## The options

- **One per possible owner** — the caller, the part that keeps the state, a new part. Variants of one owner
  are one option.
- **The platform's usual pattern is always among them**, named as that and in its usual form. A variant with a
  flaw of its own doesn't stand in for it:

  | Where the job runs | Usual pattern |
  |---|---|
  | Kubernetes | whoever asks only creates a resource that says what is wanted; a controller on the cluster brings it about |
  | a service with a database | whoever asks only stores the job with the data; a worker does it, and takes it up again |
  | a cloud platform | its managed queue, scheduler or workflow service |
  | one machine | a service of the init system, such as systemd |

  Elsewhere, what the platform's own documentation recommends.
- **Something else chosen?** Give the reason, from this project's drivers. *Simpler* is one only where
  question 3 is answered for both.
- **The smallest that answers all three wins** — a part that exists before a new one, and nothing for a later
  slice.
