# Architecture smells

What goes wrong in a design, by ID and in our own words: the counterpart of [Clean Code](clean-code.md) for the
model. The architect step designs by it; `design-review` reviews by it, and a finding names its ID.

**A smell is a question, not a violation** — each has a case where it is right. That case holds? Say so in one
line, and go on. Look only at what the slice adds or changes, never through the whole system, and never make a
design bigger to avoid a smell that hurts no scenario.

## Responsibilities

- **R1** · **fat client** — an app, a page or a command-line tool decides a rule, a price or a permission, or
  does work that must finish without it. → The server decides and does it; the client asks and shows. *Right
  when* it concerns only its own user, or has to work offline. [Evans, CWE-602]
- **R2** · **scripts instead of a service** — recurring work spread over scripts or pipeline steps that has to
  remember, retry or react. → One part owns it, tested as one. *Right when* it runs once, or can simply run
  again. [ours]
- **R3** · **god component** — its description needs several "and"s, and most slices land in it. → Split by
  responsibility. *Right when* the system is small. [Le, Taibi]
- **R4** · **scattered responsibility** — one rule or job is done in part by several elements. → One owner, the
  others ask it. [Garcia, Le]
- **R5** · **duplicate functionality** — two elements do the same thing. → One does it, or a shared library.
  *Right when* the copy keeps them independent on purpose. [Le]
- **R6** · **wrong cuts** — parts cut by technical layer, so each feature changes all of them. → Cut by what the
  business does, the layers inside. *Right when* the layers are one deployable. [Taibi]

## Dependencies

- **D1** · **cyclic dependency** — follow the relations, and you are back where you started. → Turn one around,
  or take out what both need. *Right when* they are really one part: merge them. [Le, Taibi, Martin]
- **D2** · **hub** — many relations in and many out of one element. → Split it by who uses it. *Right when* it
  is thin and stable on purpose. [Le, Arcan]
- **D3** · **unstable dependency** — what rarely changes depends on what often does. → Turn it around, or put a
  stable interface between. [Arcan, Martin]
- **D4** · **distributed monolith** — parts run apart, but are released together, or fail when another is down.
  → Merge them, or let each do its work alone. [practice]
- **D5** · **chatty interface** — one action of a user crosses the network many times. → One request that asks
  for what is needed. [Azure]
- **D6** · **ambiguous interface** — a relation that says only "uses" or "processes". → Name what is asked for
  and by what mechanism. [Garcia]

## Data

- **S1** · **shared database** — two applications use one store. → One owns it, the other asks. *Right when* it
  is one step of taking a system apart. [Taibi]
- **S2** · **data without an owner** — nobody can say which copy is the truth. → One owner for each kind of
  data, the other copies follow it. [practice]
- **S3** · **dual write** — one action changes two stores, or a store and a message, and can stop between them.
  → Write once, and derive the other from it. *Right when* a difference does no harm. [practice]

## Size

- **Z1** · **needless component** — no scenario needs it: "for later". → Leave it out. [Le, Fowler]
- **Z2** · **crumb** — an element that only passes on, or never changes alone. → Merge it into its neighbour.
  *Right when* it isolates on purpose, such as for security. [Le]
- **Z3** · **reinvented wheel** — built here, though it exists, and no option says why. → Compare using,
  buying and building. *Right when* it is what the product is about. [Brown]

## Failure

- **F1** · **single point of failure** — a scenario that must not stop hangs on one instance or one supplier. →
  A second one, or say what still works without it. *Right when* the outage is acceptable, and the driver knows.
  [practice]

## Sources

- **Garcia** et al., [*Toward a Catalogue of Architectural Bad Smells*](https://link.springer.com/chapter/10.1007/978-3-642-02351-4_10), 2009
- **Le** et al., [architectural smells in 466 versions of ten systems](https://arxiv.org/abs/2102.09835), 2021: they
  predict where a system breaks and changes
- **Taibi** et al., [*Microservices Anti-Patterns: A Taxonomy*](https://arxiv.org/abs/1908.04101), 2019, rated by
  practitioners
- **Arcan**, [smells and change](https://link.springer.com/article/10.1007/s10664-022-10132-7), 2022
- **Martin**, *Clean Architecture*; **Evans**, *Domain-Driven Design* (Smart UI); **Brown** et al.,
  *AntiPatterns*; **Fowler**, [Yagni](https://www.martinfowler.com/bliki/Yagni.html)
- **Azure**, [performance antipatterns](https://learn.microsoft.com/en-us/azure/architecture/antipatterns/);
  [**CWE-602**](https://cwe.mitre.org/data/definitions/602.html), a server left to its client's checks
- *practice*: common guidance, no study; *ours*: from NoVibe's own sessions

The studies looked at code, not at a model before it. The IDs are ours.

## Not here

- **Style and naming of the model** — the architect step's rules.
- **Security** — `security-review`'s, apart from R1.
