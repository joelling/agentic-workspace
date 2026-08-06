---
name: figma-component
description: >
  Creates Figma components following the full workflow: auto-layout, variable binding, naming
  conventions, properties, variants, and placement. Use whenever creating any new component — UI
  element, layout shell, state template, or annotation. Triggers on: "create component", "make
  component", "componentize", "build <name>", "new component", "make this a component", "add
  component", "design <component name>", or whenever a repeatable design element is being built.
  Also trigger when the user describes a UI pattern that should obviously be a reusable component
  even without the word "component". Always bias toward componentizing — if in doubt, make it a
  component. Sub-skill of design-foundation-library (Phase A seed components, Phase B promotion of
  parking-lot drafts); new publications trigger the Develop harness's code-side mirror.
---

# Component Creation Workflow

> **Required reading:** before any `figma_execute` call, follow `_figma-api-rules.md`. It holds the
> pre-flight checklist, the error table, HUG enforcement, and the variable-binding patterns.
> **Write-scope:** the inventory entry this skill appends lands in
> `product-context/design/foundation-library/inventory.md`. The component itself lives in Figma.

## Naming conventions

### Published components (appear in Assets panel, reusable across files)

Format: `Category/ComponentName`

```
Button/Primary        Card/Product        Input/Text          Modal/Alert
Button/Secondary      Card/Article        Input/Select        Modal/Confirmation
Button/Ghost          Icon/Arrow          Navigation/TopBar   Form/Label
Layout/PageShell      Icon/Close          Navigation/Sidebar  Form/FieldGroup
Layout/ContentGrid    State/Loading       State/Empty         State/Error
Annotation/SpecLabel  Annotation/RedlineMarker
```

### Hidden/nested components (sub-components inside published ones)

Prefix with `.` (period), and they won't appear in the Assets panel. DLS stands for Design Language
System. The prefix convention applies to all DLS files:

```
.ButtonIcon  .ButtonLabel  .CardImage  .CardBody  .NavItem  .InputField  .DropdownOption
```

> **Why hidden components?** They let you build a large published component from smaller, composable
> pieces without cluttering Assets. The tradeoff: hidden components don't receive library updates
> automatically. Keep them simple and close to their parent.

---

## Component creation checklist

Work through these in order every time:

### 1. Structure
- [ ] All frames inside the component use **auto-layout** (no exceptions)
- [ ] Nesting is logical: outer frame → section frames → content frames → leaf elements
- [ ] No absolute-positioned elements unless intentional overlays (tooltips, badges)

### 2. Variables
- [ ] Every colour fill/stroke references a `color_{context}/{role}` token (**02_Colour Tokens**)
- [ ] Every spacing value references a `spacing_size_{N}` token (**03_Spacing**)
- [ ] Every border radius references a `radius-tokens/radius_{component}` or `radius-semantic/{role}` token (**09_Radius**)
- [ ] Every stroke references a `stroke_component_tokens/stroke_{component}` token (**10_Stroke**)
- [ ] Every opacity references an `opacity/{role}` token (**11_Elevation**)
- [ ] Zero hardcoded values anywhere in the component

### 3. Component properties

| Type | When to use | Example |
|---|---|---|
| `BOOLEAN` | Toggle-able child elements | `showIcon`, `showBadge`, `isDisabled` |
| `TEXT` | Editable label content | `label`, `placeholder`, `helperText` |
| `INSTANCE_SWAP` | Swappable sub-components | `leadingIcon`, `avatar`, `thumbnail` |
| `VARIANT` | Mutually exclusive states | `size` (sm/md/lg), `variant` (primary/secondary) |

**Prefer properties over separate components.** A Button with 3 sizes + 3 variants = 9 combinations.
Don't create 9 components. Create 1 with `size` and `variant` properties.

### 4. Interactive states
Create variants for `Default`, `Hover`, `Pressed`, `Disabled`, `Focus`. Include only those that are
relevant; a static card may not need Hover/Pressed. Each state maps 1:1 to a state in the
interaction inventory.

### 5. Slots (for flexible content)
For components accepting variable inner content (modals, cards, dialogs, drawers): create a "slot"
frame inside and mark it as a slot (Figma's slot feature). This lets the component accept different
content without detaching.

### 6. Description
Add a component description in the right-hand panel: what it is, when to use it, key constraints.

### 7. Placement
- Place the completed component to the **left of the current artboard** (outside the main frame).
- It stays there until the page is done, then moves to the Parking Lot.
- Components staged in `[STAGING]`; `figma-screen-compose` places them into the screen frames per the spec.

### 7a. Resolving the needed-but-missing queue
When `figma-screen-compose` finds a spec-referenced component is not yet `published`, it drops a
`[MISSING] CMP-NNN` placeholder. It also writes a `draft` inventory entry, carrying
`requested_by: figma-screen-compose` and `triggering_screen: {ScreenID}`. Those `draft` entries are
the needed-but-missing queue. Run this skill to resolve them.

---

## Categories of components — think broader than UI elements

Aim for near-total componentization:

- **Layout** — page shells (header/content/footer slots), grid systems (responsive column grids with
  breakpoint variants), section containers (padded, max-width-constrained).
- **State** — loading skeletons per content type, empty states (icon + message + CTA slots), error
  states (with retry), spinners (global + inline).
- **Content block** — article layout, dashboard widget, data-table row matching your data shape,
  notification/toast.
- **Annotation (for handoff)** — spec label, redline marker, colour-swatch label (token name + hex),
  breakpoint indicator.
- **Navigation** — all nav items as components with active/inactive/hover states; mobile, desktop,
  and collapsed nav as variants.

---

## When to make something hidden vs published

Make it **Published** if it is reused across multiple screens/pages, or if another
designer/developer would search for it in Assets. Make it **Hidden** (`.` prefix) if it only exists
to make a published component work, has no standalone utility, and is always nested. When in doubt,
publish it.

---

## Variable binding enforcement

After binding variables, call `setExplicitVariableModeForCollection` recursively on the node and all
children, or variables appear unresolved ("ghost mode"):

```js
function applyMode(node, collectionId, modeId) {
  node.setExplicitVariableModeForCollection(collectionId, modeId);
  if ('children' in node) {
    node.children.forEach(child => applyMode(child, collectionId, modeId));
  }
}
```

Call after every batch of variable bindings, passing the collection ID and target mode (e.g. Light Mode).

## HUG enforcement for component sets

`combineAsVariants` defaults all frames to FIXED sizing at 100px (causing "portrait-aspect"
components). Run HUG enforcement before AND after combining:

```js
function enforceHug(node) {
  if (node.type === 'FRAME' || node.type === 'COMPONENT') {
    node.layoutSizingHorizontal = 'HUG';
    node.layoutSizingVertical = 'HUG';
  }
  if ('children' in node) node.children.forEach(enforceHug);
}
variants.forEach(enforceHug);
const componentSet = figma.combineAsVariants(variants, parent);
componentSet.children.forEach(enforceHug);
```

After combining, manually grid-layout the variants (they stack at 0,0). See `_figma-api-rules.md`
for the grid-layout snippet.

## Generation Notes

After creating a component, add a `⚠️ Generation Notes` frame on the same page. Document
assumptions (e.g. default variant chosen), missing tokens or unresolved bindings, and spec props
not yet modelled (e.g. `iconEnd` not wired). Document focus-ring colour conflicts too, and any spec
props not representable in Figma. Light-yellow fill (`#FFFBEB`), auto-layout vertical, HUG sizing.
Place below the component set. If no issues: "No issues — all tokens resolved, all props wired."

---

## Develop-loop sync

This skill participates in the per-sprint Develop sync loop. After creating or modifying components:

1. **Check spec alignment** — verify the component matches what the spec specifies (variants,
   states, TEXT properties).
2. **Note any deviations** — variants/properties added that aren't in the spec (discovered during
   implementation) are logged so the spec and prototype can be updated.
3. **Content/label changes auto-sync** — changing a TEXT default propagates to the spec and prototype.
4. **Structural changes flag drift** — adding/removing components not in the spec is flagged for
   designer approval before propagating.

---

## Inventory integration

After creating any component, append an entry to
`product-context/design/foundation-library/inventory.md`:

| Field | Value |
|---|---|
| Name | Category/ComponentName |
| Type | Atom / Molecule / Organism / Template / State / Annotation |
| Status | `draft` |
| Location | Current page name |
| Properties | List of component properties created |
| Tokens bound | List of token references used |
| Created | Date |

Status lifecycle: `draft` → `staged` (Parking Lot) → `audited` (passed audit) → `published`
(library) → `deprecated` → `removed`. The inventory is the single source of truth for lifecycle
state; `figma-inventory` owns transitions.
