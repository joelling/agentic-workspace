---
name: figma-inventory
description: >
  Manages the design system inventory — a structured log of every component, token collection,
  style, and asset across all DLS files and the working file. Tracks lifecycle status, location,
  taxonomy, and action history. Use to view inventory status, add/update entries, run inventory
  reports, or reconcile inventory against actual Figma file contents. Triggers on: "inventory",
  "design system inventory", "component list", "what components exist", "asset log", "inventory
  report", "reconcile inventory", "inventory status", "what's published", "what's in draft",
  "component history", "asset tracking", or when needing a full picture of design system assets.
  Sub-skill of design-foundation-library; tracks every lifecycle event, including compose-driven
  [MISSING] placeholder requests from figma-screen-compose.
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

## Inventory schema

Each entry tracks one design-system asset:

| Field | Description | Example |
|---|---|---|
| ID | `{type}-{NNN}` | `CMP-001`, `TKN-042`, `ICN-015` |
| Name | Component `Category/Name`, token `collection/path` | `Button/Primary`, `color_text/primary` |
| Type | `component`, `token-collection`, `token`, `style`, `icon`, `illustration` | `component` |
| Category | Atomic Design tier or token collection | `Atom`, `Molecule`, `01_Colour Styles` |
| Status | Lifecycle state | `draft` |
| Location | Current file and page | `Working / 03 - <Screen Name>` |
| DLS File | Target DLS file | `Components – <Project> DLS` |
| Properties | Component properties or token modes | `size: sm/md/lg, variant: primary/secondary` |
| Tokens bound | Token references used | `color_button-bg/primary, spacing_size_16` |
| Version | Current version (after publishing) | `v0.1` |
| Created | Date created | YYYY-MM-DD |
| Updated | Date last modified | YYYY-MM-DD |
| Notes | Action history, decisions, references | `Moved to Parking Lot YYYY-MM-DD` |
| triggering_screen | Screen id (`SCR-NNN`) that surfaced the need (set by `figma-screen-compose`) | `SCR-001` |
| requested_by | Skill that surfaced the need | `figma-screen-compose` |

> `triggering_screen` and `requested_by` let `design-foundation-library` Phase B cluster
> missing-component requests across screens to spot Template-promotion candidates.

### ID prefixes

| Prefix | Asset type |
|---|---|
| `CMP` | Component |
| `TKN` | Token (individual variable) |
| `TKC` | Token collection |
| `STY` | Style (text/effect style) |
| `ICN` | Icon |
| `ILL` | Illustration |

---

## Lifecycle states

```
draft → staged → audited → published → deprecated → removed
```

| State | Meaning | Location |
|---|---|---|
| `draft` | Created on a working page, not yet reviewed | Working file, screen pages |
| `staged` | Moved to Parking Lot, awaiting audit | Working file, Parking Lot page |
| `audited` | Passed `figma-audit` (all checks) | Working file, Parking Lot page |
| `published` | Migrated to DLS file and published | Foundation/Icons/Components DLS |
| `deprecated` | Marked for removal, alternative documented | DLS file (with deprecation notice) |
| `removed` | Deleted from DLS file, archived in inventory | N/A (record retained) |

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

For existing Foundation DLS files, pre-populate token collections (01_Colour Styles → `TKC-001`
`published`, 02_Colour Tokens → `TKC-002` `published`, etc. for all 8+ collections).

---

## Rules

- The inventory is **append-only for history**. Never delete an entry; mark it `removed` instead.
- Every asset in the design system MUST have an inventory entry.
- Status transitions follow the lifecycle strictly, with no skipping. The one exception is
  `draft` → `removed` for abandoned work.
- The inventory is reconciled during every `figma-audit` run (Checks 8, 9, 10).
- Token collections are tracked as single entries; individual tokens only when they have notable
  history (renamed, deprecated).
- The inventory does NOT replace Figma as the source of truth for visual design. It tracks
  lifecycle metadata Figma doesn't store.
- A `removed` entry is this skill's form of the workspace **retire-don't-delete** rule: the record
  is preserved, the ID is never reused, other artifacts may still cite the asset.

## Feeds into

- **figma-audit** — Checks 8, 9, 10 cross-reference the inventory
- **figma-library-mode** — reads inventory to know what's ready for migration
- **design-governance** — inventory supports versioning and deprecation workflows
- **figma-handoff** — inventory helps identify untracked designer work
