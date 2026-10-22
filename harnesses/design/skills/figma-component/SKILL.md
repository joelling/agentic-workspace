---
name: figma-component
description: >
  Creates or revises a Figma component: auto-layout, token bindings, properties, variants, nested
  instances, naming and placement, then records it in the inventory. Triggers on: "create
  component", "make this a component", "componentize", "add a variant", "make it reusable".
  Not for tokens (figma-tokens) or placing components on screens (design-screen-compose).
---

# Component Creation Workflow

> **Before the first `figma_execute`:** load the `figma-plugin-api` skill
> (`harnesses/design/skills/figma-plugin-api/SKILL.md`) and follow it.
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
