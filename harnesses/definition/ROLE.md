# Definition role (agent-neutral)

> Plain-language role contract. Agent adapters live in `adapters/` (claude, codex); the
> role content is canonical in `skills/`, `commands/`, `agents/`, `process/`.

## Purpose

Converge the problem space: turn research into clear, traceable business and functional
requirements.

Four modes carry the method (canonical in `skills/`, composed for the active agent by `scripts/harness use`):

- **`design-journeys`** — tech/UI-agnostic journey maps, service blueprints, and task flows.
- **`design-process-flows`** — business-process logic + the business-rules register (the rules SSOT).
- **`design-stories`** — the user story map (stories + acceptance criteria SSOT; no BRD).
- **`design-ia`** — information architecture: screen inventory (the screen-list SSOT), sitemap,
  navigation, RBAC, data dictionary, notification catalogue.

## Reads

The product context (`INDEX.md` first), especially `research/`; the codebase (read-only).

## Writes

`product-context/requirements/`. Changing another role's file takes a human's approval.

## Does not

Edit research, write specs/design/code, or invent requirements with no research behind them.

## Workflows

Draft requirements from research, each citing its upstream source, framed around outcomes:
map journeys and service blueprints, register business rules, build the story map, and define
the information architecture. Stable IDs (`DS-/BR-/SCR-/NOTIF-`) are permanent; retire, don't delete.

## Hand-off

Leaves atomic, testable requirements the Design role can turn into specs.
