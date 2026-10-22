---
name: figma-tokens
description: >
  Creates and revises Figma variables in the token schema (primitive, semantic and component tiers,
  collections by mode axis, code names on each variable) and the styles bound to them. Triggers on:
  "add tokens", "set up variables", "bind variable", "extend palette", "hover shade", "token
  setup", "hardcoded values found". Not for building components (figma-component).
---

# Design Token System — Foundation DLS conventions

> **Before the first `figma_execute`:** load the `figma-plugin-api` skill
> (`harnesses/design/skills/figma-plugin-api/SKILL.md`) and follow it.
> **Write-scope:** token source-of-truth notes land in
> `product-context/design/foundation-library/token-notes.md`; the tokens themselves live in the
> Foundation DLS Figma file. The code-side token build (Style Dictionary) is the Develop harness's
> `design-component-library`. That is out of scope here.

## The token schema

Every variable name follows one grammar, so a name says what a token is, and the same name can be
traced from Figma through the token build into code:

```
tier / category / role [/ variant] [/ state]
```

- **Segments** are lowercase kebab-case (`parent-gap`, `error-subtle`): no spaces, no capitals.
- **Forbidden anywhere** (the design-tokens format, 2025.10): `{`, `}`, `.`, and a leading `$`.
- **Order** runs general to specific; a state is always last (`…/primary/hover`).

### Three tiers

| Tier | Holds | Aliases | Example |
|---|---|---|---|
| `primitive/` | the only raw values; hidden from Figma's pickers | nothing | `primitive/color/blue/60`, `primitive/space/16` |
| `semantic/` | purpose: what designers bind and code uses | primitives | `semantic/color/surface/raised`, `semantic/spacing/md` |
| `component/` | a component's own dial, only when it must vary independently | semantic (or primitive) | `component/button/radius` |

A semantic token never holds a raw value, and a component token never holds one either. When
binding, resolve in this order: a component token if one exists, else a semantic token; a primitive
is bound directly only inside the semantic tier. If nothing fits, **create the token first** at the
right tier, then bind it. Illustrations are the one exception: each `colorMode` variant uses
`primitive/color/…` steps directly, or the paint styles named after them (`figma-file-setup`).

### Collections follow the axis that varies

Figma gives each collection its own modes, so collections group tokens by what changes them, not by
topic:

| Collection | Modes | Holds |
|---|---|---|
| `Primitive` | one | colour ramps, space, radius, stroke, font sizes, families, weights, durations, easings, opacities |
| `Semantic · Colour` | Light, Dark | `semantic/color/…` |
| `Semantic · Size` | Lg, Md, Sm | `semantic/spacing/…`, `semantic/font-size/…`, `semantic/line-height/…`, `semantic/sizing/…` |
| `Semantic · Static` | one | `semantic/radius/…`, `semantic/stroke/…`, `semantic/font-family/…`, `semantic/font-weight/…`, `semantic/letter-spacing/…`, `semantic/paragraph-spacing/…`, `semantic/opacity/…`, `semantic/motion/…` |
| `Component` | one | `component/…`, aliases only; each resolves through the modes of the semantic token it points to |

Dark mode lives in the semantic tier: a primitive has one value, and `semantic/color/…` points at a
different primitive in each mode. Responsive sizing works the same way in `Semantic · Size`.

### The name tree

| Category | Names | Notes |
|---|---|---|
| Colour primitives | `primitive/color/{hue}/{step}`, `primitive/color/{white, black}` | steps 5–100; see *Contrast-anchored colour system* |
| Background, surface | `semantic/color/background/{primary, secondary, inverse}`, `semantic/color/surface/{default, raised, sunken, overlay, error-subtle, warning-subtle, success-subtle, info-subtle}` | |
| Text, icon | `semantic/color/text/{primary, secondary, disabled, inverse, link, on-action}`, `semantic/color/icon/{default, secondary, disabled, interactive, inverse, success, warning, error}` | |
| Border, focus | `semantic/color/border/{default, strong, subtle}`, `semantic/color/focus/ring` | |
| Actions | `semantic/color/action/{primary, secondary, ghost, destructive}/{default, hover, pressed, disabled}` | text on an action: `semantic/color/text/on-action` |
| Feedback | `semantic/color/feedback/{error, error-strong, warning, warning-strong, success, success-strong, info, info-strong}` | `-subtle` backgrounds live under `surface/` |
| Elevation | `semantic/color/elevation/{scrim, shadow, shadow-strong}` | |
| Space | `primitive/space/{0, 2, 4, 8, 12, 16, 24, 32, 40, 56}` → `semantic/spacing/{none, 2xs, xs, sm, md, lg, xl, 2xl, 3xl}` | each mode points at a different step |
| Layout | `semantic/spacing/layout/{parent-gap, parent-padding, child-gap, child-padding, grandchild-gap, grandchild-padding}` | the screen layout model; `grandchild-padding` and the declared zero point at `semantic/spacing/none` |
| Sizing | `semantic/sizing/{touch-target, placeholder}`, `semantic/sizing/icon/{sm, md, lg, xl, 2xl, 3xl}` | |
| Radius, stroke | `primitive/radius/{0, 2, 4, 8, 16, full}` → `semantic/radius/{none, sm, md, lg, full}`; `primitive/stroke/{half, 1, 2}` → `semantic/stroke/{thin, medium, thick}` | |
| Type | `primitive/font-family/{family}`, `primitive/font-weight/{regular, medium, semibold, bold}`, `primitive/font-size/{10 … 56}` → `semantic/font-family/{sans, mono, display}`, `semantic/font-weight/{…}`, `semantic/font-size/{category}-{step}`, `semantic/line-height/{category}-{step}`, `semantic/letter-spacing/{none, tight, wide}`, `semantic/paragraph-spacing/{none, sm, md}` | categories: `heading`, `body`, `caption`, `overline`, `numeric`; steps `xs … xl` |
| Opacity, motion | `primitive/opacity/{0 … 100}` → `semantic/opacity/{disabled, hover, pressed, scrim}`; `primitive/duration/{100, 200, 300, 500}` → `semantic/motion/duration/{instant, fast, normal, slow}`; `primitive/easing/{decelerate, accelerate, standard}` → `semantic/motion/easing/{enter, exit, standard}` | motion is STRING: the Plugin API cannot write Figma's timing and easing types |
| Component | `component/{component}/{property}[/{variant}][/{state}]`, e.g. `component/button/radius`, `component/field/border/focus` | |

The tree is the convention; a project creates only the tokens it uses, and adds roles inside a group
rather than new groups.

An example set of values, to adapt per project (`←` is an alias):

```
semantic/color/text/primary         Light ← primitive/color/grey/100   Dark ← primitive/color/grey/10
semantic/color/action/primary/hover Light ← primitive/color/blue/70    Dark ← primitive/color/blue/40
semantic/spacing/3xl                Lg ← primitive/space/56   Md ← primitive/space/40   Sm ← primitive/space/32
semantic/radius/full                ← primitive/radius/full          component/button/radius ← semantic/radius/full
semantic/opacity/disabled           ← primitive/opacity/40   (0.4)
semantic/motion/duration/fast       ← primitive/duration/200 ("200ms")
semantic/motion/easing/enter        ← primitive/easing/decelerate ("cubic-bezier(0, 0, 0.2, 1)")
```

### Code names live on the variable

Each `semantic/` and `component/` variable stores its CSS name in its Web code syntax
(`variable.setVariableCodeSyntax('WEB', …)`): the path without the tier, slashes as dashes.
`semantic/color/surface/raised` → `--color-surface-raised`; `semantic/spacing/layout/parent-gap` →
`--spacing-layout-parent-gap`; `component/button/radius` → `--button-radius`. Primitives keep their
tier, `--primitive-color-blue-60`, so code that reaches for one stands out. Develop's token build
reads the code syntax, so the name exists once, on the variable, and Figma's Dev Mode shows designers
the same name developers type.

### Scopes and descriptions

Set every variable's scopes (never `ALL_SCOPES`) and a one-line description of when to use it:

| Tokens | Scopes |
|---|---|
| `primitive/…` | none (`[]`, hidden from pickers) |
| `semantic/color/{background, surface, action}/…` | `FRAME_FILL`, `SHAPE_FILL` |
| `semantic/color/text/…` | `TEXT_FILL` |
| `semantic/color/icon/…` | `SHAPE_FILL`, `STROKE_COLOR` |
| `semantic/color/{border, focus}/…` | `STROKE_COLOR` |
| `semantic/color/feedback/…` | `ALL_FILLS`, `STROKE_COLOR` |
| `semantic/color/elevation/…` | `EFFECT_COLOR`, `FRAME_FILL` |
| `semantic/spacing/…` | `GAP` |
| `semantic/sizing/…` | `WIDTH_HEIGHT` |
| `semantic/radius/…` | `CORNER_RADIUS` |
| `semantic/stroke/…` | `STROKE_FLOAT` |
| `semantic/opacity/…` | `OPACITY` |
| font tokens | `FONT_FAMILY`, `FONT_STYLE`, `FONT_SIZE`, `LINE_HEIGHT`, `LETTER_SPACING`, `PARAGRAPH_SPACING` respectively |
| `semantic/motion/…` | none: code reads them, nothing in Figma binds them |
| `component/…` | the scopes of the semantic token it aliases |

---

## Modular typography system

A text style is never a bundle of literal values. It is a **composition of independent tokens**,
one per field, bound in Figma (see *Binding text styles to variables*). Each token axis can grow or
change on its own, and every style built from it follows.

| Field | Bound to | Token pattern (example) | Type |
|---|---|---|---|
| Family | a family token | `semantic/font-family/{role}` (`semantic/font-family/sans`) | STRING |
| Weight | a weight token holding the Figma style name | `semantic/font-weight/{name}` (`…/medium` → `"Medium"`) | STRING |
| Size | a per-category size token | `semantic/font-size/{category}-{step}` (`semantic/font-size/body-md`) | FLOAT |
| Line height | a per-size pixel token | `semantic/line-height/{category}-{step}` | FLOAT (px) |
| Paragraph spacing | a spacing step | `semantic/paragraph-spacing/{step}` | FLOAT |
| Letter spacing | a pixel token, or left static | `semantic/letter-spacing/{name}` | FLOAT (px) |

**Density is a rule, not a bound field.** A density tier (narrow 1.1, compact 1.15, balanced 1.25,
spacious 1.4) is the multiplier you use to *derive* each size's pixel line-height token, for example size × 1.25 rounded
to the spacing grid. The multiplier itself is never bound to a style, because a bound line height
resolves as pixels.

**How one style is composed.** A style named `{Category}/{Weight} {step}` resolves every field to a
token:

```
Body/Medium md
  fontFamily       ← semantic/font-family/sans
  fontStyle        ← semantic/font-weight/medium
  fontSize         ← semantic/font-size/body-md
  lineHeight       ← semantic/line-height/body-md   (derived: the md size × balanced density)
  paragraphSpacing ← semantic/paragraph-spacing/{step}
  letterSpacing    ← static, or semantic/letter-spacing/{name}
```

**Why it scales.** The style set is the product of the axes the product needs:

- add a size token and create its styles in the weights that use it; nothing else changes;
- change a weight token's style name and every style of that weight follows;
- point `semantic/font-family/sans` at another family and every sans style re-flows at once;
- the size and line-height tokens carry the responsive modes (Lg, Md, Sm), so styles need no
  breakpoint copies.

Create only the combinations the product uses; the naming and the binding are the convention, the
list is the project's.

---

## Contrast-anchored colour system

Each step has a defined WCAG contrast ratio against white. Steps at the same position across ALL
hues maintain ratios within a narrow variance, so pointing a semantic token from
`primitive/color/blue/60` to `primitive/color/teal/60` preserves accessibility.

| Step | Contrast range | WCAG level | Usage |
|---|---|---|---|
| 100 | ~18 | AAA | Text, decorative |
| 90 | ~15 | AAA | Text, decorative |
| 80 | ~11 | AAA | Text, decorative |
| 70 | ~7.5–8 | AAA text, AA large | Text emphasis |
| 60 | ~5 | AA text | Primary interactive |
| 50 | ~3.3 | AA large only | Large text, icons |
| 40 | ~2.3 | Decorative only | Borders, dividers |
| 30 | ~1.7 | Decorative only | Subtle backgrounds |
| 20 | ~1.3 | Background only | Light tints |
| 10 | ~1.1 | Background only | Faintest tints |

**Rule:** never use a step for a purpose above its WCAG clearance. Text needing AA → step 60+.

---

## Phase 2: Figma Styles

Figma Styles are separate from Variables. Variables hold individual values; Styles are named applied
design properties (text formatting, paint fills, effects, layout grids). Both must exist in the
Foundation DLS file.

> **Text styles DO bind to variables, so bind them (the cascade).** A text style's font fields are
> individually bindable to Typography variables via `textStyle.setBoundVariable(field, variable)`.
> Changing one variable (e.g. the typeface) re-flows every style that references it. This is the
> whole point of the token system. A text style that stores literal font values is a missed
> binding, not the intended end state. Bind `fontFamily`, `fontStyle`, and `fontSize` on every text
> style. (Effect-style colours still can't bind, so those stay documented literals; see Effect
> Styles.)

### Binding text styles to variables (the cascade)

Verified against the figma-console Desktop Bridge (plugin ≥ 1.34). The bindable text fields and the
variable **type each one requires**:

| Text-style field | Variable type | Token group | Notes |
|---|---|---|---|
| `fontFamily` | **STRING** | `semantic/font-family/*` | value = exact family name, e.g. `"<Sans>"` |
| `fontStyle` | **STRING** | `semantic/font-weight/*` | value = exact Figma **style name** — `"Regular"`, `"Medium"`, `"Bold"`, `"Semi Bold"` — **NOT** a number |
| `fontSize` | FLOAT | `semantic/font-size/*` | px value; binds cleanly |
| `lineHeight` | FLOAT | see caveat | ⚠️ resolves as **absolute PIXELS** when bound |
| `letterSpacing` | FLOAT | see caveat | ⚠️ resolves as **absolute PIXELS** when bound |
| `paragraphSpacing` | FLOAT | `semantic/paragraph-spacing/*` | px value; binds cleanly |

**Weight is a STRING, never a FLOAT.** `setBoundVariable('fontStyle', v)` throws
`variable of resolved type 'FLOAT' cannot be bound to 'fontStyle'` if `v` is numeric. The
`…/font-weight/*` variables must therefore hold the **Figma style-name string** ("Regular" / "Medium" /
"Semi Bold" / "Bold"). Keep the numeric CSS weight (400/500/600/700) as a code-side mapping in the
DTCG export, not as the Figma variable value. This is why the schema types font weights as STRING.

**Bound `lineHeight` and `letterSpacing` resolve as absolute PIXELS**, not as a multiplier / em /
percent. Binding a multiplier line-height variable (`1.5`) yields `1.5px`; binding an em tracking
variable (`0.14`) yields `0.14px`. Both are visually broken. To make line-height / letter-spacing
cascade, model them as **per-size pixel** tokens (`semantic/line-height/{category}-{step}`) and bind
those. Otherwise **leave line-height and letter-spacing static** and bind only
family / weight / size. Do **not** bind multiplier or em tokens to these two fields.

**The resolved (family + style) pair must be a real, loadable font at bind time.** Load every needed
weight first (`figma.loadFontAsync`). A family may lack the style a weight token names (for example, a
monospace family with no *Semi Bold*, or a display face that ships only *Regular* and *Bold*). The pair
then won't resolve, so substitute the nearest available style in the token value and record the
substitution in `token-notes.md`.

```js
// Bind one text style to family / weight / size variables.
// vFamily, vWeight are STRING variables; vSize is FLOAT.
await figma.loadFontAsync({ family: '<Mono>', style: 'Bold' }); // resolved pair must be loadable
style.setBoundVariable('fontFamily', vFamily);
style.setBoundVariable('fontStyle',  vWeight);
style.setBoundVariable('fontSize',   vSize);
```

> **Gotcha:** `figma.variables.createVariable(name, collection, type)` requires the collection
> **node** (from `getVariableCollectionByIdAsync`). Passing the collection **id string** throws
> *"Cannot call createVariable with a collection id in incremental mode"* on the Desktop Bridge.

### Text styles

Create one text style per combination the product uses, named `{Category}/{Weight} {step}`
(categories as in the name tree: Heading, Body, Caption, Overline, Numeric), with `figma.createTextStyle()`, then
bind every field as the modular system above describes. `<Sans>` and `<Mono>` stand for the
project's families, which come from its visual language; load every weight before creating styles.

### Effect styles

Via `figma.createEffectStyle()`. Shadow colours follow `semantic/color/elevation/…`; effect-style
colours cannot bind, so record which token each one matches in its description.
An example set, to adapt per project:

| Style name | Type | Blur | Offset (x,y) | Spread | Color |
|---|---|---|---|---|---|
| `Floating Shadow` | DROP_SHADOW | 40 | 4, 4 | 0 | rgba(0,0,0,0.3) |
| `Elevated Shadow` | DROP_SHADOW | 20 | 4, 4 | 0 | rgba(0,0,0,0.15) |
| `Material Shadow` | DROP_SHADOW | 8 | 4, 4 | 0 | rgba(0,0,0,0.05) |
| `Scrim Blur` | BACKGROUND_BLUR | 5 | — | — | — |

### Grid styles

Via `figma.createGridStyle()`, one per breakpoint the product uses. An example set:

| Style name | Type | Count | Gutter | Margin | Alignment |
|---|---|---|---|---|---|
| `Desktop grid` | COLUMNS | 12 | 24 | 48 | STRETCH |
| `Tablet portrait grid` | COLUMNS | 8 | 20 | 32 | STRETCH |
| `Mobile grid` | COLUMNS | 4 | 8 | 16 | STRETCH |

### Paint Styles

Make colours discoverable via the picker. Name each paint style after the primitive it shows
(`color/blue/60`). Create via `figma.createPaintStyle()` on demand per hue as documentation pages are
built. Text and effect styles are higher priority than paint styles, because the full ~90
primitives is a significant effort.

### Styles creation workflow

Run after completing the variable collections (Phase 1):
1. Load `<Sans>` + `<Mono>` fonts (`await figma.loadFontAsync(...)` per weight).
2. Create the text styles in a single `figma_execute` block.
3. **Bind each text style to its Typography variables** — `fontFamily`, `fontStyle`, `fontSize`
   (and `paragraphSpacing`) via `setBoundVariable` (see *Binding text styles to variables* above).
   A text style left with literal font values is unfinished. Verify by reading back
   `textStyle.boundVariables` and confirm changing a variable re-flows the styles.
4. Create the effect styles.
5. Create the grid styles.
6. Screenshot the styles panel to verify.
7. Create paint styles on demand per topic page.

---

## Creating tokens with the figma-console MCP

`figma_create_variable_collection` per collection, then `figma_batch_create_variables` to seed
values in bulk (up to 100 at a time). `figma_batch_update_variables` to set alias references between
levels. `figma_add_mode` to add modes; `figma_rename_mode` to rename the default (e.g. "Mode 1" →
"Light" or "Lg"). `figma_rename_variable` renames in place, keeping the variable's ID, values and
every binding. `figma_update_variable` sets a description; scopes and code syntax are set through
`figma_execute` (`variable.scopes = […]`, `variable.setVariableCodeSyntax('WEB', '--color-…')`) or
in bulk by `figma_import_tokens`, which applies `$extensions["figma-console-mcp"].scopes` and
`.codeSyntax` from a DTCG file (dry-run first).

### Workflow

1. Create the collection.
2. Rename the default mode (`Light`, or `Lg`, per the collection table).
3. Add additional modes.
4. Batch-create all variables with raw values for the first mode.
5. Batch-update variables to set values for additional modes.
6. For semantic/component tokens, batch-update to set alias references.
7. Set each variable's scopes, description and, for `semantic/` and `component/`, its Web code syntax.

---

## Triggers from figma-screen-compose

When `figma-screen-compose` Phase A reports a token gap (a spec references a token not in the
catalogue, or an existing token has the wrong scope), run this skill to resolve. Reinforce: always
check linked-library variable collections, not just local. `getLocalVariableCollectionsAsync()`
returns only local, and library-published tokens won't be visible without checking linked collections.

---

## Moving an existing file onto this schema

Run this once per Foundation file whose variables predate the schema, in a session with the bridge,
and only with the designer. A variable cannot move between collections (`variableCollectionId` is
read-only), so a rename and a move are different operations.

1. **Read the live file.** `figma_get_variables` with linked libraries: every collection, mode,
   variable, its alias target, scopes and code syntax. Count bindings per variable
   (`figma_audit_design_system` or a `figma_execute` walk), so retired tokens are known to be unused.
2. **Build the mapping table** in `design/foundation-library/token-notes.md`: old name, old
   collection, new name, new collection, and a verdict, one of `rename` (same collection, new name),
   `move` (another collection), `merge` (two old tokens become one), `new` or `retire`. The designer
   approves the table before anything is written.
3. **Collections.** Rename the ones that survive to the schema's names (`Primitive`,
   `Semantic · Colour`…) and their modes (`Light`, `Dark`; `Lg`, `Md`, `Sm`); create the missing ones
   with their modes.
4. **Renames.** `figma_rename_variable` for each `rename` row. IDs and bindings survive, so
   components and screens follow with no rebinding.
5. **Moves and merges**, which cannot keep the ID:
   1. create the new variable in its target collection, with its values or aliases for every mode;
   2. point the old variable at it (each mode aliases the new one), so everything still bound to the
      old one renders the same;
   3. rebind components and styles from the old variable to the new one (`setBoundVariable` per
      field, and `textStyle.setBoundVariable` for styles), then confirm with `figma-audit` that
      nothing still binds the old one;
   4. leave the old variable, aliased, through one publish, so consuming files can update first;
      delete it in the next publish.
6. **Metadata.** Set scopes, description and Web code syntax on every variable (bulk through
   `figma_import_tokens` from a DTCG file built from the mapping table, dry-run first).
7. **Publish in order**: Foundation, then Icons, then Components, each after its own audit; working
   files accept the library updates.
8. **Hand off to Develop**, an `action`, since code that uses an old CSS name breaks:
   `scripts/handoff file --to develop --ref <TKN IDs> --what "token schema migrated: re-pull tokens
   and rename the CSS custom properties per the mapping table in token-notes.md"`. Develop's
   `design-component-library` re-pulls and renames.

---

## Checklist when adding a new token

1. Does it exist already? Check with `figma_get_variables` first.
2. Which tier? A raw value → `primitive/`; a purpose → `semantic/` (alias a primitive); a component's
   own dial → `component/` (alias a semantic token).
3. Which collection? The one whose modes vary it (see the collection table).
4. Name it by the grammar and the name tree; set scopes, description and Web code syntax.
5. Set values for ALL modes in the collection.
6. Verify alias chains: semantic → primitive, component → semantic or primitive.
7. Update any components that should use the new token.
8. Note the change and why in `product-context/design/foundation-library/token-notes.md`.

A **revision** to an existing token also propagates, once the designer approves it: trigger the Develop
harness's `design-component-library` Phase B so the code mirror re-pulls; re-run `figma-audit` on the
components that use the token next session; and tell `design-prototype` its screens may show visual
drift.
