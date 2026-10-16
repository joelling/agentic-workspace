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
> user needs become concrete structure. It is also the first place technology decisions appear.
> That is intentional, because IA bridges the agnostic upstream with the concrete downstream.

## Purpose

Define the structural organisation of the product. That means what screens exist, how they are
organised, how users navigate between them, who can access what, and how content is arranged
within each screen.

The IA is the bridge to Design's `SPEC-<area>-<n>` specs and, through them, to Figma. The screen
inventory becomes the page list, and the content hierarchy becomes the component checklist.

## The mental model

You are an architect drawing the floor plan before any interior design begins. You decide how many
rooms there are, what each room is for, how people move between rooms, and what goes in each room.
That last decision is made at a category level, not a furniture level.

Ask one key question of every screen: **"Why does this screen exist, and which personas need it for which stories?"**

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

1. **Value alignment.** If `research/value-framework.md` exists, verify that each screen and each
   structural decision traces to a documented user need or value lever. Flag anything that cannot
   connect.
2. **Staleness.** Run `scripts/sync-status`. If task flows or stories changed, report the change
   class and ask whether to re-process the delta or proceed. Re-process incrementally.

### Step 1 — Screen inventory (canonical screen list)

From task flows and the story map, identify every distinct screen or view. Write one entry per
screen to `product-context/requirements/ia/screen-inventory.md`, with the provenance header first.

This file is the **authoritative junction table** for story-to-screen mapping. A junction table is
the one place that records which stories a screen serves, so everything downstream resolves that
mapping from a single source. `scripts/sync-traceability` and Design's specs both consume its
`Stories served` lines.

> **Shared-write field: `figma-readiness`.** Each screen row also carries a **`figma-readiness`**
> field plus a Figma frame pointer. Together they are the live SSOT for whether a screen is built in
> Figma, running `not-started` → `placeholder` → `partial` → `ready`.
>
> The field is **shared-write**, meaning two roles write to the same screen row. Design's
> `design-canvas` readiness handshake sets this field, and the rest of the row stays yours.
> `/spec-now` gates the next release slice on it, and only `ready` passes.
>
> Don't hand-maintain a separate Figma-realisation table. This field retired it. A composition log
> is evidence that work happened, and it is not a statement of readiness.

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

When in doubt, use the Back button as the test. If the user would expect the browser Back button to
return to the previous screen, it is a full screen. If Back would feel wrong, it is a view or an
overlay.

### Step 2 — Sitemap

From the full-screen entries, assemble the route and structure tree at
`product-context/requirements/ia/sitemap.md`, with the provenance header first. The tree is the
hierarchy of full screens and their routes, and views and overlays nest under their parent. This is
the structure Design turns into the Figma page list.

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

The role-feature matrix does **not** live here. It lives in `rbac.md`, which step 4 covers.
`navigation-model.md` keeps only the per-entry "Roles visible to" column, plus a back-reference to
`rbac.md`.

### Step 4 — RBAC matrix

Capture the canonical role-feature access matrix at `product-context/requirements/ia/rbac.md`, with
the provenance header first. This file is the **source of truth for role permissions**.
`navigation-model.md` derives its "Roles visible to" entries from it.

```markdown
| Role | Feature / Capability | Access (read / write / admin / none) | Screen IDs (SCR-NNN) | Notes |
```

### Step 5 — Content hierarchy + data dictionary

**5a. Content hierarchy.** For each screen, define what information appears at three levels.
**Primary** content is immediately visible. **Secondary** content appears on scroll or on
interaction. **Tertiary** content appears on demand. List the available actions too, and say who
can perform each one.

Keep this inside `screen-inventory.md` under each screen, or in a sibling section. Don't flatten
everything to primary.

**5b. Data dictionary.** Normalise the per-screen field lists into a global catalog at
`product-context/requirements/ia/data-dictionary.md`, with the provenance header first. Every field
that appears on any screen has a row. Source-screen back-references make it possible to find every
screen surfacing a field.

```markdown
| Field ID | Field name | Type | Validation | Format | Source screens (SCR-NNN) | Notes |
```

### Step 6 — Notification catalog

List every notification message the product emits at
`product-context/requirements/ia/notifications.md`, with the provenance header first.

A notification is a messaging artefact: text, channel, recipient and trigger. It is not interaction
logic. The trigger *logic* lives in Design's interaction specs, but the **message text is canonical here**.
Stories' AC bullets reference these by `[NOTIF-NNN]`.

```markdown
### NOTIF-012 — <short name>
NOTIF-012 [[NOTIF-012]] · triggered by BR-14 [[BR-14]]
| Channel | Recipient role | Copy template | Trigger event | Variables | Notes |
| in-app / email / push / SMS | … | … | … | … | … |
```

### Step 7 — Integration register (system & external dependencies)

Register every **boundary the front-end depends on** at
`product-context/requirements/ia/integration-register.md`, with the provenance header first. IA is
where technology dependencies legitimately first appear. Write one entry per dependency, keyed
`INT-NN`.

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

The **kind** field takes one of three values:

- `platform` is a managed service, such as auth, realtime or storage.
- `rpc` is an atomic server-side function the client calls.
- `external` is a true third party, such as email or push.

Three rules govern the entry:

- **The requirement is agnostic; the binding is not.** The entry's wording stays tech-agnostic,
  while the `Binds to` line names where the concrete provider is recorded. That line points into
  the Design-owned architecture family at `specs/architecture/<concern>.md`, whose concerns are
  stack, data, runtime, security, operations and quality. The family owns the concrete provider, so
  the requirement survives a provider swap.
- **Cite the binding by `§INT-NN`.** Never cite it by ordinal. Those files are designed to grow, so
  a positional pointer such as `§2` dangles on the first insertion. The integration's own id is
  stable and permanent, which is exactly what makes it a safe anchor.
- **A story references an integration as a `depends-on` dependency edge, never an AC.** Describing
  an integration in an acceptance criterion would break the tech-agnostic story rule.

### Step 8 — Data-flows (data in motion)

Catalog data **in motion** at `product-context/requirements/ia/data-flows.md`, with the provenance
header first. This file is the companion to the data-dictionary, which catalogs data **at rest**.
It has two parts.

- **(A) Lifecycles (`DF-NN`).** A lifecycle records how a key datum is born, mutates, propagates,
  and dies. Each one cites the entities it touches (`FLD-NNN`), its governing `[BR-NN]`, any
  `[INT-NN]` that moves it, and the stories that read or mutate it. A Mermaid flow helps where a
  lifecycle branches.
- **(B) CRUD × role matrix.** The matrix records who may create, read, update or delete each entity,
  reusing the roles from `rbac.md` and marking each cell `C`/`R`/`U`/`D`/`—`. It surfaces testable
  invariants that live nowhere else as a checkable statement. One example is
  "no human role may update a ledger row".

**A story references a data-flow as a `moves-data` entity reference, never an AC.** The chain runs
`DS → entity → DF`. This keeps the story spine tech-agnostic while letting a sprint snapshot pull
the data a slice moves.

### Step 9 — Taxonomy (optional, when content variety warrants)

Define how content is categorised and labelled across the product. That covers content types, the
categorisation scheme, and label conventions. Keep it alongside the IA files, either as a section in
`sitemap.md` or as its own note. Labels feed Design's content strategy.

### Step 10 — close out

1. Stamp/refresh provenance headers on every changed file.
2. Run `scripts/sync-traceability`. Confirm that every screen traces to at least one story or task
   flow, that every `Stories served` ID resolves, and that every `INT-NN`/`DF-NN` has a walkable
   `Depended on by:` or `read/mutated by` back-link. Then report downstream staleness to Design,
   covering specs, interaction and content.
3. Apply the ClawVault `[[wikilink]]` overlay to every `SCR-NNN`/`INT-NN`/`DF-NN`.
   `scripts/clawvault-index` indexes the new edges.
4. Confirm every changed `SCR`, `FLD` or `NOTIF` row that a spec or a composed frame already uses
   has an `action` handoff to Design citing the stale `SPEC` or `SCR` (see Cross-role handoffs).

## Cross-role handoffs

**Definition → Design (`action`).** File an `action` handoff to Design when you change an `SCR-NNN`, `FLD-NNN` or `NOTIF-NNN` row that
Design has already built on. Design has built on a row when a spec cites it (`grep -rl '<ID>' product-context/specs/` finds one), or the row is an `SCR-NNN` with `figma-readiness` past `not-started` (or a field or notification whose source screens include one).

A change is one that alters meaning: a renamed screen, changed `Stories served`, a changed field type or validation, changed copy, or a retirement. A wording fix or a wikilink overlay
is not. Setting `figma-readiness` is Design's own shared-write and never needs a ticket.

File it as you make the change: `scripts/handoff file --to design --ref <stale SPEC or SCR>,<changed ID> --what "<what changed; what it makes wrong>"`.
Pass `--to design` explicitly, because an `SCR` ref otherwise routes to Definition. The stale
`SPEC-<area>-<n>` or `SCR-NNN` is what tells Design where to look.

Do not file for a new row that no spec or frame uses yet. The graph and the readiness gate surface it
to Design unprompted. This is the base deciding rule in `harnesses/base/process/01-handoff.md`: file
when the other role's existing work becomes wrong, and not when the graph would surface the change
anyway.

**The receiving side.** Design files an `action` handoff when a spec or a composed screen needs
a field, screen, notification or state the registers lack, and states the interim design choice it made. Author the missing row,
confirm or overturn that choice in the row, then run `scripts/handoff close <id> --resolved-by <new ID>`.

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

There is **no generated BRD spreadsheet** here. The IA files themselves are the canonical, UI-aware
slice of the aggregated requirements view. Design reads them directly rather than rendering them
into a spreadsheet.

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

- **A change to a `SCR`, `FLD` or `NOTIF` row Design has built on is an `action` handoff to Design.** Cite the
  stale `SPEC` or `SCR`. A new row that nothing uses yet needs no handoff.
- **Every screen traces back** to at least one user story or task flow. No orphan screens.
- **`Stories served` is mandatory** on every `screen-inventory.md` entry. It is the authoritative
  story-to-screen junction that `scripts/sync-traceability` and Design's specs consume.
- **Navigation accounts for all roles.** Document the variations explicitly. Permissions live in
  `rbac.md`.
- **Content hierarchy uses three levels**: primary, secondary and tertiary. Don't flatten
  everything.
- **Screen names are canonical.** They are established here and used everywhere downstream, in
  Figma pages, specs and component names. Choose carefully.
- **SCR-NNN / NOTIF-NNN / INT-NN / DF-NN IDs are stable.** When you split an entry, retire the
  original with a pointer to its successors. When you merge two, keep the survivor. Specs and
  `scripts/sync-traceability` depend on stable IDs.
- **The requirement is agnostic; the binding is not.** An `INT-NN`'s wording is tech-agnostic. Its
  `Binds to` line points into the architecture family at `architecture/<concern>.md §INT-NN`, which
  owns the concrete provider. Keeping the two apart is what lets the requirement survive a provider
  swap.
- **Integrations are dependency edges, data-flows are entity references, never AC.** A story
  `depends-on` an `INT-NN` and `moves-data` a `DF-NN`. Putting either in an acceptance criterion
  would break the tech-agnostic story rule. Exceptions are the twin case that *does* become an
  acceptance criterion, and `design-process-flows` owns them.
- **Per-flow verticals extend the one shared register.** New `INT-NN`/`DF-NN` rows are appended,
  never forked into a parallel register.
- **Absorb eviction handoffs.** An eviction handoff is a `/handoff --to definition` from Design's
  `design-architecture`, carrying integration, data-flow or field content evicted from the
  architecture family. That content belongs to a register but was recorded in the architecture
  family instead. Register it here retroactively: `INT-NN`/`DF-NN` rows in steps 7 and 8, and
  `FLD-` rows in the data-dictionary in step 5b. Keep the agnostic wording, and leave the concrete
  provider as the `Binds to: architecture/<concern>.md §INT-NN` line. Close the handoff when the
  row lands.
- **Retire, don't delete.** A removed screen, integration or data-flow keeps its ID and gains a
  `[retired — see …]` note on its heading. The ID is never reused.
- **ClawVault overlay.** Every `SCR-NNN`/`DS-NNN`/`BR-NN`/`EXC-NN`/`INT-NN`/`DF-NN`/`NOTIF-NNN`/
  `PER-NNN` mention also appears adjacent as `[[ID]]`. The plain ID is the foreign key for
  `scripts/sync-traceability`, and the wikilink is the edge `scripts/clawvault-index` indexes.
- **Traceability chain.** The IA is the requirement layer that Design's `SPEC-<area>-<n>` specs
  cite. Keep the chain research → requirement → spec → code walkable backward.
