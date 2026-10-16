---
name: design-stories
description: >
  Builds a user story map — backbone activities, walking skeleton, and
  release slices — plus one rich SSOT file per story. Every story is technology- and UI-agnostic,
  describing user goals and outcomes, not implementation. Use this to structure what to build,
  define MVP scope, and prioritise. Creates into product-context/requirements/stories/ — each
  <DS-NNN>.md is the SSOT for its story (statement, AC with [BR-NN]/[EXC-NN] FKs, depends-on /
  moves-data / renders-on edges, INVEST audit, provenance); story-map.md is the index/inventory.
  Triggers on: "story map", "user stories", "story file", "INVEST audit", "acceptance criteria",
  "MVP scope", "feature priority", "backlog", "walking skeleton", "backbone", "release slices",
  "what to build first", "prioritise features", "scope", or when translating journeys into a
  buildable backlog. Upstream: design-journeys, design-process-flows (business rules, exception
  paths, and the exception register reveal hidden backbone activities and scope constraints).
---

# User Story Mapping (tech/UI-agnostic)

> **Definition role · write-scope `product-context/requirements/**` only.**
>
> **Quick reference**
> - **Purpose:** structure what to build. That means the backbone, the walking skeleton, the
>   release slices, and the MVP scope.
> - **Inputs (soft):** journeys, personas, process-flow business rules, and the exception
>   register.
> - **Outputs:** in `requirements/stories/`, one `<DS-NNN>.md` per story, plus `story-map.md`,
>   `walking-skeleton.md` and `release-slices.md`. Each `<DS-NNN>.md` is the SSOT for its
>   story; `story-map.md` indexes them.
> - **Hard rules:** TECH- AND UI-AGNOSTIC. The walking skeleton must touch every backbone
>   activity. Story format: "As a [persona], I want to [goal] so that [outcome]." Every story file
>   carries an **INVEST audit**, which is a required quality gate.
> - **Common mistake:** sizing the walking skeleton like an MVP. The skeleton is the thinnest
>   possible end-to-end slice.

## Purpose

Organise user needs into a story map. The map reveals the product backbone and defines the
thinnest viable end-to-end slice, which is the walking skeleton. It then cuts release slices
that deliver incremental value. Stories describe user goals and outcomes, never implementation.

## The mental model

The classic story-mapping method. Picture a wall of sticky notes:

- **Horizontal backbone** (top row) = major user activities, left to right in workflow order
- **Under each activity** = user tasks, then individual stories arranged vertically by priority
- **Horizontal lines** across the wall = release slices, each delivering incremental end-to-end value
- **Walking skeleton** = the thinnest line that touches every backbone activity

The discipline: stories describe what users want to accomplish, never how the interface works.
Write "I want to review the patient's status" rather than "I want to see the patient dashboard."

## Agnostic language rules (non-negotiable)

Same family as `design-journeys`:

| Instead of… | Write… |
|---|---|
| "click submit" | "complete the action" |
| "view the table" | "review the information" |
| "use the filter" | "narrow down results" |
| "the page loads" | "the information is available" |

## Dependency check (soft: warn, don't block)

Read-only under `product-context/`:

- `requirements/journeys/*`: journeys provide the raw material for stories
- `research/user-models/personas/*`: stories reference personas
- `research/user-models/jtbd.md`: the job a story serves. A job's emotional dimension
  becomes non-functional acceptance criteria, written AC throughout this file. Its social
  dimension becomes a constraint (00-overview, *Routing a job*)
- `requirements/process-flows/business-rules-register.md`: rules reveal hidden activities and
  scope constraints. AC bullets cite `[BR-NN]` from here
- `requirements/process-flows/exception-register.md`: a user-visible exception's outcome becomes an
  AC bullet `[EXC-NN]` (mechanics stay in the register)

## Workflow

### Step 0: alignment & staleness

1. **Value alignment.** If `research/value-framework.md` exists, verify each story (or epic) traces
   to a vision element, driver, or value lever. Flag outputs whose purpose is unclear.
2. **Staleness.** Run `scripts/sync-status`. If journeys or models changed, report the change class
   and ask: re-process the delta, or proceed? Re-process incrementally.

### Step 1: Backbone (top of `story-map.md`)

The backbone is the horizontal top row. It holds the major user activities in workflow
order, drawn from journey stages. Open `product-context/requirements/stories/story-map.md`
(provenance header first) with:

```markdown
## Backbone
### Activities (left → right, in workflow order)
1. <Activity 1> — <what the user is doing>
2. <Activity 2> — <…>
```

### Step 2: Decompose into user tasks

Under each backbone activity, list the user tasks that make it up. Tasks are more granular than
activities and still high-level. Keep this in the same `story-map.md`.

### Step 3: Index the stories in `story-map.md`

Under each task, list the stories arranged vertically by priority, most important at the
top. In `story-map.md` this is now an index: one row per story, with no per-story detail.
That detail lives in the story file, described in Step 3b.

```markdown
## Story Map

### <Activity 1>
#### <Task 1.1>
- **DS-001** [[DS-001]] — <one-line title> · slice 0 · status `ready` → [DS-001.md](DS-001.md)
- **DS-002** [[DS-002]] — <one-line title> · slice 1 · status `blocked` → [DS-002.md](DS-002.md)
```

`story-map.md` is the index/inventory; the per-story file is the SSOT (Step 3b).

### Step 3b: Author each story file (the SSOT)

Write one rich file per story at `product-context/requirements/stories/<DS-NNN>.md` (provenance
header first). This file, rather than `story-map.md`, is the SSOT for the story:

```markdown
# DS-001 — <title>
> **Backbone:** <activity> · **Origin:** <upstream story/PRD ref> · **Slice:** <n> ·
> **Status:** `ready | partial | blocked` · **Persona:** PER-NNN [[PER-NNN]]

## Story
**As a** <persona>, **I want to** <goal> **so that** <outcome>.

## Acceptance criteria
1. <UX-focused, UI-agnostic obligation> [BR-07] [[BR-07]]
2. <…> when <exception> → <outcome> [EXC-02] [[EXC-02]]

## Edges  *(not AC — dependency & reference, for the snapshot closure)*
- **depends-on (stories):** DS-00N [[DS-00N]]
- **depends-on (integrations):** INT-NN [[INT-NN]]
- **moves-data:** DF-NN [[DF-NN]]
- **renders-on (screens):** SCR-NNN [[SCR-NNN]]

## INVEST audit
| | Verdict | Note |
|---|---|---|
| Independent | ✓ / ⚠ | <one line> |
| Negotiable  | ✓ | AC state experience; mechanics live in the registers |
| Valuable    | ✓ | <one line> |
| Estimable   | ✓ / ⚠ | <one line — ⚠ ⇒ not build-ready, flag a split> |
| Small       | ✓ | <one line> |
| Testable    | ✓ | <one line> |
**Audit outcome:** `ready | partial | blocked` — <one-line rationale>

## Provenance
<upstream trace → DS-NNN. No ungrounded AC.>
```

**Cardinality.** These three mappings are what keep the story spine tech-agnostic. An
exception → an AC (`[EXC-NN]`). An integration → a `depends-on` edge (`[INT-NN]`),
never AC. A data-flow → a `moves-data` edge (`[DF-NN]`), never AC. Only rules and
exceptions land as AC.

**Per-story status can differ within one flow.** Two stories in one JTBD may be `ready` and
`blocked`. Status is a per-story judgement, recorded in the file and mirrored in the index row.

**INVEST ⟺ mapping interlock (one ruleset).** INVEST is not a parallel checklist bolted onto
the map. Each letter is a read-out of a mapping rule, and reading it that way resolves the two
places where INVEST and mapping appear to conflict.

**Independent does not mean zero-dependency.** It means the `depends-on` edges are *explicit &
acyclic* and the story adds a distinct increment. A walking-skeleton bundle is `⚠ partial`, never
a fail.

**Estimable holds exactly when the per-flow vertical is walked**, which is to say its
`[EXC]`/`INT`/`DF` edges are complete and no `OH-`/`AP-` is open. That is the same judgement the
snapshot coverage audit makes at slice level.

| INVEST | read-out of… | `✓` when |
|---|---|---|
| Independent | dependency structure | `depends-on` explicit & acyclic; distinct increment (bundled = `⚠ partial`) |
| Negotiable | cardinality rule | AC = outcomes; mechanics in registers |
| Valuable | "no enabler stories" | a user goal, not a folded-in schema |
| Estimable | the per-flow vertical | vertical walked — `[EXC]`/`INT`/`DF` complete, no open `OH-`/`AP-` |
| Small | backbone→task→story | one goal at the `DS-NNN` leaf (never audit an activity/task) |
| Testable | AC-with-FKs | every AC checkable; `[BR]`/`[EXC]`/`[NOTIF]` resolve |

The audit outcome must agree with the story's slice and with the snapshot coverage audit.
`ready` means all six verdicts are ✓. `partial` means Independent or Small is `⚠` yet the story
is shippable in its slice. `blocked` means Estimable or Testable fails.

### Step 4: Walking skeleton

The walking skeleton is the thinnest possible end-to-end slice. It takes one story from each
backbone activity, and together those stories form a complete (if minimal) journey. Write to
`product-context/requirements/stories/walking-skeleton.md` (provenance header first):

```markdown
## Walking Skeleton
### Principle
The thinnest slice that touches every backbone activity and delivers a complete (if minimal)
end-to-end experience.

### Selected stories
| Activity | Task | Story | Why this one? |
|---|---|---|---|

### What it proves
<Which questions it answers, which risks it retires>

### What it defers
<Important functionality intentionally left out of the skeleton>
```

### Step 5: Release slices + MVP boundary

Draw horizontal lines across the map. Each slice adds incremental value on top of the previous.
Write to `product-context/requirements/stories/release-slices.md` (provenance header first). The
**MVP boundary** lives here (no separate mvp-scope file):

```markdown
## Release Slices

### Slice 1: <Name> (Walking Skeleton)
**Value delivered:** <what users can do after this slice>
**Stories:** DS-001 [[DS-001]], DS-004 [[DS-004]], …

### Slice 2: <Name>
**Value delivered:** <incremental value>
**Stories:** DS-007 [[DS-007]], …

### MVP boundary
**Included (must have):** DS-001 … — with rationale.
**Deferred (important, not MVP):** DS-0NN … — with target slice + rationale.
**Out of scope:** <item> — <reason>.

### MVP acceptance criteria (UX perspective)
- [ ] <end-to-end criterion>
```

### Step 6: close out

1. Stamp/refresh provenance headers on every changed file.
2. Run `scripts/sync-traceability`. It confirms that every story cites a journey or persona,
   that every `[BR-NN]`/`[EXC-NN]` resolves to its register, and that every edge
   (`INT-NN`/`DF-NN`/`SCR-NNN`) resolves. Report downstream staleness (IA).
3. Confirm every story file carries an INVEST audit; flag any not-build-ready story.
4. Apply the ClawVault `[[wikilink]]` overlay; `scripts/clawvault-index` indexes the new edges.
5. Confirm every changed story that a spec or a composed frame already uses has an `action`
   handoff to Design citing the stale `SPEC` or `SCR` (see Cross-role handoffs).

## Cross-role handoffs

**Definition → Design (`action`).** File an `action` handoff to Design when you change a story that
Design has already built on. Design has built on a row when a spec cites it (`grep -rl '<ID>' product-context/specs/` finds one), or a screen the story `renders-on` has `figma-readiness` past `not-started`.

A change is one that alters meaning: a new, changed or struck acceptance criterion, a changed edge, or a retirement. A wording fix or a wikilink overlay
is not.

File it as you make the change: `scripts/handoff file --to design --ref <stale SPEC or SCR>,<changed ID> --what "<what changed; what it makes wrong>"`.
The stale `SPEC-<area>-<n>` or `SCR-NNN` is what tells Design where to look.

Do not file for a new row that no spec or frame uses yet. The graph and the readiness gate surface it
to Design unprompted. This is the base deciding rule in `harnesses/base/process/01-handoff.md`: file
when the other role's existing work becomes wrong, and not when the graph would surface the change
anyway.

**The receiving side.** Design files an `action` handoff when a spec or a composed screen needs
a story the registers lack, and states the interim design choice it made. Author the missing row,
confirm or overturn that choice in the row, then run `scripts/handoff close <id> --resolved-by <new ID>`.

## Acceptance criteria: language + foreign keys (no BRD)

There is no generated BRD spreadsheet in this workspace. BRD stands for business
requirements document. The per-story files are the aggregated, UI-agnostic requirements view.
Read them directly rather than rendering them into a spreadsheet. `story-map.md` indexes them.

**AC language must be UI-agnostic.** Describe what the system enables rather than how the
interface implements it:

| Instead of | Write |
|---|---|
| "Show dropdown of countries" | "Allow the user to select from a list of countries" |
| "Display error toast" | "Inform the user of the error with corrective guidance" |
| "Click the Save button" | "The user confirms the save action" |
| "Pagination with 10 rows" | "Information presented in manageable sets with navigation to view more" |

Include specific business-logic values where known, for example
"If country is the local jurisdiction, validate the national-ID format".

Each criterion is one testable EARS statement (Easy Approach to Requirements Syntax): an
optional trigger or precondition clause, then one system response; any `[BR-NN]`/`[EXC-NN]`
tag closes the bullet. Story statements keep the map's existing form, with INVEST as the
audit.

**Foreign-key tags** let downstream modes enrich AC by appending bullets with an inline source
tag at the end of the bullet. Story-origin bullets carry no tag. A tag is a reference rather
than a copy: the referenced text lives only in its owning file.

| Tag | Resolves to | Owner |
|---|---|---|
| `[BR-NN]` | business rule in `requirements/process-flows/business-rules-register.md` | design-process-flows |
| `[EXC-NN]` | exception's user-visible outcome in `requirements/process-flows/exception-register.md` (mechanics stay there) | design-process-flows |
| `[NOTIF-NNN]` | notification in `requirements/ia/notifications.md` | design-ia |
| `[STATE]` / `[BEHAVIOR]` | interaction state / behavioural spec in `specs/`/`design/` | Design (interaction) |
| `[A11Y]` | accessibility pattern in `design/accessibility/` | Design (accessibility) |
| `[SPEC]` | gap surfaced during spec synthesis | Design (canvas → spec) |

**Cardinality.** Each register entry maps to exactly one place in a story:

| Register entry | Becomes |
|---|---|
| An exception | an AC bullet, tagged `[EXC-NN]` |
| An integration | a `depends-on` edge, tagged `[INT-NN]` |
| A data-flow | a `moves-data` edge, tagged `[DF-NN]` |

Integrations and data-flows are never AC. They are edges, as set out in Step 3b, and that is
what keeps the story spine tech-agnostic.

Example AC bullets:
- `The user receives confirmation [NOTIF-012] [[NOTIF-012]] once submission completes`
- `Submission is rejected when the account balance is below the threshold [BR-07] [[BR-07]]`
- `When the item is no longer available → inform the user and offer another [EXC-01] [[EXC-01]]`

## Routing gate (where each output lands)

| Output | Create-path (inside Definition write-scope) |
|---|---|
| Per-story SSOT file (statement, AC, edges, INVEST) | `requirements/stories/<DS-NNN>.md` |
| Backbone + index of stories (one row each) | `requirements/stories/story-map.md` |
| Walking skeleton | `requirements/stories/walking-skeleton.md` |
| Release slices + MVP boundary | `requirements/stories/release-slices.md` |

Create parent dirs on first write. Never write outside `product-context/requirements/`.

## Output checklist

- [ ] One `requirements/stories/<DS-NNN>.md` per story: statement, AC (with `[BR-NN]`/`[EXC-NN]`),
      edges (`depends-on`/`moves-data`/`renders-on`), INVEST audit, provenance
- [ ] `requirements/stories/story-map.md`: backbone, task decomposition, one index row per story
      (ID, title, epic, slice, status, link)
- [ ] `requirements/stories/walking-skeleton.md`: thinnest end-to-end slice
- [ ] `requirements/stories/release-slices.md`: incremental slices + MVP boundary
- [ ] All stories tech/UI-agnostic, with no implementation language
- [ ] Every story has an INVEST audit; any failing Estimable/Testable is flagged not-build-ready
- [ ] Every `[BR-NN]`/`[EXC-NN]`/`[NOTIF-NNN]` is a reference resolving to its owning file (no copied
      text); `[INT-NN]`/`[DF-NN]` appear only as edges, never AC
- [ ] Provenance headers and ClawVault overlay applied

## Rules

- **A change to a story Design has built on is an `action` handoff to Design.** Cite the
  stale `SPEC` or `SCR`. A new row that nothing uses yet needs no handoff.
- **TECH- AND UI-AGNOSTIC.** Stories describe goals and outcomes, never screens or interactions.
- Stories use "As a [persona], I want to [goal] so that [outcome]."
- Acceptance criteria are UX-focused. "information is available within 2 seconds" and
  "the user can complete the task without training" are AC; "API returns 200" is not.
- The walking skeleton must touch every backbone activity. If it does not, it is a slice rather
  than a skeleton.
- Prioritisation is vertical within each task column, with the most important at the top.
- If upstream spec-style user stories exist, decompose them into finer-grained design stories
  rather than duplicating them.
- **DS-NNN IDs are stable.** Once assigned, an ID is permanent. On a split, retire the original
  with a pointer to its successors. On a merge, keep the survivor and note the retired one.
  Design's `SPEC-<area>-<n>` specs and `scripts/sync-traceability` depend on stable IDs.
- **The per-story file `<DS-NNN>.md` is the SSOT; `story-map.md` is the index.** Edit the story
  file directly, meaning its statement, AC, edges and INVEST audit. Keep the index row in step,
  and never duplicate detail into the index.
- **Every story carries an INVEST audit.** It is the required quality gate. A story failing
  Estimable or Testable is flagged not-build-ready, with a recommended split or the blocker,
  rather than passed through.
- **Per-story status can differ within one flow.** Status is a per-story judgement.
- **`[BR-NN]`/`[EXC-NN]`/`[NOTIF-NNN]` are foreign keys, not copies.** Reference them by ID; the
  text lives only in its owning file. `[INT-NN]`/`[DF-NN]` are edges, never AC.
- **Retire, don't delete.** A superseded story keeps its ID, carrying a `retired — see DS-NNN`
  note on its index row and file heading. The ID is never reused.
- **ClawVault overlay.** Every `DS-NNN`/`BR-NN`/`EXC-NN`/`INT-NN`/`DF-NN`/`SCR-NNN`/`PER-NNN`/
  `NOTIF-NNN` mention also appears adjacent as `[[ID]]`. The plain ID is the foreign key for
  `scripts/sync-traceability`, and the wikilink is the edge `scripts/clawvault-index` indexes.
- **Traceability chain.** These stories are requirements that Design's specs cite. Keep
  research → requirement → spec → code walkable backward.
