---
name: design-ia
description: >
  Defines the information architecture: screen inventory (SCR-NNN), sitemap, navigation, role
  permissions, data dictionary, notifications, the integration register (INT-NN) and data flows
  (DF-NN). Also authors screen, integration and data-flow requirement candidates (RC-NNN).
  Triggers on: "information architecture", "screen inventory", "sitemap", "integration register",
  "data flows", "RBAC".
---

# Information Architecture — the floor plan

> **Definition role.** Writes `requirements/ia/`. Run **Before you write** and **Close out** from
> `harnesses/definition/skills/_definition-steps.md`. Each artefact's entry format is in
> [`ia-artefacts.md`](ia-artefacts.md); read the section for the one you are writing. Why IA sits
> here: chapter [`06-ia.md`](../../process/06-ia.md).

IA is where abstract needs become concrete structure: which screens exist, how people move between
them, who may do what, how content is arranged, and which systems and data the product depends on.
It is the first Definition mode where technology may appear, on purpose. Ask of every screen: why
does it exist, and which personas need it for which stories?

## Hard rules

- **Every screen traces to at least one story or task flow.** No orphan screens.
- **`Stories served` is mandatory** on every screen-inventory entry. It is the story-to-screen
  junction the graph and Design's specs read.
- **Screen names are canonical.** Figma pages, specs and component names reuse them; choose
  carefully.
- **Permissions live in `rbac.md` only.** Navigation shows per-entry role visibility derived from
  it and accounts for every role.
- **The requirement is agnostic; the binding is not.** An `INT-NN` entry stays agnostic, and its
  `Binds to` line points into Design's architecture family at
  `architecture/<concern>.md §INT-NN`, which names the concrete provider. Cite it by `§INT-NN`,
  never by position: those files grow, and `§2` would dangle on the first insertion.
- **Integrations and data-flows are edges, never acceptance criteria.** A story `depends-on` an
  `INT-NN` and `moves-data` a `DF-NN`. Exceptions are the case that does become an AC, and
  `design-process-flows` owns them.
- **One shared register of each kind.** New `INT-NN` and `DF-NN` rows are appended, never forked.
- **`figma-readiness` on a screen row is Design's to set**; everything else on the row is yours.

## Inputs (read-only)

`requirements/journeys/task-flows/*` (which screens are needed), `requirements/stories/*` (what each
screen supports, and the `depends-on` and `moves-data` edges that point at your registers),
`requirements/process-flows/business-rules-register.md` (rule outcomes define content and
triggers), `exception-register.md` (`integration`-kind exceptions name the `INT-NN` failure modes),
`research/user-models/personas/*` (roles may navigate differently).

## Workflow

Run the steps the change needs, in this order:

1. **Screen inventory** (`screen-inventory.md`): every distinct screen or view from the task flows
   and the story map, with its content hierarchy.
2. **Sitemap** (`sitemap.md`) from the full-screen entries.
3. **Navigation model** (`navigation-model.md`): global and local navigation, entry points.
4. **RBAC matrix** (`rbac.md`).
5. **Data dictionary** (`data-dictionary.md`): every field on any screen, normalised.
6. **Notification catalog** (`notifications.md`): every message the product sends.
7. **Integration register** (`integration-register.md`): every boundary the front end depends on.
8. **Data flows** (`data-flows.md`): lifecycles and the CRUD × role matrix.

*Done when* every screen traces to a story or task flow and has `Stories served`, every `INT-NN`
and `DF-NN` has its `Depended on by` or read/mutated-by back-links, and
`scripts/graph-compile --check` reports no dangling references in `requirements/ia/`.

## Content evicted from the architecture family

`design-architecture` sends a `--to definition` handoff when it finds integration, data-flow or
field content recorded in `specs/architecture/` that belongs in your registers. Register it as
`INT-NN`, `DF-NN` or `FLD-` rows, keep the wording agnostic, leave the concrete provider on the
`Binds to` line, and close the handoff when the rows land.

A screen, field or notification change that Design has built on needs an `action` handoff (see the
shared steps). Pass `--to design` explicitly: an `SCR` ref on its own routes to Definition.
