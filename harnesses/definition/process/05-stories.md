# User Stories

> **Definition role** | Mode: `design-stories`
>
> Everything the Definition role produces is **technology- and UI-agnostic**. Stories describe what
> users want to accomplish, never how the interface works. Write-scope is
> `product-context/requirements/` only.

## Why this matters

Stories translate the observed human experience (journeys) into a structured backlog that answers:
what do we build, in what order, and what's the minimum viable slice? Without story mapping, teams
either build everything at once or pick features arbitrarily. The story map makes prioritisation
visible and forces the team to define "done" at each increment.

## The mental model

Jeff Patton's story-mapping method. Picture a wall of sticky notes:

- **Horizontal backbone** (top row) = major user activities, left to right in workflow order
- **Under each activity** = user tasks, then individual stories arranged vertically by priority
- **Horizontal lines** across the wall = release slices, each delivering incremental end-to-end value
- **Walking skeleton** = the thinnest line that touches every backbone activity

The discipline: stories describe **what users want to accomplish**, never how the interface works.
"I want to review the patient's status", not "I want to see the patient dashboard."

## Agnostic language rules

Same family as journey mapping — stories describe goals and outcomes, not implementations.

## Inputs (read-only, under `product-context/`)

- `requirements/journeys/*` — journeys provide the raw material for stories
- `research/user-models/personas/*` — stories reference personas
- `requirements/process-flows/business-rules-register.md` — rules reveal hidden activities and scope
  constraints; AC bullets cite `[BR-NN]` from here

## Process

**0. Align and check staleness.** If `research/value-framework.md` exists, verify each story/epic
traces to a value lever. Run `scripts/sync-status`; if journeys or models changed, report severity
and ask whether to re-process the delta.

**1. Identify the backbone.** The major user activities in chronological/logical order, drawn from
journey stages. Answers: "What are the big things users do?"

**2. Decompose into user tasks.** Under each backbone activity, list the tasks that make it up —
more granular, still high-level.

**3. Write user stories.** Under each task, write stories in standard format: "As a [persona], I
want to [goal] so that [outcome]." Arrange vertically by priority (most important at top). Include
UX-focused acceptance criteria.

**4. Define the walking skeleton.** The thinnest possible end-to-end slice — one story from each
backbone activity that together form a complete (if minimal) journey. Document what it proves and
what it defers.

**5. Cut release slices.** Draw horizontal lines across the map. Each slice adds incremental value.
Define which slices constitute MVP — the MVP boundary lives in `release-slices.md`.

**6. Author AC in `story-map.md`.** `story-map.md` is the **canonical source for both the stories
and their acceptance criteria**. There is no generated rendering to keep in sync — it is read
directly. For each story capture the stable DS-NNN ID, the backbone epic, the full "As a … I want
… so that …" text, and acceptance criteria as bullets (one testable requirement each, UI-agnostic).
Story-origin bullets carry no source tag; downstream-enriched bullets carry an inline source tag.

### Acceptance-criteria language rules

AC in `story-map.md` must be **UI-agnostic** — describe what the system must enable, not how the
interface implements it:

| Instead of | Write |
|---|---|
| "Show dropdown menu of countries" | "Allow the user to select from a list of countries" |
| "Display error toast" | "Inform the user of the error with corrective guidance" |
| "Click the Save button" | "The user confirms the save action" |
| "Pagination with 10 rows per page" | "Information presented in manageable sets with navigation to view more" |

Include specific business-logic values where applicable ("If country is the local jurisdiction,
validate the national-ID format").

### Foreign-key tags in AC bullets

Downstream modes enrich AC by appending bullets with an inline source tag at the end of the bullet.
Each tag is a **reference, not a copy** — the referenced text lives only in its owning file.

| Tag | Resolves to | Owner |
|---|---|---|
| `[BR-NN]` | business rule in `requirements/process-flows/business-rules-register.md` | `design-process-flows` |
| `[NOTIF-NNN]` | notification in `requirements/ia/notifications.md` | `design-ia` |
| `[STATE]` / `[BEHAVIOR]` | interaction state / behavioural spec | Design (interaction) |
| `[A11Y]` | accessibility pattern in `design/accessibility/` | Design (accessibility) |
| `[SPEC]` | gap surfaced during spec synthesis | Design (canvas → spec) |

Example AC bullets:
- `The user receives confirmation [NOTIF-012] [[NOTIF-012]] once submission completes`
- `Submission is rejected when the account balance is below the threshold [BR-07] [[BR-07]]`

## Outputs

| File | What it contains |
|---|---|
| `requirements/stories/story-map.md` | Canonical source for stories AND acceptance criteria — backbone, task decomposition, all stories prioritised vertically |
| `requirements/stories/walking-skeleton.md` | Thinnest end-to-end slice identified |
| `requirements/stories/release-slices.md` | Incremental release slices with the MVP boundary |

Every file opens with a provenance header.

## Rules

- **TECH- AND UI-AGNOSTIC** — stories describe user goals, not screens or interactions.
- Stories use "As a [persona], I want to [goal] so that [outcome]."
- Acceptance criteria are UX-focused: "information is available within 2 seconds", not "API returns
  200".
- The walking skeleton must touch EVERY backbone activity — if it doesn't, it's a slice.
- Prioritisation is vertical within each task column — top = most important.
- **DS-NNN IDs are stable.** Once assigned, permanent. Split → retire the original with a pointer to
  successors; merge → keep the survivor. Design's `SPEC-<area>-<n>` specs and
  `scripts/sync-traceability` depend on stable IDs.
- If upstream spec-style user stories exist, decompose them into finer-grained design stories.
- **`story-map.md` is the SSOT for stories and AC** — no generated rendering exists; edit it
  directly.
- **`[BR-NN]`/`[NOTIF-NNN]` are foreign keys, not copies.** Reference by ID; the text lives only in
  its owning file.
- **Retire, don't delete** — a superseded story keeps its ID with a `retired — see DS-NNN` note on
  its row.
- Apply the **ClawVault `[[wikilink]]` overlay** to every `DS-NNN`/`BR-NN`/`PER-NNN`/`NOTIF-NNN`
  mention.

## The aggregated requirements view (no BRD)

There is **no generated BRD spreadsheet**. `story-map.md` is itself the aggregated, UI-agnostic
requirements view for stories and acceptance criteria — read directly, never rendered into a
spreadsheet. The IA files (`rbac.md`, `notifications.md`, `data-dictionary.md`) and the business-
rules register complete that view alongside it.

## Feeds into

- **[Information Architecture](06-ia.md)** — stories define what each screen must support
- Design (interaction) — stories define what interactions each screen needs
- Design (canvas → `SPEC-<area>-<n>`) — each screen spec lists the stories it serves

Downstream of Definition, these stories are requirements that Design's specs cite. Keep the chain
**research → requirement → spec → code** walkable backward.
