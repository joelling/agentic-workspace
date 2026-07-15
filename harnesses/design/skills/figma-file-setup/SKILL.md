---
name: figma-file-setup
description: >
  Sets up Figma files using the 3-file DLS architecture (Foundation, Icons & Illustrations,
  Components) plus per-sprint working files. Use whenever starting a new project, creating a new
  DLS or working file, or when a file is missing the standard page structure. Triggers on: "new
  project", "set up file", "create file structure", "new figma file", "start project", "initialize
  file", "file setup", "DLS setup", "design library setup", or when opening a blank Figma file for
  the first time. Also use when the user wants to know what files/pages a project should have, or
  when reorganising an existing file. Shared sub-skill: design-foundation-library Phase A invokes
  it for the three DLS files; design-screen-compose invokes it for sprint working files.
---

# Figma File Setup

> **Required reading:** before any `figma_execute` call, follow `_figma-api-rules.md`.
> **Write-scope:** any persisted state or reference this skill writes lands under
> `product-context/design/foundation-library/` (DLS state) or `product-context/design/figma/`
> (working-file references) — never elsewhere.

## 3-File DLS Architecture

Every project uses three Design Language System (DLS) files plus one or more working files:

| File | Name pattern | Purpose |
|---|---|---|
| **Foundation** | `Foundation – <Project> DLS` | All variables, styles, colour/grid/typography/spacing/radius/stroke/elevation/motion documentation |
| **Icons & Illustrations** | `Icons & Illustrations – <Project> DLS` | Icon sets, illustration assets |
| **Components** | `Components – <Project> DLS` | UI components (atoms → templates) |
| **Working File** | `<Project> — Working` (or `<Project> — Sprint NN`) | Active design canvas — screens, flows, exploration |

`<Project>` is a generic placeholder — substitute the engagement name; the 3-file *structure* is
the convention. **One source of truth for tokens:** variables live in Foundation DLS only; the
Components and Icons files consume Foundation as an enabled library; working files enable all three.

---

## Library-first initialization path

When starting a new project, create files in this order:

1. **Create Foundation DLS** — set up all 8 variable collections via `figma-tokens`.
2. **Create Icons & Illustrations DLS** — enable Foundation as a library.
3. **Create Components DLS** — enable Foundation as a library.
4. **Create Working file** — enable all three DLS libraries.
5. Only then begin screen design.

---

## Foundation DLS — sequential build order

Build the Foundation DLS in a specific sequence. Each step is a prerequisite for the next. Do NOT
skip or reorder.

```
Step 1: Create the file and all pages (this skill)
Step 2: Create 8 variable collections (figma-tokens Phase 1)
Step 3: Create Figma Styles — text styles, effect styles, grid styles (figma-tokens Phase 2)
Step 4: Build Documentation page component library (figma-docs bootstrap)
Step 5: Build topic-specific documentation pages (figma-docs topic pages)
Step 6: Initialize inventory (figma-inventory)
Step 7: Publish the file as a library
```

**Why this order matters:**
- Documentation pages require shared components from Step 4 (Artboard header, etc.).
- Topic documentation pages require variables from Step 2 to bind swatch colours.
- Inventory initialization (Step 6) records what was published in Step 7.
- Figma Styles (Step 3) must exist in Foundation before they can be referenced.

### State persistence for long builds

Foundation DLS builds span 20–100+ `figma_execute` calls across potentially multiple sessions. To
survive context truncation and session breaks, persist build state to disk.

**State file:** `product-context/design/foundation-library/foundation-build-state.json`

```json
{
  "fileKey": "abc123",
  "currentStep": 3,
  "completedSteps": [1, 2],
  "entities": {
    "pages": { "Cover Page": "0:1", "Documentation": "4:3770" },
    "collections": { "01_Colour Styles": "VariableCollectionId:..." },
    "styles": { "textStyleCount": 27, "effectStyleCount": 4, "gridStyleCount": 3 },
    "docComponents": { "Artboard header": "5:355", "Section header": "84:6711" }
  },
  "lastUpdated": "<ISO-8601 timestamp>"
}
```

**On session start:** read the state file. If it exists, skip completed steps and resume from `currentStep`.

**After each step:** write the updated state file with new entity IDs and bump `currentStep`.

**Resume protocol:** if starting a new session mid-build, run a read-only `figma_execute` scan to
verify the state file matches the actual file contents (pages, collections, styles exist).
Reconcile discrepancies before proceeding.

**Continuation prompt** (give to the user when resuming in a new chat):
> "I'm continuing a Foundation DLS build. File key: {fileKey}. Read
> `product-context/design/foundation-library/foundation-build-state.json` and resume from step {currentStep}."

---

## DLS file — page structure

All three DLS files follow the same page naming convention:

```
Cover Page
      ↳ Read me
      ↳ Documentation ✅
      ↳ Design Token Fundamentals ✅
——————————————
      ↳ {Topic} ✅        ← completed
      ↳ {Topic} 🚧        ← in progress
---
{Scratch pages}            ← no prefix, flat name
```

Status emojis: ✅ = complete, 🚧 = in progress.

### Page details (DLS files)

**Cover Page** — annotation frame (1440×900) with: project name (large heading), file-type label
(e.g. "Foundation DLS", "Components DLS"), date started, team / owner.

**↳ Read me** — project overview, usage instructions, contribution guidelines.

**↳ Documentation ✅** — houses reusable documentation components (see `figma-docs`).

**↳ Design Token Fundamentals ✅** — Foundation DLS only — visual reference for the token
architecture and alias chain.

**Topic pages** — each topic gets its own page with a status emoji. Foundation DLS topic pages, in
order, all starting 🚧:

```
      ↳ Colour 🚧
      ↳ Grid 🚧
      ↳ Typography 🚧
      ↳ Spacing 🚧
      ↳ Radius 🚧
      ↳ Stroke 🚧
      ↳ Elevation 🚧
      ↳ Motion 🚧
```

Update to ✅ via `figma-docs` as each page is completed.

**Scratch pages** — flat names, no arrow prefix. Temporary exploration not yet formalized.

---

## Icons & Illustrations DLS — file specification

This file contains all icon components and illustration assets. It consumes Foundation DLS as an
enabled library and publishes to working files and the Components DLS.

### Page naming convention

Same Foundation convention (6-space indent + ↳ prefix + status emoji):

```
Cover Page
      ↳ Read me
      ↳ Documentation ✅
——————————————
      ↳ Icon Fundamentals ✅
      ↳ Line Icons ✅
      ↳ Fill Icons ✅
      ↳ Graphic Icons 🚧
---
      ↳ Spot Illustrations 🚧
      ↳ Feature Illustrations 🚧
      ↳ Hero Illustrations 🚧
---
X
```

Separators (——————————————) divide icons from illustrations from scratch.

### Icon system

#### Grid and keyline system

All icons are drawn on a **24px canvas** (canonical size), aligned to `spacing_size_24` from
Foundation 03_Spacing.

| Zone | Size | Purpose |
|---|---|---|
| Canvas | 24×24px | Component frame size |
| Active area | 20×20px | 2px safe area each side |
| Optical center | visual, not metric | Icons must feel centered, not just be |

Key shape reference frames (not published — on the Fundamentals page):
- **Circle:** 20px diameter — round/cyclical concepts
- **Square:** 18×18px — UI controls and containers
- **Portrait rect:** 16×20px — vertical/directional metaphors
- **Landscape rect:** 20×16px — horizontal metaphors

#### Stroke weight

Bound to the Foundation token `stroke_width/stroke_width_medium` (1px) for 24px icons. At 16px use
`stroke_width/stroke_width_thin` (0.5px); at 32px+ use `stroke_width/stroke_width_thick` (2px).

#### Size scale

From the Foundation `05_Icon Sizes` collection (Sm/Md/Lg modes):

| Size | Use case | Grid base |
|---|---|---|
| 16px | Dense layouts, secondary indicators | `spacing_size_16` |
| 20px | Secondary actions, mobile UI | `spacing_size_16` + `spacing_size_4` |
| 24px | **Primary standard — all icons built here** | `spacing_size_24` |
| 32px | Feature sections, display | `spacing_size_32` |
| 40px | Large display, marketing | `spacing_size_40` |
| 48px | Hero/headline icons | `spacing_size_40` + `spacing_size_8` |

#### Icon styles

| Style | Usage | When to create |
|---|---|---|
| **Line** (outlined) | Default UI icons, high-density layouts | Always — primary style |
| **Fill** (solid) | Active/selected states, emphasis | When active-state differentiation is needed |
| **Graphic** | Marketing, empty states, feature callouts | When decorative complexity is needed |

#### Component naming

```
Icon/{Category}/{Name}
```

Categories follow usage patterns: `Icon/Action/` (add, delete, edit, upload, download),
`Icon/Navigation/` (arrow-left, chevron-down, home, menu), `Icon/Communication/` (email, phone,
chat, notification), `Icon/Status/` (check, warning, error, info, loading), `Icon/Content/`
(document, image, video, file, folder), `Icon/Interface/` (search, filter, sort, settings, close).
Hidden sub-components use a `.` prefix (e.g. `.IconStroke`, `.IconFill`) — they don't appear in Assets.

#### Component properties

| Property | Type | Values | Default |
|---|---|---|---|
| `size` | VARIANT | `sm` (16), `md` (20), `lg` (24), `xl` (32) | `lg` (24) |
| `color` | INSTANCE_SWAP or fill variable | bound to `color_icon/*` token | `color_icon/default` |

Do NOT create separate components per size — use the `size` variant on a single component. Icon
frames resize via fixed width/height bound to `05_Icon Sizes` variables.

#### Color tokens (icon-specific)

Icons bind to `color_icon/*` tokens from Foundation 02_Colour Tokens (default, secondary, disabled,
interactive, inverse, success, warning, error). If these don't yet exist, run `figma-tokens` to add
them before creating icon components.

### Illustration system

#### Scale tiers

| Tier | Dimensions | Use cases |
|---|---|---|
| **Spot** | 80×80px, 120×120px | Empty states, micro-moments, status confirmations |
| **Feature** | 200×160px, 320×240px | Onboarding steps, feature callouts, section headers |
| **Hero** | 480×360px, 800×600px | Error pages, marketing sections, splash screens |

All dimensions use a 4:3 ratio (Feature, Hero) or 1:1 (Spot). Resize constraints preserve ratio.

#### Component naming

```
Illustration/{Tier}/{Name}
```

Examples: `Illustration/Spot/empty-state-search`, `Illustration/Spot/success-check`,
`Illustration/Feature/onboarding-01`, `Illustration/Hero/404-error`.

#### Component properties

| Property | Type | Values | Default |
|---|---|---|---|
| `colorMode` | VARIANT | `light`, `dark` | `light` |
| `size` | VARIANT | tier-specific sizes | smallest |

Each `colorMode` variant has fills bound to Foundation colour tokens.

#### Color strategy for illustrations

A constrained palette from Foundation 01_Colour Styles:

- **Full colour (Feature + Hero):** Primary `Colour Styles/Primary Colour/*` (2–3 steps), Neutral
  (2–3 steps for backgrounds/fills), one Secondary Colour accent (1–2 steps).
- **Spot (simplified):** max 3 colours — Primary 60 + Neutral 20 + white.
- **Light/Dark adaptation:** light backgrounds use darker fills (steps 60–100); dark backgrounds use
  lighter fills (20–50 for primary, 80–100 for backgrounds); stroke weights +0.5px on dark;
  saturation −~15% in dark-mode fills.

#### Layer naming inside illustrations

Functional names only — no `Group 1` / `Path 2`: `background`, `primary-shape`, `accent`, `shadow`,
`detail-*`.

### Foundation DLS dependency

Icons & Illustrations consumes these Foundation collections: **05_Icon Sizes** (frame sizing),
**02_Colour Tokens** (`color_icon/*`), **01_Colour Styles** (illustration palette), **10_Stroke**
(outline weight). Enable Foundation DLS as a library before building any components.

### Initialization checklist

- [ ] File named `Icons & Illustrations – <Project> DLS`
- [ ] Pages created in correct order with naming convention
- [ ] Foundation DLS enabled as library
- [ ] Cover Page populated
- [ ] Documentation ✅ page set up with reusable doc components (from Foundation)
- [ ] Icon Fundamentals page: grid frames, keyline reference, size-scale table
- [ ] `color_icon/*` tokens confirmed in Foundation — run `figma-tokens` if missing
- [ ] Line icon components follow `Icon/{Category}/{Name}` naming
- [ ] All icon fills bound to `color_icon/*` tokens (zero hardcoded fills)
- [ ] Icon size controlled via `05_Icon Sizes` variables (zero hardcoded dimensions)
- [ ] Illustration components follow `Illustration/{Tier}/{Name}` naming
- [ ] Illustration fills bound to Foundation colour tokens (zero hardcoded fills)
- [ ] Published to working file and Components DLS

---

## Documentation page layout template (DLS files)

Standard layout for documentation and topic pages:

- **Page frame:** 4800px wide, VERTICAL auto-layout, 0 gap
- **Artboard Header:** reusable INSTANCE, VERTICAL, padding 320/480/320/320, title + icon HORIZONTAL SPACE_BETWEEN
- **Child sections:** VERTICAL, padding 240h/100v, gap 80, FILL horizontal
- **Section headers:** HORIZONTAL, SPACE_BETWEEN, title left + status icon right
- All frames auto-layout, fill container horizontal, hug contents vertical

## Reusable documentation components

The Documentation page in each DLS file provides: **Artboard header**, **Dashboard thumbnail**,
**Tags**, **Documentation table**, **Checklist**, **Note card / Note**, **Asset metrics**.
See `figma-docs` for full specs.

---

## Working file — page structure

Working files use a different page convention:

```
Cover Page
🗺️ Sitemap
── [screen pages: 01 - <Screen Name>, 02 - <Screen Name>, …] ──
🅿️ Parking Lot
```

### Page details (working file)

**Cover Page** — same as DLS cover but labelled "Working File".

**🗺️ Sitemap** — free-form page for mapping screen hierarchy and user flows. Simple frames
connected with connectors. No auto-layout required — it's a planning canvas.

**[Screen pages]** — added as work progresses. Naming: `01 - <Screen Name>`, `02 - <Screen Name>`,
etc. Each is set up with `figma-page-setup`. This ordering prefix names the **page**; the screen
**artboard frame** inside it is named to the canonical `SCR-NNN · <descriptor>` convention (+ trailing
` · <Breakpoint>` only when the screen has >1 breakpoint) — see `process/15-screen-compose.md` ›
*Frame naming*. Page ≠ frame: the two conventions are independent.

**🅿️ Parking Lot** — always the LAST page. Staging area for components before they migrate to a DLS
file. Set up with a single full-canvas auto-layout frame (vertical, 64px gap) and category header
frames: Atoms / Molecules / Organisms / Templates / States / Annotations, each a horizontal
auto-layout row.

---

## Initial token scaffold

After creating the Foundation DLS file, immediately scaffold the token system via `figma-tokens`.
The 8 variable collections:

| # | Collection |
|---|---|
| 01 | Colour Styles |
| 02 | Colour Tokens |
| 03 | Spacing |
| 04 | Typography |
| 05 | Icon Sizes |
| 09 | Radius |
| 10 | Stroke |
| 11 | Elevation |

> Collections 06–08 are reserved (06 = Motion). See `figma-tokens` for the full spec on naming,
> modes, types, and seeding values. Tokens live **only** in the Foundation DLS; other files consume
> them via library enablement.

---

## Non-negotiable rules for all files

- Every frame uses auto-layout — no exceptions.
- Every value (colour, spacing, radius, opacity) references a variable — no hardcoded values.
- Components are staged in the left area of each page as they're created, then moved to Parking Lot
  when the page is done.
- The Parking Lot is always the last page of the working file.
- Variables exist only in Foundation DLS — never duplicated into other files.

## Checklist

- [ ] Foundation DLS created (`Foundation – <Project> DLS`)
- [ ] Foundation: Cover Page, Read me, Documentation, Design Token Fundamentals + 8 topic pages
- [ ] Foundation: 8 variable collections scaffolded via `figma-tokens` Phase 1
- [ ] Foundation: base token values seeded (colours, spacing, radius, typography)
- [ ] Foundation: Light + Dark modes configured on colour collections
- [ ] Foundation: Figma Styles created via `figma-tokens` Phase 2 (27 text, 4 effect, 3 grid)
- [ ] Foundation: Documentation page component library built via `figma-docs` bootstrap
- [ ] Icons & Illustrations DLS created and Foundation enabled
- [ ] Components DLS created and Foundation enabled
- [ ] Working file created and all three DLS libraries enabled
- [ ] Working file: Cover, Sitemap, Parking Lot pages created; Cover annotation populated; Parking Lot category rows set up
