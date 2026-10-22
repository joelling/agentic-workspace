<!-- artifact: product-context/design/foundation-library/inventory.md | version: 1 | mode: figma-inventory | updated: [DATE] -->

# Design System Inventory

> Managed by `figma-inventory`. This template is the inventory's only format: every skill that adds
> or updates a row uses these columns. Do not edit by hand — use the inventory skill.

## Status values

| Status | Meaning | Where it lives |
|---|---|---|
| `draft` | Created on a working page, or requested by composition and not yet built | Working file |
| `staged` | Moved to the Parking Lot, awaiting audit | Working file, Parking Lot |
| `audited` | Passed `figma-audit` | Working file, Parking Lot |
| `published` | Migrated to a DLS file and published | Foundation / Icons / Components DLS |
| `deprecated` | Still available, scheduled for removal; the replacement is named | DLS file |
| `removed` | Gone from the library; the row stays, the ID is never reused | — |

Transitions follow that order with no skipping; the one exception is `draft` → `removed` for abandoned
work.

## Assets

<!-- One row per asset. The ID in the first column is the asset's definition: scripts/graph-compile
     reads it as a graph node, so a composition log citing `CMP-004 [[CMP-004]]` links here. -->

| ID | Name | Type | Category | Status | Location | triggering_screen | requested_by | Updated | Notes |
|---|---|---|---|---|---|---|---|---|---|
| | | | | | | | | | |

### Columns

| Column | Values |
|---|---|
| ID | `CMP-NNN` component · `TKC-NNN` token collection · `TKN-NNN` token · `STY-NNN` style · `ICN-NNN` icon · `ILL-NNN` illustration. Sequential per prefix, never reused |
| Name | `Category/ComponentName` for components; the variable name for a token (`semantic/color/surface/raised`); the collection name for a token collection (`Semantic · Colour`) |
| Type | `component` / `token-collection` / `token` / `style` / `icon` / `illustration` |
| Category | Atomic tier (Atom, Molecule, Organism, Template, State, Annotation) or the token collection |
| Status | a value from the table above |
| Location | Figma file and page, e.g. `Working / 03 - <Screen Name>` |
| triggering_screen | the `SCR-NNN` whose composition asked for it, if any |
| requested_by | the skill that asked for it, e.g. `figma-screen-compose` |
| Updated | YYYY-MM-DD |
| Notes | version once published, replacement if deprecated, open issues |

A component's properties, variants and bound tokens live in Figma; the inventory does not copy them.
Track a token collection as one `TKC` row; give an individual token a `TKN` row only when it has
history worth keeping (renamed, deprecated).

---

## Lifecycle log

<!-- Appended by figma-inventory on every status transition. -->

| Date | ID | Transition | Actor | Note |
|---|---|---|---|---|
| | | | | |
