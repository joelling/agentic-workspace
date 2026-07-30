---
name: design-ia
description: >
  Defines the information architecture — screen inventory, sitemap, navigation model, role-based
  access, content hierarchy, data dictionary, notification catalog, and the integration register
  (INT-NN) + data-flows (DF-NN). This is the structural bridge from agentic upstream thinking to
  downstream specs and Figma execution; it is the first Definition mode where technology decisions
  intentionally begin to appear. Creates into product-context/requirements/ia/. Triggers on:
  "information architecture", "sitemap", "navigation", "IA", "screen inventory", "content
  hierarchy", "page structure", "taxonomy", "route structure", "nav model", "RBAC", "data
  dictionary", "notifications", "integration register", "system dependencies", "external
  dependencies", "data flows", "data lifecycle", "CRUD matrix", or when determining what screens
  the product needs, how they connect, what systems they depend on, and how data moves. Upstream:
  design-journeys, design-process-flows (exception paths requiring user action become screens; the
  exception register's integration failure modes feed INT-NN), design-stories (edges point at
  INT-NN/DF-NN).
---

# Information Architecture — structure & navigation

> **Definition role · write-scope `product-context/requirements/**` only.** IA is where abstract
> user needs become concrete structure, and the **first place technology decisions appear** —
> intentionally, because IA bridges the agnostic upstream with the concrete downstream.

## Purpose

Define the structural organisation of the product — what screens exist, how they're organised, how
users navigate between them, who can access what, and how content is arranged within each screen.
The IA is the bridge to Design's `SPEC-<area>-<n>` specs and, through them, to Figma: the screen
inventory becomes the page list; the content hierarchy becomes the component checklist.

## The mental model

You are an architect drawing the floor plan before any interior design begins. You decide: how
many rooms, what each room is for, how people move between rooms, and what goes in each room (at a
category level, not furniture level). The key question for every screen: **"Why does this screen
exist, and which personas need it for which stories?"**

## Dependency check (soft — warn, don't block)

Read-only under `product-context/`:

- `requirements/journeys/task-flows/*` — task flows reveal what screens are needed
- `requirements/stories/*` — stories define what each screen must support; their `depends-on`/
  `moves-data` edges point at the `INT-NN`/`DF-NN` this mode registers
- `requirements/process-flows/business-rules-register.md` — rule outcomes define content + triggers
- `requirements/process-flows/exception-register.md` — `integration`-kind exceptions name the
  `INT-NN` failure modes this mode registers
- `research/user-models/personas/*` — different roles may need different navigation

## Workflow

### Step 0 — alignment & staleness

1. **Value alignment.** If `research/value-framework.md` exists, verify each screen/structure traces
   to a documented user need or value lever. Flag anything that can't connect.
2. **Staleness.** Run `scripts/sync-status`. If task flows or stories changed, report the change
   class and ask: re-process the delta, or proceed? Re-process incrementally.

### Step 1 — Screen inventory (canonical screen list)

From task flows and the story map, identify every distinct screen/view. Write one entry per screen
to `product-context/requirements/ia/screen-inventory.md` (provenance header first). This file is the
**authoritative junction table** for story-to-screen mapping — `scripts/sync-traceability` and
Design's specs consume its `Stories served` lines.

> **Shared-write field — `figma-readiness`.** Each screen row also carries a **`figma-readiness`**
> field (+ a Figma frame pointer) — the live SSOT for whether a screen is built in Figma
> (`not-started` → `placeholder` → `partial` → `ready`). It is **shared-write**: Design's
> `design-canvas` readiness handshake sets it, though the rest of the row is yours. `/spec-now` gates
> the next release slice on it (only `ready` passes). Don't hand-maintain a separate Figma-realisation
> table — this field retired it; composition logs are evidence, not readiness.

```markdown
### SCR-004 — <Screen Name>
SCR-004 [[SCR-004]]
**Route / path:** /example/path   (omit for overlays and views that share a parent route)
**Type:** full screen | view | modal | drawer
**Purpose:** one sentence on why this screen exists.
**Primary personas:** <Persona> [[PER-NNN]], <Persona>
**Stories served:** DS-017, DS-021   [[DS-017]] [[DS-021]]
**Entry points:** <how users get here — e.g. "Global nav › Reports", "Action on SCR-002">
**Role restrictions:** <role names> — or "All roles"
```

**Screen-type classification:**

| Type | Definition | Use when |
|---|---|---|
| Full screen | Owns its own route; appears in navigation | The destination warrants a dedicated URL + back-navigation |
| View | A distinct visual state within a screen (tab/sidebar panel); shares the parent route | Content is too coupled to warrant a separate URL |
| Modal | Blocks the underlying screen; requires explicit dismiss | Confirmations, focused tasks, forms not warranting a full page |
| Drawer | Slides in from an edge; underlying screen partly visible | Detail expansion, secondary panels, filter panes |

When in doubt: if the user would expect the browser Back button to return to the previous screen,
it's a full screen; if Back would feel wrong, it's a view or overlay.

### Step 2 — Sitemap

From the full-screen entries, assemble the route/structure tree at
`product-context/requirements/ia/sitemap.md` (provenance header first) — the hierarchy of full
screens and their routes (views/overlays nest under their parent). This is the structure Design
turns into the Figma page list.

### Step 3 — Navigation model

Define how users move between screens. Write to
`product-context/requirements/ia/navigation-model.md` (provenance header first):

```markdown
### Global navigation
| Label | Icon (if any) | Route | Roles visible to | Order |

### Local navigation
| Label | Type (tab / sidebar / breadcrumb) | Parent screen (SCR-NNN) | Roles visible to |

### Entry points
| Entry point | Context provided | Landing screen | What the user expects |
```

The **role-feature matrix is NOT here** — it lives in `rbac.md` (step 4). `navigation-model.md`
keeps only the per-entry "Roles visible to" column and a back-reference to `rbac.md`.

### Step 4 — RBAC matrix

Capture the canonical role-feature access matrix at `product-context/requirements/ia/rbac.md`
(provenance header first). This is the **source of truth for role permissions**;
`navigation-model.md` derives its "Roles visible to" entries from it.

```markdown
| Role | Feature / Capability | Access (read / write / admin / none) | Screen IDs (SCR-NNN) | Notes |
```

### Step 5 — Content hierarchy + data dictionary

**5a — Content hierarchy.** For each screen, define what information appears in three levels —
**primary** (immediately visible), **secondary** (on scroll/interaction), **tertiary** (on demand).
List available actions and who can perform them. Keep this inside `screen-inventory.md` under each
screen, or in a sibling section — don't flatten everything to primary.

**5b — Data dictionary.** Normalise the per-screen field lists into a global catalog at
`product-context/requirements/ia/data-dictionary.md` (provenance header first). Every field that
appears on any screen has a row; source-screen back-references make it possible to find every screen
surfacing a field.

```markdown
| Field ID | Field name | Type | Validation | Format | Source screens (SCR-NNN) | Notes |
```

### Step 6 — Notification catalog

List every notification message the product emits at
`product-context/requirements/ia/notifications.md` (provenance header first). Notifications are
messaging artefacts (text + channel + recipient + trigger), not interaction logic — the trigger
*logic* lives in Design's interaction specs, but the **message text is canonical here**. Stories'
AC bullets reference these by `[NOTIF-NNN]`.

```markdown
### NOTIF-012 — <short name>
NOTIF-012 [[NOTIF-012]] · triggered by BR-14 [[BR-14]]
| Channel | Recipient role | Copy template | Trigger event | Variables | Notes |
| in-app / email / push / SMS | … | … | … | … | … |
```

### Step 7 — Integration register (system & external dependencies)

Register every **boundary the front-end depends on** at
`product-context/requirements/ia/integration-register.md` (provenance header first) — IA is where
technology dependencies legitimately first appear. One entry per dependency (`INT-NN`):

```markdown
### INT-01 [[INT-01]] — <agnostic name>  ·  kind: platform | rpc | external
- **What it is (agnostic):** <the dependency in UI/tech-agnostic wording>
- **Direction / trigger:** <client → service, when>
- **Data across the boundary:** <in / out>
- **Contract & failure modes:** <invariants>; raises → [EXC-NN] [[EXC-NN]]
- **Fallback:** <degraded path>
- **Binds to:** `architecture/<concern>.md` §INT-NN — keyed by the integration's own id, **never by
  position** (<concrete provider — Design owns this line>)
- **Depended on by:** DS-NNN [[DS-NNN]]
```

- **kind:** `platform` (managed service — auth, realtime, storage) · `rpc` (atomic server-side
  function the client calls) · `external` (true third party — email, push).
- **The requirement is agnostic; the binding is not.** The wording stays tech-agnostic; the
  `Binds to` line points into the Design-owned architecture family
  (`specs/architecture/<concern>.md` — stack · data · runtime · security · operations · quality),
  which owns the concrete provider — so the requirement survives a provider swap.
- **Cite the binding by `§INT-NN`, never by ordinal.** Those files are designed to grow, so a
  positional pointer (`§2`) dangles on the first insertion. The integration's own id is stable and
  permanent, which is exactly what makes it a safe anchor.
- **A story references an integration as a `depends-on` dependency edge, never an AC** — describing
  an integration in AC would break the tech-agnostic story rule.

### Step 8 — Data-flows (data in motion)

Catalog data **in motion** at `product-context/requirements/ia/data-flows.md` (provenance header
first) — the companion to the data-dictionary (data **at rest**). Two parts:

- **(A) Lifecycles (`DF-NN`).** How a key datum is born, mutates, propagates, and dies — each citing
  the entities it touches (`FLD-NNN`), its governing `[BR-NN]`, any `[INT-NN]` that moves it, and
  the stories that read/mutate it. A Mermaid flow helps where a lifecycle branches.
- **(B) CRUD × role matrix.** Who may create/read/update/delete each entity, reusing `rbac.md` roles
  (`C`/`R`/`U`/`D`/`—`). This surfaces testable invariants (e.g. "no human role may update a ledger
  row") that live nowhere else as a checkable statement.

**A story references a data-flow as a `moves-data` entity reference, never an AC** (`DS → entity →
DF`) — keeping the story spine tech-agnostic while letting a sprint snapshot pull the data a slice
moves.

### Step 9 — Taxonomy (optional, when content variety warrants)

Define how content is categorised and labelled across the product — content types, categorisation
scheme, label conventions. Keep alongside the IA files (a section in `sitemap.md` or its own note).
Labels feed Design's content strategy.

### Step 10 — close out

1. Stamp/refresh provenance headers on every changed file.
2. Run `scripts/sync-traceability` — confirm every screen traces to ≥1 story/task flow, every
   `Stories served` ID resolves, and every `INT-NN`/`DF-NN` has a walkable `Depended on by:` /
   `read/mutated by` back-link; report downstream staleness (Design: specs, interaction, content).
3. Apply the ClawVault `[[wikilink]]` overlay to every `SCR-NNN`/`INT-NN`/`DF-NN`;
   `scripts/clawvault-index` indexes the new edges.

## Routing gate (where each output lands)

| Output | Create-path (inside Definition write-scope) |
|---|---|
| Screen inventory (canonical screen list + content hierarchy) | `requirements/ia/screen-inventory.md` |
| Route/structure tree | `requirements/ia/sitemap.md` |
| Global + local nav, entry points | `requirements/ia/navigation-model.md` |
| Role-feature access matrix (SSOT for permissions) | `requirements/ia/rbac.md` |
| Global field catalog (data at rest) | `requirements/ia/data-dictionary.md` |
| Notification catalog (canonical message text) | `requirements/ia/notifications.md` |
| Integration register (`INT-NN`; agnostic requirement + `Binds to: architecture/<concern>.md §INT-NN`) | `requirements/ia/integration-register.md` |
| Data-flows (`DF-NN` lifecycles + CRUD × role matrix; data in motion) | `requirements/ia/data-flows.md` |

Create parent dirs on first write. Never write outside `product-context/requirements/`.

## Bridge downstream (no BRD)

There is **no generated BRD spreadsheet** here. The IA files **are** the canonical, UI-aware
slice of the aggregated requirements view — they are read directly by Design, not rendered into a
spreadsheet:

| IA artefact | Consumed by | How |
|---|---|---|
| `screen-inventory.md` | Design canvas → `SPEC-<area>-<n>` | Each spec lists the stories its screen serves (reverse lookup of `Stories served`) |
| `sitemap.md` | Design (Figma file/page setup) | Screen list becomes the Figma page list |
| `rbac.md` | Design specs | Role-based variants per screen |
| `data-dictionary.md` | Design specs / content | Field-level requirements per screen (data at rest) |
| `notifications.md` | Design (interaction/content) | Interaction specs link `[NOTIF-NNN]`; copy text stays canonical here |
| `integration-register.md` | Design specs / `specs/architecture/` | Stories `depend-on` `[INT-NN]`; the `Binds to` line names the concrete provider |
| `data-flows.md` | Design specs / `specs/architecture/` | Stories `moves-data` `[DF-NN]`; lifecycles + CRUD × role matrix (data in motion) |

## Output checklist

- [ ] `requirements/ia/screen-inventory.md` — every screen with purpose, personas, stories served,
      entry points, role restrictions, content hierarchy
- [ ] `requirements/ia/sitemap.md` — route/structure tree
- [ ] `requirements/ia/navigation-model.md` — global/local nav + entry points (no role matrix)
- [ ] `requirements/ia/rbac.md` — canonical role-feature matrix
- [ ] `requirements/ia/data-dictionary.md` — global field catalog with source-screen back-refs
- [ ] `requirements/ia/notifications.md` — canonical NOTIF-NNN catalog
- [ ] `requirements/ia/integration-register.md` — `INT-NN` deps (kind, agnostic what, trigger, data,
      failure modes → `EXC-NN`, fallback, `Binds to: architecture/<concern>.md §INT-NN`, depended-on-by DS-NNN)
- [ ] `requirements/ia/data-flows.md` — `DF-NN` lifecycles + CRUD × role matrix (data in motion)
- [ ] Provenance headers and ClawVault overlay applied

## Rules

- **Every screen traces back** to ≥1 user story or task flow. No orphan screens.
- **`Stories served` is mandatory** on every `screen-inventory.md` entry — it is the authoritative
  story-to-screen junction `scripts/sync-traceability` and Design's specs consume.
- **Navigation accounts for all roles** — document variations explicitly; permissions live in
  `rbac.md`.
- **Content hierarchy uses three levels** — primary, secondary, tertiary. Don't flatten everything.
- **Screen names are canonical** — established here, used everywhere downstream (Figma pages, specs,
  component names). Choose carefully.
- **SCR-NNN / NOTIF-NNN / INT-NN / DF-NN IDs are stable.** Split → retire the original with a pointer
  to successors; merge → keep the survivor. Specs and `scripts/sync-traceability` depend on stable IDs.
- **The requirement is agnostic; the binding is not.** An `INT-NN`'s wording is tech-agnostic; its
  `Binds to` line points into the architecture family (`architecture/<concern>.md §INT-NN`), which
  owns the concrete provider — so the requirement survives a provider swap.
- **Integrations are dependency edges, data-flows are entity references — never AC.** A story
  `depends-on` an `INT-NN` and `moves-data` a `DF-NN`; putting either in AC would break the
  tech-agnostic story rule. (Exceptions, owned by `design-process-flows`, are the twin case that
  *does* become AC.)
- **Per-flow verticals extend the one shared register** — new `INT-NN`/`DF-NN` rows are appended,
  never forked into a parallel register.
- **Absorb decomposition handoffs.** A `/handoff --to definition` from Design's `design-architecture`
  decompose pass (Mode B — legacy, a one-time migration) carries integration/data-flow/field content
  evicted from an inherited monolithic `ARCHITECTURE.md`. Register it here retroactively — `INT-NN`/`DF-NN` rows (step 7/8), `FLD-` rows in
  the data-dictionary (step 5b) — keeping the agnostic wording and leaving the concrete provider as the
  `Binds to: architecture/<concern>.md §INT-NN` line. Close the handoff when the row lands.
- **Retire, don't delete** — a removed screen/integration/data-flow keeps its ID with a
  `[retired — see …]` note on its heading; the ID is never reused.
- **ClawVault overlay** — every `SCR-NNN`/`DS-NNN`/`BR-NN`/`EXC-NN`/`INT-NN`/`DF-NN`/`NOTIF-NNN`/
  `PER-NNN` mention also appears adjacent as `[[ID]]`; the plain ID is the foreign key for
  `scripts/sync-traceability`, the wikilink the edge `scripts/clawvault-index` indexes.
- **Traceability chain** — the IA is the requirement layer Design's `SPEC-<area>-<n>` specs cite;
  keep research → requirement → spec → code walkable backward.
