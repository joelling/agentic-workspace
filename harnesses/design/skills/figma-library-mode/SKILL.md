---
name: figma-library-mode
description: >
  Migrates staged components from the Parking Lot into the DLS library files, relinks their
  variables and publishes the libraries in order. Triggers on: "library mode", "migrate
  components", "master library", "publish the library", "move to library".
---

# Library Mode — Migration and Publishing

> **Before the first `figma_execute`:** load the `figma-plugin-api` skill
> (`harnesses/design/skills/figma-plugin-api/SKILL.md`) and follow it.
> **Write-scope:** inventory lifecycle updates land in
> `product-context/design/foundation-library/inventory.md`. The library files live in Figma.

Library mode is a distinct working mode. You are not designing in it. You are reorganizing
components and publishing them. The end goal is clean, published library files that the working
file consumes.

**DLS** stands for Design Language System. It is the set of published Figma library files that
hold the design system, kept separate from the working file where screens are designed.

The **Parking Lot** is the staging page where finished components wait before they migrate into
those library files.

---

## File architecture

The three DLS files and the working file are defined in `figma-file-setup`. Tokens live only in the
Foundation DLS; the Components and Icons files consume it as an enabled library. Split the Components
file further once it passes roughly 2,000 components, or once file performance degrades, by domain:
for example `Data Viz – <Project> DLS` or `Forms – <Project> DLS`.

---

## Pre-migration audit

Before touching anything:

1. `figma_take_screenshot` on the Parking Lot page.
2. `figma_audit_design_system` to surface issues.
3. List all components by category.
4. Flag any components with hardcoded values. Fix them before migrating, by running `figma-audit`.
5. Confirm all components have descriptions.

Don't migrate broken components.

---

## Migration process

### Phase 1 — Token migration → Foundation DLS (do this first)

Tokens must exist in Foundation DLS before any file that references them.

1. Open (or create) the Foundation DLS file.
2. Recreate the variable collections `figma-tokens` defines, with its numbering, naming, modes and
   alias rules.
3. Recreate all token values, collection by collection: copy primitive values, set up semantic
   aliases, set up mode variants (Light/Dark for colour, Lg/Md/Sm for spacing and typography).
4. Verify by spot-checking 5–10 tokens.

> **Warning**: there is no native Figma bulk-relink tool. Token migration is manual. Work
> systematically, one collection and one category at a time.

### Phase 2 — Atom + Molecule migration → Components DLS

1. Select Atoms from Parking Lot.
2. Copy component frames to Components DLS.
3. Relink the variables. Each component's fills, spacing and radius still point to the working
   file's variables. Rebind each one to Foundation DLS's equivalent token. Foundation must be
   published and enabled in Components DLS before you start.
4. Verify visually. Wrong colours or spacing mean a variable still points to the wrong
   collection.
5. Repeat for Molecules.

### Phase 3 — Organism + Template migration → Components DLS

Same process, same destination. Organisms and Templates reference Foundation DLS tokens through
cross-file aliases. Figma supports those aliases once Foundation is published first.

### Phase 4 — States + Annotations → Components DLS

States and Annotations are reused everywhere, so they belong in Components DLS alongside Atoms.

### Icons — migration → Icons & Illustrations DLS

1. Select all icon components from Parking Lot.
2. Copy to Icons & Illustrations DLS.
3. Relink colour variables to Foundation DLS tokens.
4. Organize by category (Navigation, Action, Status, …).

---

## Inventory lifecycle updates

During migration, update the inventory for each migrated component:

| Field | Update |
|---|---|
| Status | `staged` → `audited` once the pre-migration audit passes → `published` once the publish succeeds |
| Location | "Parking Lot" → the library file name |
| Published version | Record the initial version, v0.1 |

---

## Publishing (order matters)

### Step 1 — Publish Foundation DLS first
Assets → Libraries → `Foundation – <Project> DLS` → Publish. Add a note ("Initial publish — v0.1").
Confirm all variable collections are included.

### Step 2 — Publish Icons & Illustrations DLS
Enable Foundation DLS as a library in the Icons file (for colour token references), then publish.

### Step 3 — Publish Components DLS
Enable Foundation DLS as a library in the Components file, then publish. Confirm that every
top-level component appears in the publish list, meaning each one whose name starts with neither
`.` nor `_`. Confirm that hidden components, the ones carrying a `.` prefix, do NOT.

---

## Enabling the libraries in the working file

1. Assets panel → Libraries icon → enable all three DLS files.
2. Swap existing instances to library versions where possible.
3. Verify components update correctly when a library changes and re-publishes.

---

## Post-migration working file cleanup

- Clear (or archive) the Parking Lot page.
- Delete local copies of migrated components.
- Add a Cover-page annotation noting which library versions are enabled.

---

## Variable relinking reference

When variables show as "missing" after migration:

| Symptom | Cause | Fix |
|---|---|---|
| Colour shows grey/pink | Fill variable points to old working file's Colour collection | Re-select fill, choose variable from Foundation DLS |
| Spacing reverts to 0 | Spacing or Typography variable missing | Re-bind from Foundation DLS in the auto-layout panel |
| Radius looks wrong | Radius variable points to old collection | Re-bind from Foundation DLS's Radius collection |
| Stroke width wrong | Stroke variable missing | Re-bind from Foundation DLS's Stroke collection |
| Component right but shows warning | A nested `.hidden` component still uses working-file vars | Unhide temporarily, relink, re-hide |

Work component by component. There is no shortcut.

---

## After migration

Library publication triggers the Develop harness's code-side mirror, `design-component-library`
Phase B, to rebuild against the migrated library. Figma is the source of truth, and never the
reverse. You signal the rebuild; you do not build it.
