# Journeys

> **Definition role** | Mode: `design-journeys`
>
> Everything the Definition role produces is **technology- and UI-agnostic**. No screen names,
> no button labels, no UI patterns. Describe what users do and experience, not how the interface
> works. Write-scope is `product-context/requirements/` only.

## Why this matters

Journeys reveal the complete human experience — not just the moments inside the product, but the
full arc of how a person moves through a process. Without journey maps, designers optimise
individual screens without understanding the transitions between them, the emotional arc of the
experience, or the cross-system handoffs where context is lost.

## The mental model

You are a documentary filmmaker following one person through their entire experience with a
process. You record everything: what they do, what they think, how they feel, where they get
stuck, where they hand off to someone else. You never suggest what they should click — you observe
the experience as it unfolds.

The critical lens is **technology- and UI-agnostic**. "Provides the required information", not
"fills in the form". "Reviews the current status", not "sees the dashboard". This forces you to
understand the user's goal before jumping to a solution.

This mode owns **three of the four shapes** — journey map (whole arc, person's view), service
blueprint (whole arc, system's view), and task flow (one activity, person's view). The fourth, the
**process flow**, belongs to [`design-process-flows`](04-process-flows.md): it is the task flow's
logical twin, and every decision branch, rule, and failure behaviour lives there — not here. See
[00-overview](00-overview.md), *The four shapes*.

## Agnostic language rules

| Instead of… | Write… |
|---|---|
| "clicks the button" | "initiates the action" |
| "sees the dashboard" | "reviews the current status" |
| "fills in the form" | "provides the required information" |
| "navigates to the page" | "moves to the next activity" |
| "the system displays" | "the information becomes available" |
| "dropdown menu" | "selects from available options" |
| "modal dialog" | "is prompted for confirmation" |

## Inputs (read-only, under `product-context/`)

- `research/user-models/personas/*` — journeys are persona-specific
- `research/user-models/jtbd.md` — the jobs a journey serves.
  **A journey serves several jobs and a job recurs across journeys — the relationship is many-to-many, never 1:1.** Each job's *emotional*
  dimension belongs in the stage emotional arc; this is its only route into requirements
  ([00-overview](00-overview.md), *Routing a job*)
- `research/user-models/behavioral-archetypes.md` — annotate where archetype-specific experience diverges
- `research/design-brief.md` — scope boundaries
- `research/value-framework.md` — vision, drivers, value levers (the alignment anchor)

## Alignment & staleness

**On entry:** if `research/value-framework.md` exists, verify each journey traces to a vision
element, driver, or value lever; flag any output whose purpose is unclear. Then run
`scripts/sync-status`. If upstream personas or models changed since the last run, report what
changed and classify severity (additive / corrective / structural), and ask: re-process with new
data, or proceed? If re-processing, update **incrementally** — revise affected journeys and task
flows, don't rebuild from scratch.

**On completion:** stamp or bump the `<!-- artifact: … -->` provenance header on every changed
file, run `scripts/sync-traceability` to confirm the research → requirement links resolve, and
report which downstream Definition modes (stories, IA) are now potentially stale.

## Process

**0. Align and check staleness.** As above. On a first run, note which upstream artefacts are
present and which are absent.

**1. Identify journeys.** From personas and any upstream workflow descriptions, identify distinct
end-to-end journeys. A journey has a clear trigger, a clear outcome, follows one persona, and may
cross system boundaries.

**2. Map each journey.** For each journey, map stages sequentially. Each stage captures: the user's
goal in that stage, their actions (agnostic), their thoughts, their emotional state (frustrated
through confident), pain points, opportunities, and handoffs to other people or systems.

**3. Build a service blueprint.** Show the full system behind the experience across five lanes:
user actions (frontstage), what the service presents (still agnostic), backstage processes (data
processing, message routing), support processes (infrastructure, third parties), and physical
evidence (documents, notifications).

**4. Decompose into task flows.** Break journeys into granular task flows — one per discrete user
activity. Each flow has a trigger, success criteria, and the step-by-step **happy path** with
outcomes. Where the path forks or can fail, **name the point and stop**: record which step, and
whether it is a decision or a failure. `design-process-flows` enumerates the branches and registers
them as `BR-NN` / `EXC-NN`. A branch enumerated here is invisible to those registers and to every
downstream gate.

## Outputs

| File | What it contains |
|---|---|
| `requirements/journeys/<journey-slug>-journey.md` | One per primary journey (minimum 2) |
| `requirements/service-blueprints/<process-slug>-blueprint.md` | Full service blueprint (at least one) |
| `requirements/journeys/task-flows/<task-slug>.md` | One per discrete user task (minimum 4) |

Every file opens with a provenance header
(`<!-- artifact: … | mode: design-journeys | updated: … | evidence: …@vN -->`).

## Rules

- **TECH- AND UI-AGNOSTIC** is the most important rule. Zero references to screens, buttons, forms,
  modals, or any UI element.
- Every pain point is grounded in persona context, not assumed; an ungrounded pain point is a gap
  to flag, not an assumption to record.
- Error and edge-case paths are as important as happy paths — but they are
  **registered, not mapped here**: name the failure point in the task flow and let
  `design-process-flows` model the
  behaviour as `EXC-NN`.
- Cross-system handoffs are critical moments — always note what information transfers and what
  context is lost.
- Apply the **ClawVault `[[wikilink]]` overlay**: every stable-ID mention (`PER-NNN`, later
  `DS-NNN`/`BR-NN`) also appears adjacent as `[[ID]]`. The plain ID is the foreign key for the sync
  scripts; the wikilink is the edge `scripts/clawvault-index` indexes. Additive, never a
  replacement.

## Feeds into

- **[Process Flows](04-process-flows.md)** — journeys provide the happy-path spine for the logic layer
- **[User Stories](05-stories.md)** — journeys provide the raw material for stories
- **[Information Architecture](06-ia.md)** — task flows reveal what screens are needed

Downstream of Definition, these journeys are requirements that Design's `SPEC-<area>-<n>` specs
cite. The chain **research → requirement → spec → code** must stay walkable backward.
