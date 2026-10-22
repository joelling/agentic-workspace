# User stories

> **Definition role** | Skill: [`design-stories`](../skills/design-stories/SKILL.md) | Write-scope: `product-context/requirements/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps all Definition modes share live in
the role brain, [`CLAUDE.md`](../CLAUDE.md), which every Definition session loads.

## Why this matters

Stories translate the observed human experience (journeys) into a structured backlog that answers:
what do we build, in what order, and what's the minimum viable slice? Without story mapping, teams
either build everything at once or pick features arbitrarily. The story map makes prioritisation
visible and forces the team to define "done" at each increment.

## Why INVEST is read off the map

Teams that run INVEST as a separate checklist fail walking-skeleton stories as "not independent",
although the map creates that ordering on purpose. Reading each letter as a rule the map already
imposes removes the conflict: Independent means explicit, acyclic dependencies, and Estimable means
the story's per-flow vertical has been walked, the same judgement the sprint snapshot makes for a
whole slice.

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

