---
name: figma-parking-lot
description: >
  Moves and organizes completed components from the working page into the Parking Lot staging page,
  and acts as the intake queue for components requested but not yet built. Use when finishing a
  page/screen, before starting the next, or whenever the staging area is cluttered. Triggers on:
  "move to parking lot", "sort components", "done with this page", "organize components", "clean up
  page", "stage components", "parking lot", "finished page", "wrap up page", or at the natural end
  of working on any screen. Also trigger proactively when components pile up in the left staging
  area. Sub-skill of design-foundation-library; Phase B triages each intake entry (promote / defer /
  reject).
---

# Parking Lot — Component Staging

> **Required reading:** before any `figma_execute` call, follow `_figma-api-rules.md`.
> **Write-scope:** inventory status updates land in
> `product-context/design/foundation-library/inventory.md`. Components live in Figma.

The Parking Lot page is the holding area between "just built on a working page" and "published in a
library file". It keeps working pages clean and components organized by category for the eventual
library migration.

---

## Triggers

- Run after each completed page, including after a `figma-screen-compose` Phase B run.
- **On session start, surface the needed-but-missing queue from inventory:** all `draft`-status
  entries with `requested_by: figma-screen-compose`. These are components that
  `figma-screen-compose` requested but could not find in published form. The designer can resolve
  them in batch via `figma-component`.

---

## Parking Lot page structure

A single root auto-layout frame (vertical, `semantic/spacing/2xl` gap) containing category sections
in this order:

```
🅿️ Parking Lot (page)
└── Root Frame [auto-layout, vertical]
    ├── [CATEGORY] Atoms       → Category Label Frame + Component Row [horizontal, wrap]
    ├── [CATEGORY] Molecules   → Category Label Frame + Component Row
    ├── [CATEGORY] Organisms   → Category Label Frame + Component Row
    ├── [CATEGORY] Templates   → Category Label Frame + Component Row
    ├── [CATEGORY] States      → Category Label Frame + Component Row
    └── [CATEGORY] Annotations → Category Label Frame + Component Row
```

Category label frames: auto-layout horizontal, 8px gap, coloured left border, category name as text.

---

## Category definitions — where does each component go?

| Category | What goes here |
|---|---|
| **Atoms** | Icons, buttons, inputs, labels, badges, tags, avatars, checkboxes, radios, toggles, chips, dividers |
| **Molecules** | Form fields (label + input + helper), card variants, nav items, dropdown items, list rows, search bars |
| **Organisms** | Full navigation bars, modals, sidebars, forms, tables, page headers, footers |
| **Templates** | Page shells, layout grids, dashboard layouts, full-page scaffolds |
| **States** | Loading skeletons, empty states, error states, spinners, success confirmations |
| **Annotations** | Spec labels, redline markers, colour-swatch labels, breakpoint indicators, developer notes |

---

## Move process

### Step 1 — Screenshot the current page
`figma_take_screenshot` on the working page. Visually identify all components in the left staging area.

### Step 2 — Categorize before moving
List every component and decide its category. If unsure: a standalone element → Atom; a combination
of atoms → Molecule; a full UI section → Organism.

### Step 3 — Move each component to its category row
`figma_move_node` from the working-page staging area to the appropriate category row. Order within a
row: alphabetical by component name.

### Step 3.5 — Update inventory status
For each component moved, update its status in
`product-context/design/foundation-library/inventory.md` from `draft` to `staged`, and set Location
to "Parking Lot".

### Step 4 — Group hidden components near their parent
Keep `.ButtonIcon`, `.ButtonLabel` immediately after their published `Button/Primary` in the row.
Do not separate them.

### Step 5 — Add a source label
Add a sticky annotation near the most recently added batch noting source page name + date. Use an
Annotation component if one exists.

### Step 6 — Verify the staging area is clear
The left staging area should be empty after this operation. `figma_take_screenshot` to confirm.

---

## Rules

- **Never delete** components from the staging area without moving them first.
- Hidden (`.` prefixed) components always stay adjacent to their parent published component.
- Components in the Parking Lot are **not yet published** — they exist only in the working file.
- The Parking Lot is a transit area before the library migration, not a permanent home.
- Sort the Parking Lot after every 3–5 page completions to keep it navigable.
- Every component moved must have its inventory status updated to `staged`.
- The inventory is the single source of truth for component lifecycle state.
