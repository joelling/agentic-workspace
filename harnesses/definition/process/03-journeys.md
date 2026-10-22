# Journeys

> **Definition role** | Skill: [`design-journeys`](../skills/design-journeys/SKILL.md) | Write-scope: `product-context/requirements/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps all Definition modes share live in
the role brain, [`CLAUDE.md`](../CLAUDE.md), which every Definition session loads.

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

## Why forks are pointers, not branches

A task flow that enumerates its own branches looks complete, but those branches never reach the
business-rules or exception registers, so no story cites them, no gate counts them, and the graph
cannot see them. Naming the fork and stopping hands it to the one mode that registers it.

## Feeds into

- **[Process Flows](04-process-flows.md)** — journeys provide the happy-path spine for the logic layer
- **[User Stories](05-stories.md)** — journeys provide the raw material for stories
- **[Information Architecture](06-ia.md)** — task flows reveal what screens are needed

Downstream of Definition, these journeys are requirements that Design's `SPEC-<area>-<n>` specs
cite. The chain **research → requirement → spec → code** must stay walkable backward.

