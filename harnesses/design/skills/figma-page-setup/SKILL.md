---
name: figma-page-setup
description: >
  Sets up a new working page in Figma with correct frames, artboards, auto-layout structure,
  breakpoints, and a component staging area. Use every time a new screen, flow, or feature page is
  started. Triggers on: "set up page", "new screen", "create artboard", "start <screen>", "new
  page", "add page for", "design <feature> page", "new flow", "start designing <x>", or whenever
  beginning design work on a new screen or section of the product. Run before placing any design
  elements on a new page. Fourth sub-skill of the design-screen-compose umbrella; runs before
  figma-screen-compose.
---

# Page Setup — New Screen or Feature

> **Before the first `figma_execute`:** load the `figma-plugin-api` skill
> (`harnesses/design/skills/figma-plugin-api/SKILL.md`) and follow it.

Every working page follows the same structure. Set this up before any design elements are placed.

---

## Step 1 — Name and add the page

Page naming format: `<number> - <Screen Name>`

```
01 - <Screen Name>
02 - <Flow Name>
03 - <Screen Name>
```

Insert the page before `🅿️ Parking Lot`. The Parking Lot always stays last.

---

## Step 2 — Determine breakpoints

Ask (or infer from context) which breakpoints are needed:

| Breakpoint | Frame size | When to use |
|---|---|---|
| Mobile | 390 × 844 | default mobile |
| Tablet | 768 × 1024 | tablet portrait |
| Desktop | 1440 × 900 | standard laptop |
| Wide | 1920 × 1080 | large monitor |

How many frames you create depends on the kind of product:

| Product | Breakpoint frames to create |
|---|---|
| Responsive | all relevant breakpoints |
| Mobile-only | Mobile |
| Web app | Desktop and Wide, as a minimum |

Arrange the frames left to right: Mobile → Tablet → Desktop → Wide. Leave a
`semantic/spacing/3xl` gap between them.

> That count drives the frame name. A `· <Breakpoint>` segment is appended to the end of each
> artboard's name, but only when more than one breakpoint frame exists on this page. A
> single-breakpoint product, mobile-only for example, has one frame and omits the segment
> entirely. The canonical rule is `process/15-screen-compose.md` › *Frame naming*.

---

## Step 3 — Set up each artboard frame

For each breakpoint frame:

```
[Frame name: `SCR-NNN · <descriptor>` — append trailing ` · <Breakpoint>` ONLY if >1 breakpoint
             (canonical convention: process/15-screen-compose.md › Frame naming)]
  Auto-layout: vertical
  Width: [breakpoint width], Height: hug contents
  Padding: 0
  Gap: 0
  Fill: semantic/color/background/primary
```

Inside each artboard frame, create the chrome frames plus the `parent` content region. That region
follows the **parent/child layout model**. The parent/child layout model is a strict auto-layout
tree in which every spacing value binds to a variable, including zero. Its canonical definition is
`process/15-screen-compose.md`. `figma-screen-compose` later fills the region with `child` blocks.

```
[FRAME] Header            (chrome — sibling of parent, not inside it)
  Auto-layout: horizontal
  Width: fill container, Height: fixed (e.g. 64px for desktop)
  Padding: semantic/spacing/md (left + right)

[FRAME] parent            (the single content region — role name is literally "parent")
  Auto-layout: vertical
  Width: fill container, Height: fill container (grows between Header and Footer)
  Gap:     spacing/parent gap
  Padding: spacing/parent padding (all four sides)

[FRAME] Footer            (chrome — sibling of parent, not inside it)
  Auto-layout: horizontal
  Width: fill container, Height: fixed (e.g. 80px)
  Padding: semantic/spacing/md
```

The artboard root itself binds its gap and all four paddings to `spacing/0`. That is a
**declared zero**: a zero that comes from a variable binding rather than from an unset default.

Every auto-layout frame binds its gap and all four paddings to a variable, including zero. No
hardcoded numbers, and no unset defaults.

---

## Step 4 — Create the component staging area

Place the staging frame to the left of the leftmost artboard, with a `semantic/spacing/2xl` gap
from the artboard edge:

```
[STAGING] <Page Name>
  Auto-layout: vertical
  Width: 400px (fixed)
  Height: hug contents
  Gap: semantic/spacing/lg
  Fill: none (transparent)
```

New components are built and held here before they move to the Parking Lot, which keeps the
artboard clean. Label the frame `Component Staging — <Page Name>`.

---

## Step 5 — Add page annotation

Place this frame in the top-left corner, outside the artboard:

```
[ANNOTATION] Page Info
  Auto-layout: vertical
  Padding: semantic/spacing/sm
  Gap: semantic/spacing/xs
  Fill: semantic/color/surface/raised
  Radius: semantic/radius/sm

  Contents:
  - Page name (bold)
  - Version: v0.1
  - Last updated: <today's date>
  - Status: [Draft / Review / Final]
```

---

## Step 6 — Verify

- [ ] Page is named correctly and placed before Parking Lot
- [ ] All breakpoint frames created with correct dimensions
- [ ] Each artboard frame named `SCR-NNN · <descriptor>` (+ trailing ` · <Breakpoint>` only if >1 breakpoint)
- [ ] All frames use auto-layout
- [ ] All fill/spacing/radius values reference variables
- [ ] Component staging area set up to the left
- [ ] Page annotation frame populated

---

## Layer naming convention

| Prefix | Use for |
|---|---|
| `[FRAME]` | Structural layout frames |
| `[SECTION]` | Named content sections (hero, features, etc.) |
| `[STAGING]` | Component staging area |
| `[ANNOTATION]` | Spec notes, page info, developer notes |
| No prefix | Component instances (use the component's own name) |

Clean layer names make developer handoff and Parking Lot sorting dramatically easier.

The screen artboard frame itself takes no prefix. It is named to the canonical screen convention
`SCR-NNN · <descriptor>`, with a trailing ` · <Breakpoint>` segment only when the screen has more
than one breakpoint. That name matches its `screen-inventory` row. The canonical definition is
`process/15-screen-compose.md` › *Frame naming*.

---

## Spec gate (Develop-loop sync)

This skill participates in the per-sprint Develop sync loop. Before setting up a new page:

1. Check the spec exists. Verify that `product-context/specs/SPEC-<area>-<n>.md` exists for this
   screen. The spec is the re-pathed successor to the canvas brief, and `design-canvas` authors it.
   Do not set up a page without a spec, except for exploratory prototyping.
2. Check the spec is current: run `scripts/sync-status`, and note the spec's commit
   (`git -C product-context log -1 --format=%h -- specs/SPEC-<area>-<n>.md`) for the composition log.
3. Use the spec for structure. The page name, sub-frame structure, and breakpoints all come from
   the spec's layout and breakpoint sections.

---

## Handoff to figma-screen-compose

This skill completes when the Header, `parent`, Footer and STAGING frames all exist with
auto-layout and variable bindings, meaning every gap and padding is bound, including zero.
`figma-screen-compose` then takes over. It fills the `parent` frame with `child` blocks of
published-library component instances, following the spec.
