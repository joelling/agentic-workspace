---
name: design-stories
description: >
  Builds a user story map (Jeff Patton method) — backbone activities, walking skeleton, and
  release slices. Every story is technology- and UI-agnostic, describing user goals and outcomes,
  not implementation. Use this to structure what to build, define MVP scope, and prioritise.
  Creates into product-context/requirements/stories/ — story-map.md is the canonical source for
  stories AND acceptance criteria. Triggers on: "story map", "user stories", "MVP scope", "feature
  priority", "backlog", "walking skeleton", "backbone", "release slices", "what to build first",
  "prioritise features", "scope", or when translating journeys into a buildable backlog. Upstream:
  design-journeys, design-process-flows (business rules and exception paths reveal hidden backbone
  activities and scope constraints).
---

# User Story Mapping — Jeff Patton method (tech/UI-agnostic)

> **Definition role · write-scope `product-context/requirements/**` only.**
>
> **Quick reference**
> - **Purpose:** structure what to build — backbone, walking skeleton, release slices, MVP scope.
> - **Inputs (soft):** journeys, personas, process-flow business rules.
> - **Outputs:** `requirements/stories/{story-map.md, walking-skeleton.md, release-slices.md}`.
> - **Hard rules:** TECH- AND UI-AGNOSTIC. The walking skeleton must touch EVERY backbone
>   activity. Story format: "As a [persona], I want to [goal] so that [outcome]."
> - **Common mistake:** a too-thick walking skeleton — it is the thinnest possible end-to-end
>   slice, not an MVP.

## Purpose

Organise user needs into a story map that reveals the product backbone, defines the thinnest
viable end-to-end slice (walking skeleton), and cuts release slices that deliver incremental
value. Stories describe **user goals and outcomes, never implementation**.

## The mental model

Jeff Patton's story mapping. Picture a wall of sticky notes:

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
- `requirements/process-flows/business-rules-register.md` — rules reveal hidden activities and
  scope constraints; AC bullets cite `[BR-NN]` from here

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

### Step 3 — Write user stories

Under each task, write stories in standard format, arranged **vertically by priority** (most
important at top):

```markdown
## Story Map

### <Activity 1>
#### <Task 1.1>
- **DS-001**: As a <persona>, I want to <goal> so that <outcome>
  - <UX-focused acceptance criterion>
  - <UX-focused acceptance criterion> [BR-07] [[BR-07]]
- **DS-002**: As a <persona>, I want to <goal> so that <outcome>
```

`story-map.md` is the **canonical source for both the stories and their acceptance criteria**.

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
2. Run `scripts/sync-traceability` to confirm every story cites a journey/persona and every
   `[BR-NN]` resolves to the register; report downstream staleness (IA).
3. Apply the ClawVault `[[wikilink]]` overlay; `scripts/clawvault-index` indexes the new edges.

## Acceptance criteria — language + foreign keys (no BRD)

There is **no generated BRD spreadsheet** in this workspace. `story-map.md` is itself the
aggregated, UI-agnostic requirements view — it is read directly, not rendered into a spreadsheet.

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
| `[NOTIF-NNN]` | notification in `requirements/ia/notifications.md` | design-ia |
| `[STATE]` / `[BEHAVIOR]` | interaction state / behavioural spec in `specs/`/`design/` | Design (interaction) |
| `[A11Y]` | accessibility pattern in `design/accessibility/` | Design (accessibility) |
| `[SPEC]` | gap surfaced during spec synthesis | Design (canvas → spec) |

Example AC bullets:
- `The user receives confirmation [NOTIF-012] [[NOTIF-012]] once submission completes`
- `Submission is rejected when the account balance is below the threshold [BR-07] [[BR-07]]`

## Routing gate (where each output lands)

| Output | Create-path (inside Definition write-scope) |
|---|---|
| Backbone + full story map + canonical AC | `requirements/stories/story-map.md` |
| Walking skeleton | `requirements/stories/walking-skeleton.md` |
| Release slices + MVP boundary | `requirements/stories/release-slices.md` |

Create parent dirs on first write. Never write outside `product-context/requirements/`.

## Output checklist

- [ ] `requirements/stories/story-map.md` — backbone, task decomposition, all stories
      (prioritised vertically), canonical AC
- [ ] `requirements/stories/walking-skeleton.md` — thinnest end-to-end slice
- [ ] `requirements/stories/release-slices.md` — incremental slices + MVP boundary
- [ ] All stories tech/UI-agnostic — no implementation language
- [ ] Every `[BR-NN]`/`[NOTIF-NNN]` is a reference resolving to its owning file (no copied text)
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
- **`story-map.md` is the SSOT for stories and AC.** No generated rendering exists to keep in sync —
  edit `story-map.md` directly.
- **`[BR-NN]`/`[NOTIF-NNN]` are foreign keys, not copies.** Reference by ID; the text lives only in
  its owning file.
- **Retire, don't delete** — a superseded story keeps its ID with a `retired — see DS-NNN` note on
  its row; the ID is never reused.
- **ClawVault overlay** — every `DS-NNN`/`BR-NN`/`PER-NNN`/`NOTIF-NNN` mention also appears adjacent
  as `[[ID]]`; the plain ID is the foreign key for `scripts/sync-traceability`, the wikilink the
  edge `scripts/clawvault-index` indexes.
- **Traceability chain** — these stories are requirements Design's specs cite; keep research →
  requirement → spec → code walkable backward.
