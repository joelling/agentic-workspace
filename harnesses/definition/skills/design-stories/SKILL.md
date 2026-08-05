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
> - **Purpose:** structure what to build — backbone, walking skeleton, release slices, MVP scope.
> - **Inputs (soft):** journeys, personas, process-flow business rules + exception register.
> - **Outputs:** `requirements/stories/{<DS-NNN>.md (SSOT per story), story-map.md (index),
>   walking-skeleton.md, release-slices.md}`.
> - **Hard rules:** TECH- AND UI-AGNOSTIC. The walking skeleton must touch EVERY backbone
>   activity. Story format: "As a [persona], I want to [goal] so that [outcome]." Every story file
>   carries an **INVEST audit** (required quality gate).
> - **Common mistake:** a too-thick walking skeleton — it is the thinnest possible end-to-end
>   slice, not an MVP.

## Purpose

Organise user needs into a story map that reveals the product backbone, defines the thinnest
viable end-to-end slice (walking skeleton), and cuts release slices that deliver incremental
value. Stories describe **user goals and outcomes, never implementation**.

## The mental model

The classic story-mapping method. Picture a wall of sticky notes:

- **Horizontal backbone** (top row) = major user activities, left to right in workflow order
- **Under each activity** = user tasks, then individual stories arranged vertically by priority
- **Horizontal lines** across the wall = release slices, each delivering incremental end-to-end value
- **Walking skeleton** = the thinnest line that touches every backbone activity

The discipline: stories describe **what users want to accomplish**, never how the interface works.
"I want to review the patient's status", not "I want to see the patient dashboard."

## Agnostic language rules — non-negotiable

Same family as `design-journeys`:

| Instead of… | Write… |
|---|---|
| "click submit" | "complete the action" |
| "view the table" | "review the information" |
| "use the filter" | "narrow down results" |
| "the page loads" | "the information is available" |

## Dependency check (soft — warn, don't block)

Read-only under `product-context/`:

- `requirements/journeys/*` — journeys provide the raw material for stories
- `research/user-models/personas/*` — stories reference personas
- `research/user-models/jtbd.md` — the job a story serves; a job's **emotional** dimension becomes
  non-functional AC, its **social** dimension a constraint (00-overview, *Routing a job*)
- `requirements/process-flows/business-rules-register.md` — rules reveal hidden activities and
  scope constraints; AC bullets cite `[BR-NN]` from here
- `requirements/process-flows/exception-register.md` — a user-visible exception's outcome becomes an
  AC bullet `[EXC-NN]` (mechanics stay in the register)

## Workflow

### Step 0 — alignment & staleness

1. **Value alignment.** If `research/value-framework.md` exists, verify each story (or epic) traces
   to a vision element, driver, or value lever. Flag outputs whose purpose is unclear.
2. **Staleness.** Run `scripts/sync-status`. If journeys or models changed, report the change class
   and ask: re-process the delta, or proceed? Re-process incrementally.

### Step 1 — Backbone (top of `story-map.md`)

The backbone is the horizontal top row — the major **user activities** in workflow order, drawn
from journey stages. Open `product-context/requirements/stories/story-map.md` (provenance header
first) with:

```markdown
## Backbone
### Activities (left → right, in workflow order)
1. <Activity 1> — <what the user is doing>
2. <Activity 2> — <…>
```

### Step 2 — Decompose into user tasks

Under each backbone activity, list the user tasks that make it up — more granular than activities,
still high-level. Keep this in the same `story-map.md`.

### Step 3 — Index the stories in `story-map.md`

Under each task, list the stories arranged **vertically by priority** (most important at top). In
`story-map.md` this is now an **index** — one row per story, no per-story detail (that lives in the
story file, Step 3b):

```markdown
## Story Map

### <Activity 1>
#### <Task 1.1>
- **DS-001** [[DS-001]] — <one-line title> · slice 0 · status `ready` → [DS-001.md](DS-001.md)
- **DS-002** [[DS-002]] — <one-line title> · slice 1 · status `blocked` → [DS-002.md](DS-002.md)
```

`story-map.md` is the **index/inventory**; the per-story file is the SSOT (Step 3b).

### Step 3b — Author each story file (the SSOT)

Write one rich file per story at `product-context/requirements/stories/<DS-NNN>.md` (provenance
header first). This file — not `story-map.md` — is the **SSOT for the story**:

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

**Cardinality (keeps the story spine tech-agnostic):** an **exception → an AC** (`[EXC-NN]`); an
**integration → a `depends-on` edge** (`[INT-NN]`), never AC; a **data-flow → a `moves-data` edge**
(`[DF-NN]`), never AC. Only rules and exceptions land as AC.

**Per-story status can differ within one flow** — two stories in one JTBD may be `ready` and
`blocked`; status is a per-story judgement recorded in the file and mirrored in the index row.

**INVEST ⟺ mapping interlock (one ruleset).** INVEST is not a parallel checklist — each letter is a
read-out of a mapping rule, which resolves the two apparent conflicts: **Independent ≠ zero-dependency**
(it means `depends-on` edges are *explicit & acyclic*; a walking-skeleton bundle is `⚠ partial`, never
a fail), and **Estimable ⟺ the per-flow vertical is walked** (its `[EXC]`/`INT`/`DF` edges complete,
no open `OH-`/`AP-`) — the same judgement the snapshot coverage audit makes at slice level.

| INVEST | read-out of… | `✓` when |
|---|---|---|
| Independent | dependency structure | `depends-on` explicit & acyclic; distinct increment (bundled = `⚠ partial`) |
| Negotiable | cardinality rule | AC = outcomes; mechanics in registers |
| Valuable | "no enabler stories" | a user goal, not a folded-in schema |
| Estimable | the per-flow vertical | vertical walked — `[EXC]`/`INT`/`DF` complete, no open `OH-`/`AP-` |
| Small | backbone→task→story | one goal at the `DS-NNN` leaf (never audit an activity/task) |
| Testable | AC-with-FKs | every AC checkable; `[BR]`/`[EXC]`/`[NOTIF]` resolve |

Audit outcome must agree with the story's slice + the snapshot coverage audit: `ready` (all ✓) ·
`partial` (Independent/Small `⚠`, shippable in slice) · `blocked` (Estimable/Testable fails).

### Step 4 — Walking skeleton

The thinnest possible end-to-end slice — one story from each backbone activity that together form a
complete (if minimal) journey. Write to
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

### Step 5 — Release slices + MVP boundary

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

### Step 6 — close out

1. Stamp/refresh provenance headers on every changed file.
2. Run `scripts/sync-traceability` to confirm every story cites a journey/persona, every `[BR-NN]`/
   `[EXC-NN]` resolves to its register, and every edge (`INT-NN`/`DF-NN`/`SCR-NNN`) resolves; report
   downstream staleness (IA).
3. Confirm every story file carries an INVEST audit; flag any not-build-ready story.
4. Apply the ClawVault `[[wikilink]]` overlay; `scripts/clawvault-index` indexes the new edges.

## Acceptance criteria — language + foreign keys (no BRD)

There is **no generated BRD spreadsheet** in this workspace. The per-story files are the
aggregated, UI-agnostic requirements view — read directly, not rendered into a spreadsheet;
`story-map.md` indexes them.

**AC language must be UI-agnostic** — describe what the system enables, not how the interface
implements it:

| Instead of | Write |
|---|---|
| "Show dropdown of countries" | "Allow the user to select from a list of countries" |
| "Display error toast" | "Inform the user of the error with corrective guidance" |
| "Click the Save button" | "The user confirms the save action" |
| "Pagination with 10 rows" | "Information presented in manageable sets with navigation to view more" |

Include specific business-logic values where known ("If country is the local jurisdiction, validate
the national-ID format").

**Foreign-key tags** let downstream modes enrich AC by appending bullets with an inline source tag
at the end of the bullet. Story-origin bullets carry no tag. The tag is a **reference, not a copy** —
the referenced text lives only in its owning file:

| Tag | Resolves to | Owner |
|---|---|---|
| `[BR-NN]` | business rule in `requirements/process-flows/business-rules-register.md` | design-process-flows |
| `[EXC-NN]` | exception's user-visible outcome in `requirements/process-flows/exception-register.md` (mechanics stay there) | design-process-flows |
| `[NOTIF-NNN]` | notification in `requirements/ia/notifications.md` | design-ia |
| `[STATE]` / `[BEHAVIOR]` | interaction state / behavioural spec in `specs/`/`design/` | Design (interaction) |
| `[A11Y]` | accessibility pattern in `design/accessibility/` | Design (accessibility) |
| `[SPEC]` | gap surfaced during spec synthesis | Design (canvas → spec) |

**Cardinality:** an **exception → an AC** (`[EXC-NN]`); an **integration → a `depends-on` edge**
(`[INT-NN]`); a **data-flow → a `moves-data` edge** (`[DF-NN]`). Integrations and data-flows are
never AC — they are edges (Step 3b), which keeps the story spine tech-agnostic.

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

- [ ] One `requirements/stories/<DS-NNN>.md` per story — statement, AC (with `[BR-NN]`/`[EXC-NN]`),
      edges (`depends-on`/`moves-data`/`renders-on`), INVEST audit, provenance
- [ ] `requirements/stories/story-map.md` — backbone, task decomposition, one index row per story
      (ID, title, epic, slice, status, link)
- [ ] `requirements/stories/walking-skeleton.md` — thinnest end-to-end slice
- [ ] `requirements/stories/release-slices.md` — incremental slices + MVP boundary
- [ ] All stories tech/UI-agnostic — no implementation language
- [ ] Every story has an INVEST audit; any failing Estimable/Testable is flagged not-build-ready
- [ ] Every `[BR-NN]`/`[EXC-NN]`/`[NOTIF-NNN]` is a reference resolving to its owning file (no copied
      text); `[INT-NN]`/`[DF-NN]` appear only as edges, never AC
- [ ] Provenance headers and ClawVault overlay applied

## Rules

- **TECH- AND UI-AGNOSTIC** — stories describe goals and outcomes, not screens or interactions.
- Stories use "As a [persona], I want to [goal] so that [outcome]."
- Acceptance criteria are UX-focused: "information is available within 2 seconds", "the user can
  complete the task without training" — not "API returns 200".
- The walking skeleton must touch EVERY backbone activity — if it doesn't, it's a slice, not a
  skeleton.
- Prioritisation is vertical within each task column — top = most important.
- If upstream spec-style user stories exist, decompose them into finer-grained design stories
  rather than duplicating them.
- **DS-NNN IDs are stable.** Once assigned, permanent. Split → retire the original with a pointer to
  successors; merge → keep the survivor, note the retired one. Design's `SPEC-<area>-<n>` specs and
  `scripts/sync-traceability` depend on stable IDs.
- **The per-story file `<DS-NNN>.md` is the SSOT; `story-map.md` is the index.** Edit the story file
  directly (statement, AC, edges, INVEST); keep the index row in step — never duplicate detail into
  the index.
- **Every story carries an INVEST audit** — the required quality gate; a story failing Estimable or
  Testable is flagged not-build-ready (with a recommended split/blocker), not passed through.
- **Per-story status can differ within one flow** — status is a per-story judgement.
- **`[BR-NN]`/`[EXC-NN]`/`[NOTIF-NNN]` are foreign keys, not copies.** Reference by ID; the text
  lives only in its owning file. `[INT-NN]`/`[DF-NN]` are **edges, not AC**.
- **Retire, don't delete** — a superseded story keeps its ID with a `retired — see DS-NNN` note on
  its index row and file heading; the ID is never reused.
- **ClawVault overlay** — every `DS-NNN`/`BR-NN`/`EXC-NN`/`INT-NN`/`DF-NN`/`SCR-NNN`/`PER-NNN`/
  `NOTIF-NNN` mention also appears adjacent as `[[ID]]`; the plain ID is the foreign key for
  `scripts/sync-traceability`, the wikilink the edge `scripts/clawvault-index` indexes.
- **Traceability chain** — these stories are requirements Design's specs cite; keep research →
  requirement → spec → code walkable backward.
