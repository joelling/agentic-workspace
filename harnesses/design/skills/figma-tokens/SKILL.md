---
name: figma-tokens
description: >
  Creates and revises Figma variables in the 3-level token system (primitive, semantic, component)
  across the numbered collections, and the text, effect and grid styles bound to them. Triggers on:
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

## Token architecture — 3 levels

```
Level 1 (Primitives)  --> raw values, static across modes OR inverted for light/dark
Level 2 (Semantic)    --> alias to primitives, purpose-named
Level 3 (Component)   --> alias to semantics OR primitives, component-specific
```

### Alias chain rule

- Semantic tokens MUST alias to primitives. Never raw values at semantic level.
- Component tokens MUST alias to semantic or primitive tokens. Never raw values at component level.
- Primitives hold the only raw values in the entire system.

### Token resolution fallback chain

When binding a value to a component property, resolve tokens in this order:

1. **Component token** — e.g. `stroke_component_tokens/stroke_button` → use if it exists.
2. **Semantic token** — e.g. `color_button-bg/default` → use if no component token covers the case.
3. **Primitive token** — e.g. `Colour Styles/Primary Colour/Blue/Blue 60` → last resort before raw values.

If none exists at any level, **create the token first** (at the appropriate level), then bind it.
Never skip levels to use a raw value.

---

## Variable collections

| # | Collection | Purpose | Modes | Types |
|---|---|---|---|---|
| 01 | Colour Styles | Primitive colour scales | Light Mode, Dark Mode | COLOR |
| 02 | Colour Tokens | Semantic + component colour aliases | Light Mode, Dark Mode | COLOR |
| 03 | Spacing | Responsive spacing scale | Lg, Md, Sm | FLOAT |
| 04 | Typography | Font primitives + semantic sizes + line heights + density | Lg, Md, Sm | FLOAT, STRING |
| 05 | Icon Sizes | Icon dimension tokens | Sm, Md, Lg | FLOAT |
| 06 | Motion | Durations and easings, as documentation for code export | Single mode | STRING |
| 09 | Radius | Primitive sizes + component tokens | Single mode | FLOAT |
| 10 | Stroke | Primitive widths + component tokens | Single mode | FLOAT |
| 11 | Elevation | Scrim/shadow colours + opacity tokens | Light Mode, Dark Mode | COLOR, FLOAT |

> Collections 07 and 08 are reserved. The numbering is the convention; a project adds only the
> collections it needs.

---

## Naming conventions

### 01 Colour Styles (Primitives)

Pattern: `Colour Styles/{Category}/{Hue}/{Hue} {Step}`

```
Colour Styles/Primary Colour/Blue/Blue 60
Colour Styles/Neutral Colour/Grey/Grey 100
Colour Styles/Semantic/Red/Red 50
Colour Styles/Secondary Colour/Teal/Teal 30
Colour Styles/Illustration/Purple/Purple 20
```

**Categories:** Primary Colour, Neutral Colour, Secondary Colour, Semantic, Illustration.
**Steps:** 10, 20, 30, 40, 50, 60, 70, 80, 90, 100 (plus occasional 5 and White).
**Light/Dark inversion:** step values invert between modes. Blue 100 in Light = Blue 10 in Dark.

### 02 Colour Tokens (Semantic)

Pattern: `color_{context}/{role}`. They all alias to Colour Styles primitives.

```
color_text/primary            color_button-bg/primary_default
color_text/secondary          color_button-bg/primary_hover
color_text/disabled           color_button-bg/primary_active
color_text/reverse_primary    color_button-bg/primary_disabled
color_link/default            color_button-text/primary_default
color_link/hover              color_button-outline/primary_default
color_border/default          color_field/default
color_border/strong           color_field/disabled
color_icon/default            color_support/error
color_icon/secondary          color_support/warning
color_icon/disabled           color_support/success
color_icon/interactive        color_support/info
color_icon/inverse            color_layer/01
color_icon/success            color_layer/02
color_icon/warning            color_layer/overlay
color_icon/error              color_focus/default
color_tag/bg_blue             color_tag/text_blue
color_miscellaneous/divider
```

**Contexts:** text, link, button-bg, button-text, button-outline, border, field, icon, support,
layer, focus, tag, miscellaneous. **States embedded in name:** default, hover, active, disabled,
reverse_*.

#### color_icon/* — icon token roles

| Token | Role |
|---|---|
| `color_icon/default` | Primary icon colour |
| `color_icon/secondary` | Supporting / less-emphasis icons |
| `color_icon/disabled` | Disabled-state icons |
| `color_icon/interactive` | Clickable / active icons |
| `color_icon/inverse` | Icons on inverted backgrounds |
| `color_icon/success` | Confirmation / success icons |
| `color_icon/warning` | Warning icons |
| `color_icon/error` | Error / destructive icons |

> Consumed by the Icons & Illustrations DLS. Ensure these exist before building icon components.

### 03 Spacing

Two tiers: a **primitive scale** and the **parent/child layout semantics** that alias onto it.

**Primitive scale**: `spacing_size_{N}` (2, 4, 8, 12, 16, 24, 32, 40, 56 …).
**Modes = responsive breakpoints (Lg, Md, Sm):** values decrease at smaller breakpoints
(e.g. `spacing_size_56` → 56 at Lg, 40 at Md, 32 at Sm).

**Parent/child layout semantics**: the six tokens that drive the parent → child → grandchild layout
model (see `harnesses/design/skills/figma-screen-compose/layout-model.md`). Each is a **semantic alias** onto a primitive. Every
layout frame in every screen binds its gap/padding to one of these (or `spacing_size_0`), never to a
raw number:

| Token | Aliases → | Governs |
|---|---|---|
| `spacing/parent gap` | a primitive step | gap between `child` blocks inside `parent` |
| `spacing/parent padding` | a primitive step | `parent` padding (all sides) **and** each content `child`'s vertical (T/B) padding |
| `spacing/child gap` | a primitive step | gap between items inside a `child` |
| `spacing/child padding` | a primitive step | a content `child`'s horizontal (L/R) padding |
| `spacing/grandchild gap` | a small primitive | gap inside a `grandchild` tight cluster — tightest tier, **either axis** (a text stack or an action row) |
| `spacing/grandchild padding` | `spacing_size_0` | a `grandchild`'s padding — clusters add no inset |

Tune the two base primitives so `parent padding + child padding` = the intended horizontal content
inset and `2 × parent padding` = the intended vertical rhythm. Because they are aliases, retuning one
primitive re-spaces every screen at once. (Worked example of a tuned set: parent gap → `spacing/0`, parent padding →
`spacing/10`, child gap → `spacing/14`, child padding → `spacing/14`, grandchild gap → `spacing/8`,
grandchild padding → `spacing/0`; live values in Figma + code, layout model in `foundation-library/FOUNDATION.md`.)

### 04 Typography

Split into sub-groups within one collection. Modes = Lg, Md, Sm (responsive).

**Primitives (rem base):** `_rem/0.625rem` (10px) … `_rem/3.5rem` (56px). The full ladder is
0.625/0.75/0.875/1/1.125/1.25/1.5/1.75/2/2.25/2.75/3.5 rem.

**Header sizes** (alias `_rem/`): `font-header/header-size_{44,36,28,24,20,18}`.
**Body sizes:** `font-body/body-size_{18,16,14}`. **Caption:** `font-caption/caption-size_{12,10}`.

**Line height (per-size, direct px):** `Line height Header/line-height_header_{44…18}`,
`Line height Body/line-height_body_{18,16,14}`, `Line height Caption/line-height_caption_{12,10}`.

**Line-height density (multiplier, never bound):**
`line-height-density/{narrow(1.1), balanced(1.25), spacious(1.4), compact(1.15)}`, the multipliers
used to derive the per-size px line heights above (see *Modular typography system*).
**Paragraph spacing:** `paragraph-spacing/{xs(0), sm(8), md(16)}`.
**Character spacing:** `letter-spacing/{none(0), tight(1), wide(2)}`.

**Typeface (STRING):** `typeface/family-sans "<Sans>"`, `typeface/family-mono "<Mono>"`.
**Font weight (STRING):** `font-weight/{300 "Light", 400 "Regular", 500 "Medium", 600 "SemiBold"}`.

### 05 Icon Sizes

Modes: Sm, Md, Lg. The collection holds 6 FLOAT variables in total.

### 09 Radius (two tiers, single-mode)

Primitive `radius-size/radius_size_{xs,sm,md,lg,full}` (alias to Typography `_rem/` primitives);
semantic `radius-semantic/{interactive,container,surface,full}`; component
`radius-tokens/radius_{button(full),card(md),backdrop(lg),field(xs),tag(sm)}`.

### 10 Stroke (two tiers, single-mode)

Primitive `stroke_width/stroke_width_{thin(0.5),medium(1),thick(2)}`; component
`stroke_component_tokens/stroke_{component}`.

### 11 Elevation (Light/Dark)

`Scrim Surface/Scrim Colour` (semi-transparent black light / white dark),
`Scrim Surface/Shadow Colour`, `Scrim Surface/Shadow Colour Strong`;
opacity `opacity/{disabled(0.4), hover(0.08), pressed(0.12), scrim(0.5)}`.

---

## Modular typography system

A text style is never a bundle of literal values. It is a **composition of independent tokens**,
one per field, bound in Figma (see *Binding text styles to variables*). Each token axis can grow or
change on its own, and every style built from it follows.

| Field | Bound to | Token pattern (example) | Type |
|---|---|---|---|
| Family | a typeface token | `typeface/family-{role}` (`typeface/family-sans`) | STRING |
| Weight | a weight token holding the Figma style name | `font-weight/{name}` (`font-weight/medium` → `"Medium"`) | STRING |
| Size | a per-category size token | `font-{category}/{category}-size_{N}` (`font-body/body-size_16`) | FLOAT |
| Line height | a per-size pixel token | `Line height {Category}/line-height_{category}_{N}` | FLOAT (px) |
| Paragraph spacing | a spacing step | `paragraph-spacing/{step}` | FLOAT |
| Letter spacing | a per-size pixel token, or left static | `letter-spacing/{name}` | FLOAT (px) |

**Density is a rule, not a bound field.** A density tier (narrow, balanced, spacious…) is the
multiplier you use to *derive* each size's pixel line-height token, for example size × 1.25 rounded
to the spacing grid. The multiplier itself is never bound to a style, because a bound line height
resolves as pixels.

**How one style is composed.** A style named `{Category}/{Weight} {Size}` resolves every field to a
token:

```
Body/Medium 16
  fontFamily       ← typeface/family-sans
  fontStyle        ← font-weight/medium
  fontSize         ← font-body/body-size_16
  lineHeight       ← Line height Body/line-height_body_16  (derived: 16 × balanced density)
  paragraphSpacing ← paragraph-spacing/{step}
  letterSpacing    ← static, or a per-size px token
```

**Why it scales.** The style set is the product of the axes the product needs:

- add a size token and create its styles in the weights that use it; nothing else changes;
- change a weight token's style name and every style of that weight follows;
- swap `typeface/family-sans` and every sans style re-flows at once;
- the size and line-height tokens carry the responsive modes (Lg, Md, Sm), so styles need no
  breakpoint copies.

Create only the combinations the product uses; the naming and the binding are the convention, the
list is the project's.

---

## Contrast-anchored colour system

Each step has a defined WCAG contrast ratio against white. Steps at the same position across ALL
hues maintain ratios within a narrow variance, so swapping Blue 60 for Teal 60 preserves
accessibility.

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

## Mode strategy

| Domain | Modes | Strategy |
|---|---|---|
| Colour (01, 02) | Light, Dark | Value inversion — step 100 light = step 10 dark |
| Spacing (03) | Lg, Md, Sm | Responsive — values scale down |
| Typography (04) | Lg, Md, Sm | Responsive — sizes scale down |
| Icon Sizes (05) | Sm, Md, Lg | Size variants |
| Radius (09) | Single | Not responsive |
| Stroke (10) | Single | Not responsive |
| Elevation (11) | Light, Dark | Shadow/scrim colour inversion |

---

### 06 Motion (single-mode, STRING)

`motion-duration/{instant,fast,normal,slow}` and `motion-easing/{ease-out,ease-in,ease-in-out}`.
Motion is STRING because Figma variables cannot store durations or easing curves; the values document
intent and feed code-export tooling. An example set:

```
motion-duration/instant   "100ms"      motion-easing/ease-out    "cubic-bezier(0.0, 0.0, 0.2, 1)"
motion-duration/fast      "200ms"      motion-easing/ease-in     "cubic-bezier(0.4, 0.0, 1, 1)"
motion-duration/normal    "300ms"      motion-easing/ease-in-out "cubic-bezier(0.4, 0.0, 0.2, 1)"
motion-duration/slow      "500ms"
```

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
| `fontFamily` | **STRING** | `typeface/family-*` | value = exact family name, e.g. `"<Sans>"` |
| `fontStyle` | **STRING** | `font-weight/*` | value = exact Figma **style name** — `"Regular"`, `"Medium"`, `"Bold"`, `"Semi Bold"` — **NOT** a number |
| `fontSize` | FLOAT | `font-*/*-size_*` | px value; binds cleanly |
| `lineHeight` | FLOAT | see caveat | ⚠️ resolves as **absolute PIXELS** when bound |
| `letterSpacing` | FLOAT | see caveat | ⚠️ resolves as **absolute PIXELS** when bound |
| `paragraphSpacing` | FLOAT | `paragraph-spacing/*` | px value; binds cleanly |

**Weight is a STRING, never a FLOAT.** `setBoundVariable('fontStyle', v)` throws
`variable of resolved type 'FLOAT' cannot be bound to 'fontStyle'` if `v` is numeric. The
`font-weight/*` variables must therefore hold the **Figma style-name string** ("Regular" / "Medium" /
"Semi Bold" / "Bold"). Keep the numeric CSS weight (400/500/600/700) as a code-side mapping in the
DTCG export, not as the Figma variable value. This is why the naming convention lists `font-weight/*`
as STRING.

**Bound `lineHeight` and `letterSpacing` resolve as absolute PIXELS**, not as a multiplier / em /
percent. Binding a multiplier line-height variable (`1.5`) yields `1.5px`; binding an em tracking
variable (`0.14`) yields `0.14px`. Both are visually broken. To make line-height / letter-spacing
cascade, model them as **per-size pixel** tokens (the `Line height <Category>/line-height_*` px
convention) and bind those. Otherwise **leave line-height and letter-spacing static** and bind only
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

Create one text style per combination the product uses, named `{Category}/{Weight} {Size}`
(categories such as Header, Body, Caption, Overline, Numbers), with `figma.createTextStyle()`, then
bind every field as the modular system above describes. `<Sans>` and `<Mono>` stand for the
project's families, which come from its visual language; load every weight before creating styles.

### Effect styles

Via `figma.createEffectStyle()`. Shadow colours reference 11 Elevation variables when they exist.
An example set, to adapt per project:

| Style name | Type | Blur | Offset (x,y) | Spread | Color |
|---|---|---|---|---|---|
| `Floating Shadow` | DROP_SHADOW | 40 | 4, 4 | 0 | rgba(0,0,0,0.3) |
| `Elevated Shadow` | DROP_SHADOW | 20 | 4, 4 | 0 | rgba(0,0,0,0.15) |
| `Material Shadow` | DROP_SHADOW | 8 | 4, 4 | 0 | rgba(0,0,0,0.05) |
| `Scrim Surface` | BACKGROUND_BLUR | 5 | — | — | — |

### Grid styles

Via `figma.createGridStyle()`, one per breakpoint the product uses. An example set:

| Style name | Type | Count | Gutter | Margin | Alignment |
|---|---|---|---|---|---|
| `Desktop grid` | COLUMNS | 12 | 24 | 48 | STRETCH |
| `Tablet portrait grid` | COLUMNS | 8 | 20 | 32 | STRETCH |
| `Mobile grid` | COLUMNS | 4 | 8 | 16 | STRETCH |

### Paint Styles

Make colours discoverable via the picker. Naming `{Category}/{Hue}/{Hue} {Step}` (matches Colour
Styles variable naming). Create via `figma.createPaintStyle()` on demand per hue as documentation
pages are built. Text and effect styles are higher priority than paint styles, because the full ~90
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
"Light Mode" or "Lg").

### Workflow

1. Create the collection.
2. Rename the default mode.
3. Add additional modes.
4. Batch-create all variables with raw values for the first mode.
5. Batch-update variables to set values for additional modes.
6. For semantic/component tokens, batch-update to set alias references.

---

## Triggers from figma-screen-compose

When `figma-screen-compose` Phase A reports a token gap (a spec references a token not in the
catalogue, or an existing token has the wrong scope), run this skill to resolve. Reinforce: always
check linked-library variable collections, not just local. `getLocalVariableCollectionsAsync()`
returns only local, and library-published tokens won't be visible without checking linked collections.

---

## Checklist when adding a new token

1. Does it exist already? Check with `figma_get_variables` first.
2. Which collection? Match by domain (colour, spacing, typography, radius, stroke, elevation, motion).
3. Which level? Raw value → Primitive (L1); purpose/role → Semantic (L2, alias a primitive);
   component-specific → Component (L3, alias semantic or primitive).
4. Follow the naming convention exactly.
5. Set values for ALL modes in the collection.
6. Verify alias chains: semantic → primitive, component → semantic or primitive.
7. Update any components that should use the new token.
8. Note the change and why in `product-context/design/foundation-library/token-notes.md`.

A **revision** to an existing token also propagates, once the designer approves it: trigger the Develop
harness's `design-component-library` Phase B so the code mirror re-pulls; re-run `figma-audit` on the
components that use the token next session; and tell `design-prototype` its screens may show visual
drift.
