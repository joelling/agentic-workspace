# Component architecture — nesting to any depth

`figma-component` reads this before building or revising a component that contains other components.
The aim: any change, made once at the right level, reaches every screen that uses it, and no screen
ever needs to reach inside a component to change it.

## Levels

| Level | Built from | Example |
|---|---|---|
| Atom | tokens only | `Button/Primary`, `Icon/Close`, `Tag/Status` |
| Molecule | atoms | `Form/Field` (label + input + helper), `List/Row` |
| Organism | molecules and atoms | `Navigation/TopBar`, `Card/Claim`, `Form/Address` |
| Template | organisms | `Layout/ListScreen`, `Layout/FormScreen` |

There is no fixed depth. The rule is that **each level adds exactly one responsibility**, such as
arranging parts, adding a state, or framing a region. A level that only re-wraps the one below it
adds a layer to override and nothing else. Prefer a slot over another level of wrapping.

## How a level is built

- **Only from instances of published components.** Never paste a copy, never detach, never rebuild a
  lower-level part by hand. An instance carries updates up the chain; a copy freezes it.
- **Private base components hold shared structure.** When several variants share one skeleton,
  build it once as a hidden base (`.Base/Button`) and make each variant an instance of it. A change
  to the skeleton then reaches every variant.
- **Keep hidden parts one level deep.** A hidden (`.`-prefixed) component nested directly in a
  published one is fine. A hidden component inside another hidden component is a chain where Figma
  has been reported not to pass updates through. If you must chain, publish the inner level or
  unhide and republish the chain when it changes. Use `.` to hide, not `_`: `_` is reported
  unreliable for hiding, and this workspace keeps `_` for page-scoped documentation components.
- **Spacing belongs to its level.** Inside a component, its own component tokens govern padding and
  gap. Between components on a screen, the screen layout model governs. A component never relies on
  the screen to pad it, and a screen never pads inside a component.

## Choosing a property

| Need | Property | Notes |
|---|---|---|
| Mutually exclusive appearance or state (size, emphasis, Default/Hover/Disabled) | `VARIANT` | one component set, never a component per combination |
| Show or hide a nested part (icon, badge, helper text) | `BOOLEAN` | bound to the part's visibility |
| Editable text | `TEXT` | set through the property, never by editing the text layer |
| Swap a nested part for another of the same kind (leading icon, avatar) | `INSTANCE_SWAP` with `preferredValues` | the preferred list is what the picker offers; it guides but does not restrict |
| A region that takes free content (a card body, a dialog's content, a sheet) | `SLOT` | `createSlot()` on the component; `slotSettings` can set `minChildren`, `maxChildren` and `allowPreferredValuesOnly` to restrict what goes in |
| Let a screen set a deep property without opening the layers | expose the nested instance | set `isExposedInstance = true` on the nested instance; its properties then appear on the outer instance (`exposedInstances`) |

Rules of thumb:

- If a screen would have to select a layer inside an instance to change it, the component is missing a
  property or an exposed instance. Add it to the component; do not override on the screen.
- A slot replaces "one more variant per content shape". A card with a slot body needs no
  `Card/WithImage`, `Card/WithList` and `Card/WithChart`.
- Restrict a slot with preferred values and `allowPreferredValuesOnly` when the region must only take
  approved parts, for example a toolbar slot that accepts only `Button` and `IconButton`.

figma-console exposes slots directly (`figma_create_slot`, `figma_add_slot_property`,
`figma_append_to_slot`, `figma_get_slots`, `figma_reset_slot`); everything else goes through
`figma_execute` with the Plugin API (`addComponentProperty`, `editComponentProperty`,
`isExposedInstance`, `setProperties`), following `figma-plugin-api`.

## Typography inside components

A component never sets font values on its own text. Each text layer uses a text style, and every text
style is itself composed from tokens (`figma-tokens` › *Modular typography system*). A type change is
made once, in a token, and reaches every component and screen.

## Signals that a component is missing

- The same cluster of instances is hand-assembled on two or more screens (composition reports it as a
  pattern, or the inventory gets repeated `draft` requests).
- A screen overrides a nested layer instead of setting a property.
- A variant set grows one variant per content shape.

Each of these means a component, a property or a slot is missing. It goes to the foundation library's
intake, never into a screen.

## What the audit checks

`figma-audit` checks components against this doctrine: detached instances and local copies,
overrides on nested layers that no property or exposed instance covers, hidden components nested in
hidden components, and levels built from raw frames instead of instances.
