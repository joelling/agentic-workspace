---
name: design-journeys
description: >
  Maps end-to-end user journeys, service blueprints, and task flows using user-story-mapping
  method. Every output is technology- and UI-agnostic — it describes the human experience, not
  screens or buttons. Use this to understand how a user, customer, citizen, patient, or clinician
  moves through a process, where they feel pain, and where the opportunities are, before any
  screen is designed. Creates into product-context/requirements/journeys/ and
  requirements/service-blueprints/. Triggers on: "user journey", "journey map", "service
  blueprint", "task flow", "user flow", "map the experience", "end to end flow", "touchpoints",
  or when the experience must be understood before structure is committed.
  Upstream: research/user-models (Discovery). Downstream: feeds design-process-flows (logic
  layer), design-stories, design-ia.
---

# Journey Mapping — user-story-mapping method (tech/UI-agnostic)

> This mode belongs to the Definition role. Its write-scope is `product-context/requirements/**`
> and nothing else. Journeys derive from research. They are *not* research, and they never write
> back to `research/`. If the grounding you need does not exist upstream, flag the gap. Do not
> invent it.

## Purpose

Map the complete human experience of each user through their workflow. A journey describes
stages, actions, thoughts, feelings, pain points, and opportunities. It never describes screens,
buttons, or UI patterns. This mode is deliberately technology-agnostic, and that is what stops
premature solution design.

## The mental model

You are a documentary filmmaker following one person through their entire experience with a
process. You record everything: what they do, what they think, how they feel, where they get
stuck, where they hand off to someone else. You never suggest what they should click. You observe
the experience as it unfolds.

The critical lens is **technology- and UI-agnostic**: "provides the required information", not
"fills in the form"; "reviews the current status", not "sees the dashboard". This forces you to
understand the user's goal before reaching for a solution.

You own three of the four shapes. **The four shapes** are the flow-shaped artefacts the
Definition role produces. They are told apart on two axes: whose viewpoint the artefact takes,
and how much of the arc it spans.

| Shape | Viewpoint | Span | Mode |
|---|---|---|---|
| Journey map | Person's | Whole arc | this one |
| Service blueprint | System's | Whole arc | this one |
| Task flow | Person's | One activity | this one |
| Process flow | System's | One activity | `design-process-flows` |

The fourth shape, the process flow, is the task flow's logical twin. Every decision branch, rule,
and failure behaviour lives there, not here.

## Agnostic language rules — non-negotiable

| Instead of… | Write… |
|---|---|
| "clicks the button" | "initiates the action" |
| "sees the dashboard" | "reviews the current status" |
| "fills in the form" | "provides the required information" |
| "navigates to the page" | "moves to the next activity" |
| "the system displays" | "the information becomes available" |
| "dropdown menu" | "selects from available options" |
| "modal dialog" | "is prompted for confirmation" |

## Dependency check (soft — warn, don't block)

These dependencies are soft. A soft dependency warns when it is missing; it does not block the
work. All inputs are read-only and live under `product-context/`:

- `research/user-models/personas/*` — journeys are persona-specific
- `research/user-models/jtbd.md` — the jobs a journey serves. One journey serves several jobs, and
  one job recurs across journeys, so the relationship is many-to-many and never 1:1. Carry each
  job's *emotional* dimension into the stage emotional arc. That arc is the only route by which
  the emotional dimension reaches requirements.
- `research/user-models/behavioral-archetypes.md` — annotate where archetype-specific experience diverges
- `research/design-brief.md` — scope boundaries
- `research/value-framework.md` — vision, drivers, value levers. This file is the anchor for the
  value-alignment check in Step 0 below.

If a soft input is absent, note it and proceed. Richer inputs make a richer journey.

## Step 0 — alignment & staleness

1. **Value alignment.** If `research/value-framework.md` exists, verify that each journey traces
   to a vision element, a driver, or a value lever recorded there. If an output cannot connect to
   a documented user need or lever, question whether it belongs. Where no framework exists yet,
   proceed, but flag any output whose purpose is unclear.
2. **Staleness sweep.** Run `scripts/sync-status`, which sweeps `product-context` for provenance
   and version drift. If upstream personas or models changed since the last run, report the change
   class as additive, corrective, or structural. Then ask whether to re-process the delta or to
   proceed. When re-processing, update incrementally: revise the journeys the change affects
   rather than rebuilding them.

## Workflow

### Step 1 — Identify journeys

From personas and any upstream workflow descriptions, identify distinct end-to-end journeys. A
journey has a clear trigger, which is what starts it, and a clear outcome, which is what success
looks like. It follows **one** persona through **one** goal, and it may cross system boundaries.

### Step 2 — Map each journey

Create one file per journey at `product-context/requirements/journeys/<journey-slug>-journey.md`,
opening with a provenance header:

```markdown
<!-- artifact: product-context/requirements/journeys/<journey-slug>-journey.md | mode: design-journeys | updated: <YYYY-MM-DD> | evidence: research/user-models/personas/<persona>.md@vN -->

## Journey: <Journey Name>
**Persona:** <Name> [[PER-NNN]]
**Trigger:** <What starts this journey>
**Desired outcome:** <What success looks like>

### Stages

#### Stage 1: <Stage Name>
- **Goal:** <What the user is trying to accomplish in this stage>
- **Actions:** <What they do — agnostic>
- **Thinks:** <Internal thoughts>
- **Feels:** <Emotional state on a spectrum: frustrated ↔ confident>
- **Pain points:** <What makes this hard>
- **Opportunities:** <How this could be better>
- **Handoffs:** <Another person or system involved? What context transfers, what is lost?>

#### Stage 2: <Stage Name>
…

### Journey summary
| Metric | Value |
|---|---|
| Total stages | N |
| Critical pain points | <list> |
| Highest-value opportunities | <list> |
| Cross-system handoffs | <list> |
```

### Step 3 — Service blueprint

Create the blueprint at
`product-context/requirements/service-blueprints/<process-slug>-blueprint.md`, provenance header
first. Show the full system behind the experience across five lanes. The language stays agnostic
in the blueprint too: write "the information is provided", not "the screen shows".

```markdown
## Service Blueprint — <Process Name>

### Lanes
1. **User actions (frontstage)** — what the user does, visible to them
2. **Frontstage interactions** — what the service presents (agnostic)
3. **Backstage processes** — behind the scenes: data processing, message routing, integrations
4. **Support processes** — infrastructure, third parties, manual processes
5. **Physical evidence** — tangible artefacts: documents, notifications, reports

### Sequence
| Step | User action | Frontstage | Backstage | Support | Evidence |
|---|---|---|---|---|---|
```

### Step 4 — Task flows

Decompose journeys into granular task flows, one per discrete activity. Create each at
`product-context/requirements/journeys/task-flows/<task-slug>.md`, provenance header first:

```markdown
## Task Flow: <Task Name>
**Persona:** <Name> [[PER-NNN]]
**Parent journey:** <Journey name, stage>
**Trigger:** <What initiates this task>
**Success criteria:** <How the user knows they're done>

### Flow (happy path)
1. <Action> → <Outcome>
2. <Action> → <Outcome>
3. <Action> → <Outcome>

### Fork & failure points — pointers only
Name where the path forks or can fail, then stop. `design-process-flows` enumerates the branches
and registers them (`BR-NN` rules, `EXC-NN` behaviour).

| Step | Kind | What is unresolved here |
|---|---|---|
| 2 | decision | <the choice faced — not its options> |
| 3 | failure | <what can go wrong — not the recovery> |
```

## Routing gate (where each output lands)

| Output | Create-path (inside Definition write-scope) |
|---|---|
| Per-journey map | `requirements/journeys/<journey-slug>-journey.md` |
| Service blueprint | `requirements/service-blueprints/<process-slug>-blueprint.md` |
| Task flow | `requirements/journeys/task-flows/<task-slug>.md` |

Create parent dirs on first write. Never write outside `product-context/requirements/`. If a
finding belongs in `research/`, it is a gap to hand back to Discovery, not a file you write.

## Step 5 — close out

1. Stamp or refresh the `<!-- artifact: … -->` provenance header on every changed file. Bump the
   `updated:` date, and extend `evidence:` with any new upstream versions consumed.
2. Run `scripts/sync-traceability` to confirm the **research → requirement** links resolve. Then
   report which downstream Definition modes, meaning stories and ia, are now potentially stale.
3. Apply the ClawVault `[[wikilink]]` overlay, described under Rules below, and let
   `scripts/clawvault-index` pick up the new nodes.

## Output checklist

- [ ] `requirements/journeys/<journey-slug>-journey.md` — one per primary journey (min 2)
- [ ] `requirements/service-blueprints/<process-slug>-blueprint.md` — at least one
- [ ] `requirements/journeys/task-flows/<task-slug>.md` — one per discrete task (min 4)
- [ ] Every artefact is tech/UI-agnostic — no screen names, no button labels, no UI patterns
- [ ] Every artefact cites the persona/research it derives from; gaps flagged, not invented

## Rules

- **TECH- AND UI-AGNOSTIC** is the most important rule. Make zero references to screens, buttons,
  forms, modals, or any UI element. Describe what the user does and experiences, not how an
  interface works.
- Every decision traces back to a persona or to a documented user need. An ungrounded pain point
  is a gap to flag, not an assumption to record.
- Journeys follow user-story-mapping method. They are organised by user activities along a
  horizontal backbone, and by priority down the vertical.
- Error and edge-case paths matter as much as happy paths, but this mode registers them rather
  than mapping them. Name the failure point here, and `design-process-flows` models it as
  `EXC-NN`. A branch enumerated in a task flow never reaches the registers.
- Cross-system handoffs are critical moments. Always note what information transfers, and what
  context is lost.
- Service blueprints show how user-visible actions relate to backstage processes, without
  prescribing implementation.
- Apply the **ClawVault overlay**. Every stable-ID mention (`PER-NNN`, and later
  `DS-NNN`/`BR-NN`) in any `product-context/**/*.md` also appears adjacent as `[[ID]]`. The plain
  ID is the foreign key for `scripts/sync-traceability`. The wikilink is the traversable edge
  `scripts/clawvault-index` indexes. The overlay is additive, never a replacement.
- Keep the **traceability chain** walkable backward. These journeys are upstream of Design's
  `SPEC-<area>-<n>` specs: a spec cites the requirement, and the requirement, which is this
  journey, cites the research.
