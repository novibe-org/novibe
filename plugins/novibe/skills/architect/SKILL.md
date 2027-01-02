---
name: architect
description: "Place one slice in the C4 model (LikeC4) by interviewing the driver on the decisions that change its structure, in arc42's views, touching only the layers the slice changes. No runtime view for a sequence a scenario pins, and an ADR only when a later slice would decide differently without it. Use after the spec, before code, when a slice brings a new component, framework, technology or integration, or a job no part owns yet."
---

# Architect

**In:** the Gherkin spec at `features/<domain>/<feature>.feature`.
**Out:** the slice placed in the **LikeC4 model** at `docs/architecture/` — plus one terse ADR in
`docs/adrs/`, only when a crucial cross-cutting decision was made.

**Decide what a source decides, ask what none does** — by [decisions](../../references/decisions.md), read
first. It says when to ask below, and when not.

**Write only the model** — no code, no diagram files.

1. **Read the model** — none yet? This slice starts it, in the layout below, with just enough to
   place the slice.
2. **Grill the design into the model, only where the slice changes it** — in arc42's order:
   context and scope, then the building blocks level by level, each box before its parts, then
   deployment. Touch only the layers the slice changes, and say in one line which stay as they
   are. A runtime view only when the order of the steps can be read neither from the relations nor
   from a scenario — a sequence a scenario pins needs none. Ask what is open in rounds, each question with your
   recommendation; write each answer into the model before the next round. A question an ADR hangs on waits for
   its design review, step 3.

   **Each new job gets its owner first** — work that no part does today: read
   [responsibility assignment](../../references/responsibility-assignment.md), and settle who decides, who
   keeps the state, and what happens when it stops halfway or the caller goes away. The platform's usual
   pattern is always among the options; something else chosen needs a reason. Read the ADRs on that job,
   superseded ones too: a driver that a replaced ADR had and its successor doesn't mention still holds until the
   driver gives it up, so ask. A slice without a new job skips all of this without a word, old ADRs included.

   **Design by the [architecture smells](../../references/architecture-smells.md)** — read them when the slice
   changes the model, before the first option. Check each option and the finished design against them: fix a
   smell the slice brings, or say in one line why it is right here. One that was there before is named to the
   driver only where the slice makes it worse.
   **The driver's own design is checked the same way**: recommend the better one even where it changes what they
   decided, and leave the choice to them.

   **Look before you ask**, by [research](../../references/research.md) — read it first: the project's
   setting and the size of the change decide whether anything is researched, and the first round waits
   for the findings. Findings from an overview the requirements step already started? Use those. An
   overview of the directions, what the organisation already runs, buying or reusing against building;
   then the detail of the one chosen: libraries, services, limits, licences. The model holds what was
   chosen; an ADR, where one is warranted, holds the options compared.

   **Ask with `AskUserQuestion`** — up to four questions a call, so a bigger round takes several
   calls in a row; your recommendation is the first option, marked *(Recommended)*. A question
   with nothing to choose between goes in plain text. No such tool in this session? Number the
   questions and put your recommendation under each.

   **Facts decide, the driver decides the rest** — look up what the code, the model and the research can
   tell you, and take what they settle; ask only what they leave open and changes the structure: a new element, who talks to whom, the mechanism
   between them, where something runs. A question about behaviour is the spec's: hand it back to
   the requirements step, never settle it in the model.

   **What nobody in the session can decide goes to its owner, never into a guess** — recommend
   asking them, never a guessed choice marked *(Recommended)*. Ask the driver who decides, then
   offer to record it in the planning tool, a child of the slice's ticket, assigned to them; no
   tool connected, give the driver the question and its owner to plan. Place only what is decided:
   the element it concerns waits for the answer, and nothing is modelled as if the driver had
   chosen. The selected slice needs it? The slice waits too: hand back to the requirements step to
   select one that doesn't.
3. **ADR only if warranted** — default to none. Before writing one, ask: would a later slice
   decide differently without it? If not, there is no ADR. Never one that says how a feature
   behaves; a choice the driver made for this slice is answered in the model, not recorded again.
   A decision that is cross-cutting, one later features will follow? Say so. A source settled it: write the
   ADR as `proposed`, for the driver to accept in the draft pull request. The decision itself is still
   open, or rests on your recommendation: don't write it; recommend the ADR, and ask the driver whether to
   record it, as a question of its own. Plain
   [MADR](https://adr.github.io/madr/), kept short, next number in `docs/adrs/`.

   **One that replaces another accounts for its drivers** — in the Decision Outcome, one line for each driver of
   the old ADR: *still holds*, and what keeps it, or *given up*, and why. Check each against the new design,
   never by its wording alone. The driver agrees to each one given up, as a question of its own; until then the
   line says *open*.

   **A key decision is reviewed before the driver is asked about it** — key is only what this step would record: an
   ADR you write or recommend, or a design that contradicts or replaces an accepted one. Start the
   **`design-review`** agent once, for all of them together, with the spec, the files of the design, what the
   driver decided and the open questions with their options, without your arguments. Work in what holds, and
   put what is the driver's to decide into the questions; a finding never overrules them. No ADR? No review,
   however high the risk or size. No such agent in this session, or `NOT RUN`? Say so in the pull request, and
   go on.
4. **Push** — once no question is open that someone in the session could decide: commit as `arch: …` to the
   slice's branch, push what [decisions](../../references/decisions.md) lets out, and add what was decided to the draft pull request's description.

## Rules for the model

- Views follow [arc42](https://arc42.org/overview/); its goals and quality live in `features/`,
  its cross-cutting decisions in `docs/adrs/`.
- A box with parts of its own gets a view at the next level.
- A building-block view holds its subject's children and their direct neighbours. No element
  appears at two levels in one view.
- A runtime view holds only the elements that take a step.
- **Say a fact once.** A description says what an element is, in one sentence. What it does to
  another element, and by what mechanism, is a relation — never when, unless, or what the user is
  told: that is the spec's. How a story runs is the feature file; a runtime view shows only
  a sequence too complex to read from it. Why one feature is built this way needs no record; why
  every feature must be is an ADR.
- An ADR names the views it shaped, by view id; the model never names an ADR.
- Applications share no storage; one reaches another only through its API.
- Model your own parts. A library you use is a technology line; a package you write is a
  `library`.
- Where the system is headed is a view on this model, never a second model.
- **An element takes the spec's word** for what it is, never a second one — the [ubiquitous
  language](../../references/ubiquitous-language.md). A part the spec does not name takes the
  field's term; when two are in use, offer them with their source and ask.

## Layout

- `likec4.config.mjs` (`defineConfig`, never JSON): the project, its summary in
  `metadata.description`.
- `models/base-model.c4`: element kinds, people, externals, the system and its applications.
- `models/<part>.c4`: one per container or package, each `extend`ing its parent.
- `models/deployment.c4`: where each part runs.
- `views/views.c4`: every view.

## Done when

Each new job has an owner, and the draft pull request says in plain words which part does what. No
question is open that someone in the session could decide; a decision waiting for its owner has
kept its element out of the model. The model places the slice, the draft pull request says what was
decided and why, and an ADR exists only if a crucial decision was made — often none.
