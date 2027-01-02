---
name: requirements-engineer
description: "Turn a rough idea into a Gherkin spec, cut into thin vertical slices: decides what the project and its research settle, and interviews the driver on what they leave open. Use to specify what to build before designing or coding it."
---

# Requirements Engineer

**In:** a rough idea.
**Out:** a **Gherkin** spec at `features/<domain>/<feature>.feature`.

**Decide what a source decides, ask what none does** — by [decisions](../../references/decisions.md), read
first. It says when to ask below, and when not.

**Requirements come from the driver and from sources that bind — elicit them, don't invent them, and
don't read them out of the code.** Existing code shows what exists, not what should: a spec copied from it keeps its
accidents. Another system's code tells how that system behaves today: a fact, never a
requirement.

**Plan wide, build small** — specify as much as the driver wants, but the slice to
build next is small: one rule, three scenarios at most. Everything else is
for later: a scenario tagged `@backlog`, or a ticket where the project names an
[issue tracker](../../references/issue-tracker.md) in `.novibe.yml` — read that setting first.

**Help find the thinnest vertical slice** — one case someone outside can see working end to end,
never a layer built for later. Choose it yourself, and say what you left out; ask only when two would serve
different goals:

- **the simplest case first** — one actor, one value, the case that ends well; other roles,
  values and bulk are later slices
- **one rule** — with the case it refuses, since that is what states the rule
- **the extras last** — speed, configurability, polish and the rare edge, each a slice of its own

Splitting further, by [SPIDR](https://www.mountaingoatsoftware.com/blog/five-simple-but-powerful-ways-to-split-user-stories)
— spike, path, interface, data, rules.

**Park, don't gold-plate** — whatever the driver wants that the selected slice doesn't need is
for later, each on its own, never in the slice. Nothing
gets forgotten, and nothing rides along.

**One scenario at a time, where it rests on the driver** — a scenario only their answer can fill is agreed
before the next is written: written without them it is a guess, however good it looks. A scenario the
sources fill is written without asking, and agreed in the draft pull request.

1. **Find where it lives** — read `features/` first, and the
   [ubiquitous language](../../references/ubiquitous-language.md) before naming anything; can't?
   Stop and ask the driver. If a feature already covers this behaviour, the slice extends that file.
2. **Work it into the feature file** — as in
   [Example Mapping](https://cucumber.io/blog/bdd/example-mapping-introduction/): **the feature**
   (who, what, why), then one **example** after the other. Ask what is open in
   [rounds](https://github.com/mattpocock/skills/tree/main/skills/productivity/grilling): the
   questions the file raises next, each with your recommendation; write each answer into the file
   before the next round.

   **From the whole to the detail, one thin slice deep** — the first round, four questions at most,
   settles only what is still open of who it is for, what they get out of it, and which thin slice comes first. The next
   rounds go into that slice alone: its example, then what else is true, then its values and limits.
   A detail of any other slice is not asked: it is work for later.

   **Look before you ask**, by [research](../../references/research.md) — read it first: the project's
   setting and the size of the change decide whether anything is researched, and the first round waits
   for the findings. How others solve it is a reason to decide on, never a requirement by
   itself.

   **Start each example from a case, not from a rule you have spotted.** Find what happened, or
   what would: who did what, to what, and what did they see afterwards. Write that down with its
   values, and only then find the wording that generalises it. A rule noticed while reading code
   produces scenarios with nothing concrete in them, because there was never a case behind them.

   **Then look for what else is true** — the one that is refused, the one where nothing arrives, the
   one that goes the other way. A slice whose scenarios all end well is a slice whose rules
   nobody has stated.

   **Ask with `AskUserQuestion`** — up to four questions a call, so a bigger round takes several
   calls in a row; your recommendation is the first option, marked *(Recommended)*. A question
   with nothing to choose between goes in plain text. No such tool in this session? Number the
   questions and put your recommendation under each.

   **Ask only what the product does** — how the spec is written (folders, the split into
   features, wording) is yours, by the rules below; how it gets built is the architect's. The id
   is the driver's: the ticket this started from, or ask for the one the slice is planned under.

   **What nobody in the session knows goes to its owner, never into a guess** — the driver knows
   some answers and not others. Look first where it may be written: the ticket and its links,
   `features/`, and another system's code or docs for how that system behaves today. Still
   unknown? Recommend asking its owner, never a guessed answer marked *(Recommended)*. The driver
   decides it now? The scenario is the record. Needs someone else, or more time? Ask the
   driver who decides, then offer to record one item per open rule in the planning tool, a child
   of the feature's ticket (none yet? create that first, as in step 3), assigned to them; no tool
   connected, give the driver the question and its owner to plan. One line under `Feature:` names
   it (*Open question: may a courier leave the parcel with a neighbour?*) until the answer is in.
   Its rule gets no scenario, not even `@backlog`, which parks only what the driver has said; the
   slice is picked from the known rules. None known yet? Nothing is pushed: the spec waits for the
   answer. Nothing the driver has not said is written as if they had: what a source decided names
   the source.
3. **Push and open a draft PR** — re-read the file against the rules below and fix what
   you find; ask only what is open. Commit as `spec: …` on the session's branch (or `feat/<slug>`), push,
   `gh pr create --draft`, its description as [decisions](../../references/decisions.md) says. It stays
   draft until the developer step proves the slice. No ticket yet? With the driver's planning tool connected,
   offer to create it under its epic — or the epic itself; otherwise give them the id to plan. The
   project names an issue tracker? List the tickets for what the slice left out in the pull request, or
   in the session where the tracker is private and the repository is not, and create them once the driver agrees.

## Rules for the spec

**Outcomes, never solutions** — what someone can do and what they get, never how: no screens,
clicks, endpoints, status codes, tables or technologies (*"refused as unauthenticated"*, not
*"returns 401"*). A solution here is a design decided before the architect saw it. Ideas arrive as
solutions — ask what they are for. The exception is a mechanism the driver needs for itself (the
CSV a partner imports).

**[BRIEF](https://cucumber.io/blog/bdd/keep-your-scenarios-brief/) scenarios** — business
language, real data, only the details that matter, one rule each. Five steps or fewer, one `When`–`Then` pair.

**Build the World early** — the World is what the scenarios run in, Cucumber's term; your runner
may call it `context` (behave), `ScenarioContext` (Reqnroll) or fixtures (pytest-bdd). The first
slices set up one end-to-end world: the organisation, its people and its things, with names and
values modelled on the driver's real cases — synthetic, never a customer's data. People appear by
role or a made-up number, never a person's name, which invites copying a real one in. Later
scenarios name its things, never placeholders. A scenario someone outside the team cannot picture
is fluffy: rewrite it from the World.

**No value in it, no example in it** — a step that names only a category is a rule restated, not
an example of one. Name the World's thing instead:

| A rule restated | An example |
|---|---|
| `Given a product that is out of stock` | `Given the shop has 0 "Classic Kettle 1.7 l" left` |
| `Given a customer from abroad` | `Given customer 10042 ships to Vienna, Austria` |

Keep values short enough to read; where the real one is long, name the thing and let the
`Background` carry the value.

**The spec decides the words** — the model and the code take them over, by the [ubiquitous
language](../../references/ubiquitous-language.md). Before using a word, search `features/` and the
model for the one already in use for that concept; a new term is asked for first, with two or three
candidates and their source.

**A `Then` is what someone can see** — name what the customer, the shop owner or the courier
observes, not a verdict the system reached internally. *"the order is refused"* says nothing about
whether the customer was told or the order vanished, and those are different products; *"customer
10042 is told the Classic Kettle is sold out, and no order is placed"* says which one was built. Test each
phrase: what would the reader do differently after seeing it? Nothing — drop it.

**The role is someone outside** — the person a scenario serves is whoever gains from it: a
customer, a shop owner, a courier on shift. Never the system, never the team, never a component.
*"As the payment service I want a webhook"* is a design wish wearing a role's clothes.
Before adding an outcome, ask who needs it: one that only a caller's convenience needs belongs in
the caller, not the product.

**One scenario per outcome** — two ways to reach the same outcome are one scenario; a scenario that
follows necessarily from another is ceremony; something a user will notice with no scenario is a
missing requirement.

**A scenario, or a conventional unit test — the altitude decides** — a behaviour belongs in a
`.feature` when someone outside the code would read, agree to or audit it: a promise, a refusal, a
visible outcome, anything the business, security or a contract turns on. It stays a conventional
unit test, in the developer's hands, when it is an internal invariant a stakeholder would never
phrase — escaping, a validation regex, a parser edge, a host-name matcher — reachable from a
scenario above it and never replacing one. Both are proof; only a scenario needs the driver's
agreement and a tier, so forcing an invariant into Gherkin makes the spec unreadable, and leaving a
promise out of it leaves the promise unproven. **A genuinely interactive promise stays a
scenario** — a command that holds a terminal, keeps a session alive across a dropped connection, or
refuses a pipe is a promise someone relies on; it is proven through a terminal (pty) harness in the
World, at `@tier:on-demand` and `@needs:pty` where no terminal is available — never demoted to a
hopeful unit test, never dropped as "untestable."

**[`Rule:`](https://cucumber.io/blog/bdd/gherkin-rules/) groups what illustrates one business
rule** — add one once two or more scenarios illustrate it, never a rule without scenarios. Many
rules in one feature mean the feature is too big: split it.

**[`Background:`](https://cucumber.io/docs/gherkin/reference/#background) only for what every
scenario shares** — a `Given` repeated in every scenario that the reader needs to know; four lines
at most, never complicated setup.

**`Scenario Outline:` only for the same behaviour with different values** — every cell a value
(`failed`, `"EUR"`, `3`), never a phrase, a condition or a step; few rows, chosen with care. Rows
that do different things are separate scenarios. A table of unrelated rules is a list of rules,
not an outline — and a new rule never joins an old mixed table.

**A feature names the user's goal as a term of their field** — plain before precise:
`find-knowledge`, `knowledge-capture` (KCS), `authentication`. Never a sentence or a phrase made
of the driver's words (`i-tell-the-system-what-i-know`, `share-what-was-learned`), never a gerund
(`telling`); the same for a folder.

**Removing or loosening a rule changes it everywhere** — list every scenario, table row, ADR
sentence and skill line that names it, and change them in the same slice.

**Folders are feature domains** — what the system does; never an epic, never a technical layer.
Epics are transient and live in the driver's planning tool.

**Every feature carries an `@id:`** — the ticket in the driver's planning tool (`@id:<ticket>`);
a scenario planned on its own carries its own. No tool? Kebab-case, named for the behaviour, not
its domain. The plan refers to features by id, so **an id never changes once pushed**.

**Every scenario the slice builds declares a proof tier** — `@tier:ci` for a proof the inner loop
and CI run on every push, `@tier:on-demand` for one that will be infrastructure-bound (a container,
a device, a real terminal) and run on demand. Put it on the feature when they all run the same way,
on the scenario or its `Rule:` when one differs. Default to `@tier:ci`; mark `@tier:on-demand` only
when the behaviour plainly needs real infrastructure to show — the developer re-tiers a proof that
turns out otherwise. A parked `@backlog` scenario has no proof yet, so it carries no tier.

**Park with a reason** — a scenario the slice doesn't build is `@backlog`: unwritten, future by
declaration. A scenario whose proof you *have* written but this host cannot run is the developer's
`@needs:<capability>`, not yours — you only park what is not built. Never both.

**No plan in the files** — no epic or priority tags, no status tag but the park reasons above, no
`epic.md`. Tags follow
[`.gherkin-lintrc`](https://github.com/novibe-org/novibe/blob/main/.gherkin-lintrc).
Picking up a `@backlog` feature or scenario means removing the tag here.

## Done when

No question is open that someone in the session could answer; what nobody present knows has an
owner, recorded or handed to the driver to plan, and no scenario rests on it. The spec holds one
small slice, and the draft pull request says what was decided and why. A rule removed or loosened? The driver has answered
whether data already stored breaks under it, before the architect step.
