---
name: figma-docs
description: >
  Creates and maintains design system documentation pages within DLS Figma files and optionally
  generates Storybook stories for coded-component documentation. Handles documentation page layout,
  token visualization, component usage guides, and design rationale pages following the standard DLS
  documentation template. Triggers on: "document component", "create docs page", "design system
  docs", "storybook", "documentation page", "token documentation", "usage guide", "component docs",
  "visualize tokens", "document the design system", "docs page", or when a new foundation topic needs
  a documentation page in the DLS file. Sub-skill of design-foundation-library (Phase A initial docs;
  Phase B continuous docs as new tokens/components are published).
---

# Design System Documentation

> **Required reading:** before any `figma_execute` call, follow `_figma-api-rules.md`.
> **Write-scope:** optional Storybook stories land under `product-context/design/prototype/stories/`.
> The Figma documentation pages live in the DLS files.

Documentation lives in two places. **Figma DLS files** hold visual documentation for designers.
**Storybook** optionally holds interactive documentation for developers. The code side of Storybook
is the Develop harness's surface, so this skill only emits stories into the design context when
asked.

---

## Bootstrap sequence (run this first)

Before any topic documentation page can be built, the Documentation page's shared components must
exist. This is a one-time setup per DLS file. If the `↳ Documentation ✅` page already has
components, skip to the relevant topic-page section.

### Step 0 — Build the Documentation page component library

On the `↳ Documentation ✅` page, create these shared component sets in order (later ones may nest earlier ones).

#### 1. Artboard Header (most critical — every page depends on it)

**Component set name:** `Artboard header` — **Variants:** `Size` (Small, Large) × `Style` (Light,
Dark) = 4 variants.

| Property | Type | Default | Purpose |
|---|---|---|---|
| `Title text` | TEXT | "Title" | Main page title (display size) |
| `Desc. text` | TEXT | "Description" | Subtitle / description |
| `Project text` | TEXT | "<Project> Design System" | Project name (small, top) |
| `Type text` | TEXT | "Type" | DLS file-type label |
| `Show token` | BOOLEAN | true | Show/hide token-prefix code block |
| `Show desc.` | BOOLEAN | true | Show/hide description |
| `Show type` | BOOLEAN | true | Show/hide type label |
| `Show project` | BOOLEAN | true | Show/hide project name |

**Large variant** (VERTICAL, padding T:480 R:320 B:320 L:320): `Title + Icon` (HORIZONTAL, FILL,
SPACE_BETWEEN, gap 320) → Title text (display) + themed icon square (~150×150); `Project` text;
`token` frame (VERTICAL, padding T:64 B:64) showing the token prefix (e.g. `color_light__`).
**Small variant** (VERTICAL, compact bar ~274px): project + title + type single-line, description below.

#### 2. Section Header

**Component set name:** `Section header` — **Variants:** `Status` (Done, WIP) × `Size` (Large,
Small) = 4 variants.

| Property | Type | Default |
|---|---|---|
| `Show Col-1 Header` … `Show Col-3 Header` | BOOLEAN | true |
| `Show Col-1 Subheader` … `Show Col-3 Subheader` | BOOLEAN | true |

**Large variant** (HORIZONTAL, gap 64): `3-col sections` frame (FILL, VERTICAL) → Row 1 Headers
(3× toggleable), Row 2 Subheaders (3× toggleable), Row 3 Body text (3× `Col text`, VERTICAL, gap 8);
`Status` frame (HUG): ✅ (Done) or 🚧 (WIP), fontSize 96. **Usage:** hide Col-2/Col-3 for 1- or
2-column layouts; body text columns always present (leave empty for unused). **Small variant:** same
3-column structure, smaller type scale.

#### 3. _Colour Details (published — for cross-file use)

**Component set name:** `_Colour Details` — **Variants:** `Size` (Small, Medium, Large) × `Shade`
(Dark, Light) = 6 variants.

| Size | Dimensions | Shows | Use case |
|---|---|---|---|
| Small | 200×120 | Name + hex | Semantic token tables (compact swatch) |
| Medium | 400×320 | Name + hex + contrast ratio | Secondary references |
| Large | 992×420 | Name + hex + token-ref label (NYI) + contrast ratio | Primitive palette docs |

**Large variant** (VERTICAL, gap 32, FILL horizontal, FIXED height 420): `Color Info` (VERTICAL,
FILL, HUG) → `Colour Title` (HORIZONTAL, FILL): Name (e.g. "Blue 100", fontSize 48, FIXED) + `Type`
(e.g. "NYI"/token ref, fontSize 24, FILL); `Hex colour` (e.g. "#001729", fontSize 40, HUG);
`Contrast Ratio` (HORIZONTAL, HUG, gap 4): contrast icon (52×52) + ratio (e.g. "18.18", fontSize 40).
**Background fill:** applied to the component frame, bound to the colour variable. `Shade=Dark` =
light text on dark fill; `Shade=Light` = dark text on light fill.

#### 4. Dimension (published)

**Component set name:** `Dimension` — **Variants:** `Variant` (Left, Right, Top, Bottom) × `Size`
(Sm, Md, Lg) = 12 variants. Measurement annotation with a bracket indicator and a value/label.

| Size | Shows | Use case |
|---|---|---|
| Sm | Raw value number (fontSize 12) + bracket | Compact inline measurements |
| Md | Token-name tag instance + bracket | Token-reference annotations below swatches |
| Lg | Large value number (fontSize 24) + bracket | Prominent measurements |

Direction variants control which way the bracket points (Bottom = bracket above/label below; Top =
inverse; Left/Right = vertical bracket with horizontal label).

#### 5. Note (published)

**Component set name:** `Note` — **Variants:** `Property 1` (Bottom, Left, Right, Top) = 4 variants.
Pointer annotation: a line with a node endpoint leading to a label + token tag. **Right variant**
(HORIZONTAL, gap 8): pointer line (circle endpoint 13×13 + line + end cap); Note content (VERTICAL,
gap 8): "Note" label (fontSize 14) + token-tag instance.

#### 6. Other shared components

| Component set | Purpose | Variants |
|---|---|---|
| `Dashboard thumbnail` | Cover page thumbnails | 18 (light/dark × aspect ratios) |
| `Label` (Tags) | Label/tag components | 60+ (categories, colours) |
| `Ticket reference` | Issue/ticket reference card | 1 |
| `Documentation grid` (Table) | Table template | 1 component, 23 children (header + rows) |
| `Acceptance criteria` (Checklist) | Review checklist | 1 component, 25 children |
| `Note card` | Annotation card with callout | 2 (direction) |
| `Feature` | Feature metric card | 10 |
| `IA Level` | IA depth indicator | 16 |

---

### Topic-specific documentation components (`_` prefix)

Each topic page creates its own hidden component set for topic-specific visualisation, living on the
topic page (NOT the Documentation page), using the `_` prefix.

**`_` prefix convention:** underscore = scoped to this page, not for cross-file use; doesn't appear
in the published Assets panel. Period (`.`) prefix is reserved for sub-components nested in other
components.

| Component set | Topic page | Visualises |
|---|---|---|
| `_Colour tokens` | Colour | Colour swatches (Color × Value) — semantic token tables |
| `_Font size` | Typography | Font-size specimen rows per style |
| `_spacing size` | Spacing | Spacing token rows (visual bar + label tag) |
| `_radius size` | Radius | Radius visualisation circles/rectangles |
| `_radius tokens` | Radius | Radius component-token visualisation |
| `_stroke width` | Stroke | Stroke-width line samples |
| `_stroke component` | Stroke | Stroke component-token visualisation |

**Build order:** create topic-specific component sets FIRST on each topic page (staging area, far
left). Then build the documentation artboard using instances of both shared components (from the
Documentation page) and topic-specific components. **Exception:** `_Colour Details`, `Dimension`, and
`Note` live on the Documentation page because they're reused across topic pages and DLS files.

---

## Figma documentation pages

### Page layout template

Every documentation page uses a single artboard frame containing a header instance followed by
"Child" section frames.

```
Artboard Frame (VERTICAL, 0 gap, hug height)
├── Artboard Header INSTANCE (Size=Large, Style=Light or Dark)
│   └── Set: Title, Description, Project name, token prefix
├── Child (VERTICAL, padding L:240 R:240 T:100 B:100, gap 80, FILL horizontal)
│   ├── Section Header INSTANCE (Status=Done or WIP, Size=Large)
│   │   └── Set: 1–3 column headers, subheaders, body text
│   └── Content (varies by topic — swatch grids, tables, etc.)
├── Child ...
└── Child ...
```

### Layout specifications

| Element | Layout | Padding (T/R/B/L) | Gap | Width | Height |
|---|---|---|---|---|---|
| Artboard frame | VERTICAL | 0/0/0/0 | 0 | FIXED (artboard width) | HUG |
| Artboard Header (Large) | VERTICAL | 480/320/320/320 | 0 | FILL | HUG |
| Child section | VERTICAL | 100/240/100/240 | 80 | FILL | HUG |
| Section Header (Large) | HORIZONTAL | 0 | 64 | FILL | HUG |
| 3-col sections | VERTICAL | 0 | 0 | FILL | HUG |
| Header/Subheader/Body rows | HORIZONTAL | 0 | 64 | FILL | HUG |
| Col text (body column) | VERTICAL | 0 | 8 | FILL | HUG |

**Artboard width:** typically 4800–5300px. Header and child frames use FILL horizontal to stretch.

### Status convention

✅ = complete and reviewed; 🚧 = in progress. Status appears in three places: page name
(`↳ Typography ✅`), Section Header component (`Status=Done`/`WIP`), and inline within content per
sub-section where needed.

---

## Documentation page types

### Foundation topic pages

For each topic (Colour, Typography, Spacing, Grid, Radius, Stroke, Elevation, Motion): Artboard
Header (title, icon, token-prefix block); Overview (what it covers, rationale); Token table (all
tokens with names, values per mode, aliases); Visual examples (swatches/type specimens/spacing
scale); Usage guidelines (do's and don'ts); Accessibility notes (contrast ratios, minimum sizes).

### Colour documentation specifics

Two separate artboards: primitives and semantic tokens.

**Artboard 1: Colour Styles (primitives).** Sections per category (Primary, Neutral, Secondary with
per-hue sub-sections, Semantic with Danger/Warning/Success). Each hue scale shown in rows of 4
`_Colour Details` (Size=Large) instances: steps 100→70 row 1, 60→30 row 2, 20→10 row 3; below each
row a `Dimension` (Variant=Bottom) annotation showing the token-reference name or "NYI". `Shade=Dark`
for steps 60+, `Shade=Light` for 50 and below. Write **project-specific** rationale per category. Do
NOT copy reference text verbatim.

**Artboard 2: Colour Tokens (semantic).** Header (Title="Colour Tokens", Desc="Light"/"Dark",
token="color_light__"); Parent (HORIZONTAL, FILL, gap 80) with columns per context (Text, Link,
Button…). Each Section (VERTICAL, gap 40): section header (`_Text Description` + ✅/🚧) + table (header
row Token | Role | Value; data rows: code block | role text | `_Colour tokens` instance Small).
Create both Light and Dark artboards, with the same token names and different resolved values.

### Icon documentation page (Icon Fundamentals)

Grid & keyline reference (24px canvas, active-area zones, key shapes); size-scale table (16–48px, use
cases, Foundation token refs); style guide (Line vs Fill vs Graphic); colour-token map (`color_icon/*`
with light/dark swatches); category index (categories with counts + example icons); naming convention
(`Icon/{Category}/{Name}`). Each section follows the standard Child Section template.

### Icon category pages (Line, Fill, Graphic)

Artboard Header (title + style name + count); section per category (Action, Navigation,
Communication, Status, Content, Interface) with a section header (name + count + ✅/🚧) and an icon
grid (HORIZONTAL, wrap, gap 24; each cell VERTICAL, gap 8: icon + name label).

### Illustration documentation pages

Each tier (Spot, Feature, Hero): Artboard Header (tier, dimensions, use cases); usage guidelines;
colour palette (constrained, with token refs); light/dark comparison; component gallery (canonical
size); size variants.

### Component documentation pages

For each published component: showcase (all variants); properties table (name, type, options,
default); token bindings; states (all interactive states); usage guidelines; anatomy (labelled diagram).

---

## Storybook integration (optional)

When the project has a coded prototype with a component library, optionally generate Storybook
stories into the design context (the canonical code-side stories belong to the Develop harness):

### Story file structure
```
product-context/design/prototype/stories/
├── foundations/   (Colors, Typography, Spacing, Icons .stories.{js|tsx})
├── components/    ([ComponentName].stories.{js|tsx})
└── pages/         ([PageName].stories.{js|tsx})
```

### Story generation rules
- Each component → one story file, multiple stories (one per variant/state).
- Foundation stories visualise token values as rendered examples.
- Stories include controls matching Figma component properties.
- Stories reference the same token values as Figma (single source of truth).

---

## Process

1. **Identify what needs documentation.** Check the inventory for components/tokens without docs pages.
2. **Create or update the Figma documentation page** using the layout template. Tools:
   `figma_create_child` (frames), `figma_set_text` (content), `figma_instantiate_component`
   (reusable doc components), `figma_set_fills` with variable references (colour swatches).
3. **Update page status.** Change the page-name suffix 🚧 → ✅ when complete.
4. **Optionally generate Storybook stories** if the project has a prototype with a component library.

---

## Rules

- Every published token collection MUST have a documentation page in its DLS file.
- Every published component SHOULD have documentation (prioritize complex/frequent ones).
- Documentation pages use the standard layout template, not freeform layouts.
- All values shown must reference actual tokens (no hardcoded display values).
- Keep documentation in sync. When tokens or components change, update their docs page.
- Storybook stories are optional but recommended for projects with coded prototypes.
- **Write project-specific descriptions.** Section body text describes the role, rationale, and
  usage guidelines for THIS project's design system. Do not copy reference text. The skill codifies
  STRUCTURE and COMPONENT PATTERNS, not content.
- **`_Colour Details`, `Dimension`, and `Note` are published components.** They live on the
  Documentation page for cross-file use. All other `_`-prefixed components are page-scoped, not published.
- **Section Header replaces raw `_Text Description` frames.** Always instantiate the Section Header
  component set rather than building headers manually. Use its booleans for 1-/2-/3-column layouts.
