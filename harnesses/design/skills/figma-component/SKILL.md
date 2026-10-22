---
name: figma-component
description: >
  Creates or revises a Figma component and how it nests: levels built from published instances,
  variants, booleans, instance swaps, slots and exposed nested properties, token bindings, naming,
  then the inventory row. Triggers on: "create component", "make this a component",
  "componentize", "add a variant", "add a slot", "make it reusable". Not for tokens (figma-tokens)
  or placing components on screens (figma-screen-compose).
---

# Component Creation Workflow

> **Before the first `figma_execute`:** load the `figma-plugin-api` skill
> (`harnesses/design/skills/figma-plugin-api/SKILL.md`) and follow it.
> **Write-scope:** the inventory entry this skill appends lands in
> `product-context/design/foundation-library/inventory.md`. The component itself lives in Figma.
> **Nesting:** before building a component that contains other components, read
> [`nesting.md`](nesting.md) in this folder: levels, base components, choosing a property, slots,
> exposed nested instances.

## Hard rules

- **Each level is built only from instances of published components.** Never a copy, never a
  detached instance, never a lower-level part rebuilt by hand.
- **A screen never reaches inside a component.** If changing something would mean selecting a nested
  layer, add a property, a slot or an exposed nested instance to the component instead.
- **Hidden parts stay one level deep**: no `.`-hidden component inside another hidden component.
- **Prefer properties and slots over more components**: one component set with `size` and `variant`,
  not one component per combination; one slot, not one variant per content shape.
- **Zero hardcoded values**, and text only through text styles composed from tokens.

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
> pieces without cluttering Assets. A hidden part nested directly in a published component is fine;
> a hidden part inside another hidden part has been reported not to pass updates through
> ([`nesting.md`](nesting.md)).

---

## Component creation checklist

Work through these in order every time:

### 1. Structure
- [ ] All frames inside the component use **auto-layout** (no exceptions)
- [ ] Built from instances of published lower-level components (see [`nesting.md`](nesting.md))
- [ ] No absolute-positioned elements unless intentional overlays (tooltips, badges)

### 2. Variables
- [ ] Every colour fill/stroke references a `color_{context}/{role}` token (**02_Colour Tokens**)
- [ ] Every spacing value references a `spacing_size_{N}` token (**03_Spacing**)
- [ ] Every border radius references a `radius-tokens/radius_{component}` or `radius-semantic/{role}` token (**09_Radius**)
- [ ] Every stroke references a `stroke_component_tokens/stroke_{component}` token (**10_Stroke**)
- [ ] Every opacity references an `opacity/{role}` token (**11_Elevation**)
- [ ] Zero hardcoded values anywhere in the component

### 3. Component properties

Choose each property by what the screen needs to change, using the table in
[`nesting.md`](nesting.md): `VARIANT` for exclusive states, `BOOLEAN` to show or hide a part, `TEXT`
for words, `INSTANCE_SWAP` with preferred values to swap a part, `SLOT` for free content, and an
exposed nested instance when a deep property must be set from the top. A Button with 3 sizes and 3
emphases is one component set with two properties, not nine components.

### 4. Interactive states
Create variants for `Default`, `Hover`, `Pressed`, `Disabled`, `Focus`. Include only those that are
relevant; a static card may not need Hover/Pressed. Each state maps 1:1 to a state in the
interaction inventory.

### 5. Slots and exposed instances
Give every region that takes varying content a slot (`figma_create_slot`), restricted with preferred
values when only approved parts may go in. Expose any nested instance whose properties screens need
to set. Both are in [`nesting.md`](nesting.md).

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

## Binding, HUG sizing and variant layout

After any batch of variable bindings, apply the variable mode recursively, or variables show as
unresolved. Run HUG enforcement before and after `combineAsVariants`, then grid-layout the variants,
which stack at (0,0). The code for all three is in `figma-plugin-api`.

## Generation Notes

After creating a component, add a `⚠️ Generation Notes` frame below the component set (the frame
pattern is in `figma-plugin-api`). Document assumptions (e.g. the default variant chosen), missing
tokens or unresolved bindings, spec props not yet modelled (e.g. `iconEnd` not wired), focus-ring
colour conflicts, and any spec props Figma cannot represent. If there are none: "No issues — all
tokens resolved, all props wired."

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

After creating a component, append a `draft` row to
`product-context/design/foundation-library/inventory.md` in the inventory template's columns, with
the next free `CMP-NNN` ID. The lifecycle and its transitions belong to `figma-inventory`.
