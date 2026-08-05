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

> **Definition role · write-scope `product-context/requirements/**` only.** Journeys derive from
> research; they are *not* research and never write back to `research/`. If the grounding you
> need does not exist upstream, flag the gap — do not invent it.

## Purpose

Map the complete human experience of each user through their workflow. Journeys describe stages,
actions, thoughts, feelings, pain points, and opportunities — **never screens, buttons, or UI
patterns**. This mode is deliberately technology-agnostic to stop premature solution design.

## The mental model

You are a documentary filmmaker following one person through their entire experience with a
process. You record everything: what they do, what they think, how they feel, where they get
stuck, where they hand off to someone else. You never suggest what they should click — you
observe the experience as it unfolds.

The critical lens is **technology- and UI-agnostic**: "provides the required information", not
"fills in the form"; "reviews the current status", not "sees the dashboard". This forces you to
understand the user's goal before reaching for a solution.

You own **three of the four Definition shapes** — journey map, service blueprint, task flow. The
fourth, the **process flow**, is `design-process-flows`': it is the task flow's logical twin, and
every decision branch, rule, and failure behaviour lives there, not here.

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

All inputs are read-only and live under `product-context/`:

- `research/user-models/personas/*` — journeys are persona-specific
- `research/user-models/jtbd.md` — the jobs a journey serves. **Many-to-many, never 1:1.** Carry each
  job's *emotional* dimension into the stage emotional arc — this is its only route into requirements
- `research/user-models/behavioral-archetypes.md` — annotate where archetype-specific experience diverges
- `research/design-brief.md` — scope boundaries
- `research/value-framework.md` — vision, drivers, value levers (the alignment anchor below)

If a soft input is absent, note it and proceed; richer inputs make a richer journey.

## Step 0 — alignment & staleness

1. **Value alignment.** If `research/value-framework.md` exists, verify each journey traces to a
   vision element, driver, or value lever there. If an output can't connect to a documented user
   need or lever, question whether it belongs. No framework yet → proceed, but flag outputs whose
   purpose is unclear.
2. **Staleness sweep.** Run `scripts/sync-status` (provenance/version sweep over
   `product-context`). If upstream personas or models changed since the last run, report the
   change class (additive / corrective / structural) and ask: re-process the delta, or proceed?
   When re-processing, update **incrementally** — revise affected journeys, don't rebuild.

## Workflow

### Step 1 — Identify journeys

From personas and any upstream workflow descriptions, identify distinct end-to-end journeys. A
journey has a clear trigger (what starts it), a clear outcome (what success looks like), follows
**one** persona through **one** goal, and may cross system boundaries.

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

Create at `product-context/requirements/service-blueprints/<process-slug>-blueprint.md` (provenance
header first). Show the full system behind the experience across five lanes — still agnostic
("the information is provided", not "the screen shows"):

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

Decompose journeys into granular task flows, one per discrete activity, at
`product-context/requirements/journeys/task-flows/<task-slug>.md` (provenance header first):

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

Create parent dirs on first write. **Never write outside `product-context/requirements/`** — if a
finding belongs in `research/`, it is a gap to hand back to Discovery, not a file you write.

## Step 5 — close out

1. Stamp/refresh the `<!-- artifact: … -->` provenance header on every changed file (bump the
   `updated:` date; extend `evidence:` with any new upstream versions consumed).
2. Run `scripts/sync-traceability` to confirm the **research → requirement** links resolve, then
   report which downstream Definition modes (stories, ia) are now potentially stale.
3. Apply the ClawVault `[[wikilink]]` overlay (see Rules) and let `scripts/clawvault-index` pick
   up the new nodes.

## Output checklist

- [ ] `requirements/journeys/<journey-slug>-journey.md` — one per primary journey (min 2)
- [ ] `requirements/service-blueprints/<process-slug>-blueprint.md` — at least one
- [ ] `requirements/journeys/task-flows/<task-slug>.md` — one per discrete task (min 4)
- [ ] Every artefact is tech/UI-agnostic — no screen names, no button labels, no UI patterns
- [ ] Every artefact cites the persona/research it derives from; gaps flagged, not invented

## Rules

- **TECH- AND UI-AGNOSTIC** — the most important rule. Zero references to screens, buttons,
  forms, modals, or any UI element. Describe what the user does and experiences, not how an
  interface works.
- **Every decision traces back** to a persona or a documented user need; an ungrounded pain point
  is a gap to flag, not an assumption to record.
- Journeys follow user-story-mapping method — organised by user activities (horizontal backbone)
  and priority (vertical).
- Error and edge-case paths matter as much as happy paths — but they are **registered, not mapped
  here**: name the failure point, and `design-process-flows` models it as `EXC-NN`. A branch
  enumerated in a task flow never reaches the registers.
- Cross-system handoffs are critical moments — always note what information transfers and what
  context is lost.
- Service blueprints show how user-visible actions relate to backstage processes **without
  prescribing implementation**.
- **ClawVault overlay** — every stable-ID mention (`PER-NNN`, and later `DS-NNN`/`BR-NN`) in any
  `product-context/**/*.md` also appears adjacent as `[[ID]]`. The plain ID is the foreign key for
  `scripts/sync-traceability`; the wikilink is the traversable edge `scripts/clawvault-index`
  indexes. Additive, never a replacement.
- **Traceability chain** — these journeys are upstream of Design's `SPEC-<area>-<n>` specs: a spec
  cites the requirement, the requirement (this journey) cites the research. Keep the chain
  walkable backward.
