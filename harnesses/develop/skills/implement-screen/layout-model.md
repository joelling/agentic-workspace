# The parent → child → grandchild layout model, in code

The Design harness builds every frame as a strict `parent → child → grandchild` auto-layout tree in
which all spacing binds to a token, including zero. Its canonical definition, with the token table,
is in
[`design/skills/figma-screen-compose/layout-model.md`](../../../design/skills/figma-screen-compose/layout-model.md).
Read it there; this file only translates it into code.

The geometry must be a function of the same tokens, so the whole app re-spaces when a base value
changes, exactly as the Figma file does.

- **Tiers become container elements** (flex or grid), one per tier:
  - `parent` is the content region.
  - `child` is each semantic block: header, form, actions, footnote.
  - `grandchild` is a tight cluster of two or more loose atoms, text or placed components, on either
    axis. A title-and-subtitle stack and a two-button action row are the same tier, so both bind
    `--spacing-layout-grandchild-gap`.
  - A padded box is a component, not a tier. A single-child wrapper is a crop frame, not a tier.
- **Gap and padding bind to the six layout tokens**: `--spacing-layout-parent-gap`,
  `--spacing-layout-parent-padding`, `--spacing-layout-child-gap`, `--spacing-layout-child-padding`,
  `--spacing-layout-grandchild-gap` and `--spacing-layout-grandchild-padding` (which aliases
  `--spacing-none`). Never a raw px. A declared zero binds to `--spacing-none`, never an unset
  default. These are the Web code-syntax names the Figma variables carry.
- **Distribute with `flex-grow` and alignment, never spacer elements.** To centre or pin, grow the
  content container and set its main-axis alignment (`center`, `flex-start`), the code analogue of
  Figma's `layoutGrow` and `primaryAxisAlignItems`. No empty pushing `<div>`s.
- **Component internals are out of scope.** A `Card` or `TextInput` owns its own spacing; the screen
  composes only the rhythm between blocks.

If the tokens do not yet expose the six layout tokens, that is a `design-component-library`
gap: grow the token build from Figma rather than hardcoding spacing.
