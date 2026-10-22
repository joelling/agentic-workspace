---
name: design-journeys
description: >
  Maps how a person experiences a process, before any screen exists: journey maps, service
  blueprints and task flows, all in technology- and UI-agnostic language, with pain points,
  emotions and handoffs. Use when the experience must be understood first. Triggers on: "user
  journey", "journey map", "service blueprint", "task flow", "map the experience".
---

# Journey Mapping — the experience, before any structure

> **Definition role.** Writes `requirements/journeys/`, `requirements/journeys/task-flows/` and
> `requirements/service-blueprints/`. Run **Before you write** and **Close out** from
> `harnesses/definition/skills/_definition-steps.md`, which also holds the agnostic-language table
> this mode depends on. Why this mode exists: chapter
> [`03-journeys.md`](../../process/03-journeys.md).

## Hard rules

- **Agnostic language, always.** Describe what the person does and experiences, never an
  interface: "provides the required information", not "fills in the form".
- **You own three of the four shapes:** the journey map (person's view, whole arc), the service
  blueprint (system's view, whole arc) and the task flow (person's view, one activity). The
  process flow (system's view, one activity) is `design-process-flows`'.
- **Point at forks and failures; never enumerate them.** A task flow names the step where a
  decision or failure happens and stops. A branch written out here is invisible to the rule and
  exception registers and to every gate downstream.
- **Ground every pain point** in persona or study evidence. An ungrounded pain point is a gap to
  flag.
- **Record cross-system handoffs:** what context transfers and what is lost. Those are the
  moments journeys exist to find.

## Inputs (read-only)

- `research/user-models/personas/*` — journeys are persona-specific.
- `research/user-models/jtbd.md` — the jobs a journey serves. Jobs and journeys are many-to-many.
  Each served job's emotional dimension goes into the stages' **Feels** line, its only route into
  requirements.
- `research/user-models/behavioral-archetypes.md` — note where an archetype's experience diverges.
- `research/design-brief.md` for scope, and `research/value-framework.md` for the alignment check.

## Workflow

1. **Identify journeys.** From personas and any upstream workflow descriptions, list the distinct
   end-to-end journeys. Each follows one persona through one goal, from a clear trigger to a
   clear outcome, and may cross system boundaries. Confirm the list before mapping.
2. **Map each journey** at `requirements/journeys/<journey-slug>-journey.md`, from
   [`templates/journey.md`](templates/journey.md): stage by stage, goal, actions, thoughts,
   feelings, pain points, opportunities, handoffs.
3. **Blueprint the service** behind at least one journey at
   `requirements/service-blueprints/<process-slug>-blueprint.md`, from
   [`templates/service-blueprint.md`](templates/service-blueprint.md): five lanes, frontstage to
   physical evidence.
4. **Decompose into task flows**, one per discrete activity, at
   `requirements/journeys/task-flows/<task-slug>.md`, from
   [`templates/task-flow.md`](templates/task-flow.md): the happy path, then pointers to forks and
   failures.

*Done when* there are at least two journey maps, at least one blueprint and at least four task
flows (fewer only where the product genuinely has fewer), every one agnostic and citing the persona
or research it comes from.
