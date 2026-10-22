---
name: figma-inventory
description: >
  Keeps the design-system inventory: one row per component, token collection, style, icon and
  illustration, with its lifecycle status, location and history; reports and reconciles it
  against Figma. Triggers on: "inventory", "what components exist", "what's in draft", "what's
  published", "reconcile inventory". Not for checking component quality (figma-audit).
---

# Design System Inventory

> **Write-scope.** The inventory file lives at
> `product-context/design/foundation-library/inventory.md`. It is the Figma-side lifecycle ledger;
> the code-side library is the Develop harness's concern.

The inventory is the single source of truth for what exists in the design system, where it lives,
and what state it's in. It bridges Figma files (where assets physically exist) and the governance
process (which tracks lifecycle and decisions).

---

## Inventory file

**Path:** `product-context/design/foundation-library/inventory.md`

A markdown file with structured tables. It is NOT a Figma artifact. It lives in the product context
alongside the rest of the design system records.

---

## Format and lifecycle

The inventory's columns, ID prefixes (`CMP`, `TKC`, `TKN`, `STY`, `ICN`, `ILL`) and status values
live in one place: [`templates/design-inventory.tpl.md`](templates/design-inventory.tpl.md). Every
skill that writes a row uses those columns. The ID in a row's first cell defines that asset in the
knowledge graph, so `CMP-004 [[CMP-004]]` elsewhere links to it.

The lifecycle runs `draft → staged → audited → published → deprecated → removed`, with no skipping
except `draft → removed` for abandoned work. `triggering_screen` and `requested_by` let
`design-foundation-library` Phase B cluster composition requests across screens to spot template
candidates.

---

## Process

### Adding entries (automatic)

- **figma-component** → adds a `draft` entry after creating any component
- **figma-tokens** → adds entries for new token collections and individual tokens
- **figma-parking-lot** → updates status to `staged`
- **figma-audit** → updates status to `audited` (if all checks pass)
- **figma-library-mode** → updates status to `published` with version

### Manual operations

**Full reconciliation:** compare inventory against actual Figma file contents
(`figma_get_variables`, `figma_search_components`, `figma_get_library_components`), then diff. Add
missing entries (ghost components → Check 9 in audit), mark removed entries (orphans → Check 8).

**Status report:**
```
## Inventory Report — [Date]

### By status
- draft: N components, N tokens
- staged: N components
- audited: N components
- published: N components, N token collections, N styles
- deprecated / removed: N

### By DLS file
- Foundation DLS: N token collections, N styles
- Icons & Illustrations DLS: N icons, N illustrations
- Components DLS: N components

### Action items
- [components stuck in draft for >7 days]
- [deprecated components past sunset date]
- [ghost/orphan mismatches]
```

**History query:** search the Notes field for action history on any asset.

---

## Inventory initialization

When starting a new project or adding inventory to an existing one:

1. Copy `templates/design-inventory.tpl.md` to
   `product-context/design/foundation-library/inventory.md` if it does not already exist. The
   template pre-seeds the status definitions, column schema, and lifecycle log structure.
2. Run full reconciliation against all Figma files.
3. Populate entries with best-guess status based on location.
4. Review with the designer for accuracy.

For existing Foundation DLS files, pre-populate one `TKC-` row per variable collection (`Primitive`
→ `TKC-001` `published`, `Semantic · Colour` → `TKC-002` `published`, and so on for each collection
the file has).

---

## Rules

- The inventory is **append-only for history**. Never delete an entry; mark it `removed` instead.
- Use the template's columns; a row in any other shape breaks the graph link and the reports.
- Every asset in the design system MUST have an inventory entry.
- The inventory is reconciled during every `figma-audit` run (Checks 8, 9, 10).
- The inventory does NOT replace Figma as the source of truth for visual design. It tracks
  lifecycle metadata Figma doesn't store.
- A `removed` entry is this skill's form of the workspace **retire-don't-delete** rule: the record
  is preserved, the ID is never reused, other artifacts may still cite the asset.

## Feeds into

- **figma-audit** — Checks 8, 9, 10 cross-reference the inventory
- **figma-library-mode** — reads inventory to know what's ready for migration
- **design-governance** — inventory supports versioning and deprecation workflows
- **figma-handoff** — inventory helps identify untracked designer work
