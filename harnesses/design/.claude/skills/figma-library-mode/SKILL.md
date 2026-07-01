---
name: figma-library-mode
description: >
  Reorganizes components from the Parking Lot into the separate DLS library file(s), handles
  variable relinking, and sets up publishing. Use when entering "library mode" — the distinct phase
  of moving staged components into the master library. Triggers on: "library mode", "move to
  library", "reorganize library", "publish components", "create library file", "migrate components",
  "set up library", "library migration", "master library", or whenever the Parking Lot has
  accumulated enough components to warrant a library push. Also use when asked which file type
  components belong in, or when relinking variables after a restructure. Sub-skill of
  design-foundation-library (library-migration phase); run before the Develop harness's code mirror
  rebuilds against the migrated library.
---

# Library Mode — Migration and Publishing

> **Required reading:** before any `figma_execute` call, follow `_figma-api-rules.md`.
> **Write-scope:** inventory lifecycle updates land in
> `product-context/design/foundation-library/inventory.md`. The library files live in Figma.

Library mode is a distinct working mode — you're not designing, you're reorganizing and publishing.
The end goal is clean, published library files that the working file consumes.

---

## File architecture

```
<Project> — Working                      ← active design canvas (screens, flows)
Foundation – <Project> DLS               ← all variables/styles + docs (published first)
Icons & Illustrations – <Project> DLS    ← icon sets, illustration assets (published)
Components – <Project> DLS               ← atoms + molecules + organisms + templates (published)
```

**One source of truth for tokens:** variables live in Foundation DLS only; the Components and Icons
files consume Foundation as an enabled library.

**When to split Components further:** above ~2,000 components or when file performance degrades.
Split by domain (e.g. `Data Viz – <Project> DLS`, `Forms – <Project> DLS`).

---

## Pre-migration audit

Before touching anything:

1. `figma_take_screenshot` on the Parking Lot page.
2. `figma_audit_design_system` to surface issues.
3. List all components by category.
4. Flag any components with hardcoded values (fix before migrating — run `figma-audit`).
5. Confirm all components have descriptions.

Don't migrate broken components.

---

## Migration process

### Phase 1 — Token migration → Foundation DLS (do this first)

Tokens must exist in Foundation DLS before any file that references them.

1. Open (or create) the Foundation DLS file.
2. Recreate the 8 numbered variable collections per `figma-tokens` (01 Colour Styles, 02 Colour
   Tokens, 03 Spacing, 04 Typography, 05 Icon Sizes, 09 Radius, 10 Stroke, 11 Elevation). Don't
   duplicate the full spec — refer to `figma-tokens` for naming, modes, alias rules.
3. Recreate all token values, collection by collection: copy primitive values, set up semantic
   aliases, set up mode variants (Light/Dark for colour, Lg/Md/Sm for spacing and typography).
4. Verify — spot-check 5–10 tokens.

> **Warning**: there is no native Figma bulk-relink tool. Token migration is manual. Work
> systematically — one collection, one category at a time.

### Phase 2 — Atom + Molecule migration → Components DLS

1. Select Atoms from Parking Lot.
2. Copy component frames to Components DLS.
3. **Relink variables**: each component's fills/spacing/radius still points to the working file's
   variables. Rebind each to Foundation DLS's equivalent tokens (Foundation must be published and
   enabled in Components DLS first).
4. Verify visually — wrong colours/spacing mean a variable still points to the wrong collection.
5. Repeat for Molecules.

### Phase 3 — Organism + Template migration → Components DLS

Same process, same destination. Organisms and Templates reference Foundation DLS tokens via
cross-file aliases (Figma supports this once Foundation is published first).

### Phase 4 — States + Annotations → Components DLS

States and Annotations are reused everywhere — they belong in Components DLS alongside Atoms.

### Icons — migration → Icons & Illustrations DLS

1. Select all icon components from Parking Lot.
2. Copy to Icons & Illustrations DLS.
3. Relink colour variables to Foundation DLS tokens.
4. Organize by category (Navigation, Action, Status, …).

---

## Inventory lifecycle updates

During migration, update the inventory for each migrated component:
- Status: `staged` → `audited` (after pre-migration audit passes) → `published` (after successful publish)
- Location: "Parking Lot" → library file name
- Published version: record initial version (v0.1)

---

## Publishing (order matters)

### Step 1 — Publish Foundation DLS first
Assets → Libraries → `Foundation – <Project> DLS` → Publish. Add a note ("Initial publish — v0.1").
Confirm all variable collections are included.

### Step 2 — Publish Icons & Illustrations DLS
Enable Foundation DLS as a library in the Icons file (for colour token references), then publish.

### Step 3 — Publish Components DLS
Enable Foundation DLS as a library in the Components file, then publish. Confirm all top-level
components (non-`.` and non-`_`) appear in the publish list and hidden (`.` prefix) components do NOT.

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

Library publication triggers the Develop harness's code-side mirror (`design-component-library`
Phase B) to rebuild against the migrated library. Figma is the source of truth — never the reverse.
You signal it; you do not build it.
