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

The classic story-mapping method. Picture a wall of sticky notes:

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
- `research/user-models/jtbd.md` — the job a story ultimately serves; a job's **emotional**
  dimension becomes non-functional AC, its **social** dimension a constraint
  ([00-overview](00-overview.md), *Routing a job*)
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

**6. Author the story files (the SSOT) + `story-map.md` (the index).** Each story is **one rich file**
at `requirements/stories/<DS-NNN>.md` — that file is the SSOT for the story. `story-map.md` is
demoted to an **index/inventory**: backbone, task decomposition, and one row per story (ID + title +
epic + slice + status + link to the file), no per-story detail duplicated. Each story file carries:

- the stable `DS-NNN` ID, backbone epic, slice, per-story **status**, and persona;
- the full "As a … I want … so that …" statement;
- **acceptance criteria** as bullets (one testable requirement each, UI-agnostic), foreign-keyed
  `[BR-NN]` for a rule and `[EXC-NN]` for an exception's user-visible outcome — mechanics stay in
  their registers;
- **edges** (not AC — for the snapshot closure): `depends-on` other stories and integrations
  (`INT-NN`), `moves-data` (`DF-NN`), `renders-on` (`SCR-NNN`);
- an **INVEST audit** (Independent / Negotiable / Valuable / Estimable / Small / Testable) — the
  required quality gate (see below);
- a provenance header and an upstream trace (no ungrounded AC).

Story-origin AC bullets carry no source tag; downstream-enriched bullets carry an inline source tag.

**Per-story status can differ within one flow.** Two stories sharing a JTBD/flow may sit at
different statuses (e.g. one `ready`, its sibling `blocked` pending a patch) — status is a
per-story judgement, recorded in the story file and mirrored in the index row.

### The INVEST audit (required quality gate)

Every story file carries an INVEST audit — a short table judging
**Independent, Negotiable, Valuable, Estimable, Small, Testable**, each with a verdict and a
one-line note, closing with an
**audit outcome** (`ready` / `partial` / `blocked`). A story that fails Estimable or Testable is not
build-ready; flag it (with a recommended split or the blocker) rather than passing it through. The
audit outcome is what the index row's status reflects.

### How INVEST and the story-mapping method interlock (one ruleset, not two)

INVEST is **not a second checklist bolted onto the map** — in a story map each INVEST letter is a
*read-out of a mapping rule*, so the two are a single method. This resolves the two places they
appear to conflict:

- **Independent, in a mapped backlog, does NOT mean zero-dependency.** The backbone, the walking
  skeleton, and the release slices deliberately *create* ordering and dependency — that is the method
  working, not a defect. A story is "Independent" when its dependencies are **explicit** (declared as
  `depends-on` edges) and **acyclic**, and it adds a **distinct increment**. A walking-skeleton story
  is not independently *releasable* but is independently *identifiable and prioritisable* — record it
  `⚠ partial — bundled in slice N`, never fail it.
- **Estimable is the bridge to the per-flow vertical.** A story whose exceptions / integrations /
  data-flows are not yet mapped (vertical un-walked, or an open `OH-`/`AP-` parameter) is
  **not Estimable** — its scope is unknown. So `Estimable ✓` ⟺ the vertical is walked and its
  `[EXC]`/
  `INT`/`DF` edges are complete. This is the *same* judgement the sprint-snapshot coverage audit makes
  at slice level ("a story lacking EXC/INT/DF is not build-ready"); INVEST-Estimable is that check at
  the single-story level.

| INVEST | Is a read-out of… | `✓` when |
|---|---|---|
| **Independent** | the map's dependency structure | `depends-on` edges explicit & acyclic; adds a distinct increment (bundled-in-a-slice is `⚠ partial`, not a fail) |
| **Negotiable** | the cardinality rule | AC state outcomes; mechanics live in the registers |
| **Valuable** | "no enabler stories" | the story is a user goal, not a schema/enabler folded into AC |
| **Estimable** | the per-flow vertical | vertical walked — `[EXC]`/`INT`/`DF` edges complete, no open `OH-`/`AP-` |
| **Small** | backbone → task → story decomposition | one user goal at the **leaf** (judge INVEST at the `DS-NNN`, never a backbone activity or task) |
| **Testable** | AC-with-foreign-keys | every AC is a checkable obligation and its `[BR]`/`[EXC]`/`[NOTIF]` resolve |

**Audit outcome** aggregates the six and must agree with the story's slice + the snapshot coverage
audit: `ready` (all ✓, vertical walked) · `partial` (Independent/Small `⚠` but shippable in its
slice) · `blocked` (Estimable or Testable fails — a vertical or a decision is open).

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

Downstream modes and the registers enrich AC by appending bullets with an inline source tag at the
end of the bullet. Each tag is a **reference, not a copy** — the referenced text lives only in its
owning file.

| Tag | Resolves to | Owner |
|---|---|---|
| `[BR-NN]` | business rule in `requirements/process-flows/business-rules-register.md` | `design-process-flows` |
| `[EXC-NN]` | exception's user-visible outcome in `requirements/process-flows/exception-register.md` (mechanics stay there) | `design-process-flows` |
| `[NOTIF-NNN]` | notification in `requirements/ia/notifications.md` | `design-ia` |
| `[STATE]` / `[BEHAVIOR]` | interaction state / behavioural spec | Design (interaction) |
| `[A11Y]` | accessibility pattern in `design/accessibility/` | Design (accessibility) |
| `[SPEC]` | gap surfaced during spec synthesis | Design (canvas → spec) |

**Cardinality (the one rule that keeps the story spine tech-agnostic):** an **exception → an AC**
(`[EXC-NN]`); an **integration → a `depends-on` edge** (`[INT-NN]`), never AC; a
**data-flow → a `moves-data` edge** (`[DF-NN]`), never AC. Only exceptions and rules land as AC;
integrations and
data-flows are edges the snapshot closure walks.

Example AC bullets:
- `The user receives confirmation [NOTIF-012] [[NOTIF-012]] once submission completes`
- `Submission is rejected when the account balance is below the threshold [BR-07] [[BR-07]]`
- `When the item is no longer available → inform the user and offer another [EXC-01] [[EXC-01]]`

## Outputs

| File | What it contains |
|---|---|
| `requirements/stories/<DS-NNN>.md` | **SSOT per story** — statement, AC (with `[BR-NN]`/`[EXC-NN]` FKs), edges (`depends-on`/`moves-data`/`renders-on`), INVEST audit, provenance |
| `requirements/stories/story-map.md` | **Index/inventory** — backbone, task decomposition, one row per story (ID, title, epic, slice, status, link) |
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
- **The per-story file `<DS-NNN>.md` is the SSOT for that story** (statement, AC, edges, INVEST
  audit, provenance); **`story-map.md` is the index/inventory** — one row per story, no duplicated
  detail. Edit the story file directly; keep the index row in step.
- **Every story carries an INVEST audit** — the required quality gate; a story failing Estimable or
  Testable is flagged as not build-ready (with a recommended split/blocker), not passed through.
- **Per-story status can differ within one flow** — status is a per-story judgement; two stories in
  one JTBD may be `ready` and `blocked` respectively.
- **`[BR-NN]`/`[EXC-NN]`/`[NOTIF-NNN]` are foreign keys, not copies.** Reference by ID; the text
  lives only in its owning file. Integrations (`[INT-NN]`) and data-flows (`[DF-NN]`) are
  **edges, not AC**.
- **Retire, don't delete** — a superseded story keeps its ID with a `retired — see DS-NNN` note on
  its index row and in its file heading.
- **A change to a story Design has built on is an `action` handoff to Design.** Cite the stale
  `SPEC`/`SCR`; a new story nothing uses yet needs none. See [Cross-role handoffs](#cross-role-handoffs).
- Apply the **ClawVault `[[wikilink]]` overlay** to every
  `DS-NNN`/`BR-NN`/`EXC-NN`/`INT-NN`/`DF-NN`/`SCR-NNN`/`PER-NNN`/`NOTIF-NNN` mention.

## Cross-role handoffs

Design builds on stories twice: a spec cites them, and a composed Figma frame renders them. A changed
story leaves both reading as current when they are not, so the change needs a ticket.

**Definition → Design (`action`).** File an `action` handoff to Design when you change a story that
Design has already built on. A story has been built on when either holds:

- a spec cites it, which `grep -rl '<DS-NNN>' product-context/specs/` shows; or
- a screen it `renders-on` has a frame, meaning its `screen-inventory.md` row has `figma-readiness`
  past `not-started`.

A change is one that alters meaning: a new, changed or struck acceptance criterion, a changed edge, or
a retirement. A wording fix or a wikilink overlay is not.

File it as you make the change, with `scripts/handoff file --to design`. Cite in `--ref` the
`SPEC-<area>-<n>` or `SCR-NNN` that is now stale, plus the `DS-NNN` you changed. `--what` states what
changed and what it makes wrong in the spec or frame.

Do not file for a new story that no spec or frame uses yet. The graph and the readiness gate surface it
to Design unprompted. This is the base deciding rule
([`base/process/01-handoff.md`](../../base/process/01-handoff.md)): file when the other role's existing
work becomes wrong, and not when the graph would surface the change anyway.

**Design → Definition, the receiving side.** Design files an `action` handoff when a spec or a composed
screen needs a requirement the registers lack, and states the interim design choice it made. Author the
missing row, confirm or overturn that choice in the row, then close the ticket with
`--resolved-by <new ID>`.

## The aggregated requirements view (no BRD)

There is **no generated BRD spreadsheet**. The per-story files are the aggregated, UI-agnostic
requirements view for stories and acceptance criteria — read directly, never rendered into a
spreadsheet; `story-map.md` indexes them. The IA files (`rbac.md`, `notifications.md`,
`data-dictionary.md`, `integration-register.md`, `data-flows.md`) and the business-rules and
exception registers complete that view alongside them. A
**sprint spec is a frozen transitive closure over the foreign-key graph from a release slice** — a
Design/synthesis concern, not authored
here; Definition's job is to keep every story file's FK edges complete so that closure can be walked.

## Feeds into

- **[Information Architecture](06-ia.md)** — stories define what each screen must support
- Design (interaction) — stories define what interactions each screen needs
- Design (canvas → `SPEC-<area>-<n>`) — each screen spec lists the stories it serves

Downstream of Definition, these stories are requirements that Design's specs cite. Keep the chain
**research → requirement → spec → code** walkable backward.
