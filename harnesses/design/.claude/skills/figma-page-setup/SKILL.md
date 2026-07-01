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

> **Required reading:** before any `figma_execute` call, follow `_figma-api-rules.md`.

Every working page follows the same structure. Set this up before any design elements are placed.

---

## Step 1 — Name and add the page

Page naming format: `<number> - <Screen Name>`

```
01 - <Screen Name>
02 - <Flow Name>
03 - <Screen Name>
```

Insert the page before `🅿️ Parking Lot` — Parking Lot always stays last.

---

## Step 2 — Determine breakpoints

Ask (or infer from context) which breakpoints are needed:

| Breakpoint | Frame size | When to use |
|---|---|---|
| Mobile | 390 × 844 | default mobile |
| Tablet | 768 × 1024 | tablet portrait |
| Desktop | 1440 × 900 | standard laptop |
| Wide | 1920 × 1080 | large monitor |

Create **all relevant breakpoints** for a responsive product; Mobile only for mobile-only; Desktop +
Wide minimum for a web app. Arrange frames left → right: Mobile → Tablet → Desktop → Wide, with a
`semantic/spacing/3xl` gap between them.

---

## Step 3 — Set up each artboard frame

For each breakpoint frame:

```
[Frame name: e.g. "<Screen Name> — Desktop"]
  Auto-layout: vertical
  Width: [breakpoint width], Height: hug contents
  Padding: 0
  Gap: 0
  Fill: semantic/color/background/primary
```

Inside each artboard frame, create three sub-frames:

```
[FRAME] Header
  Auto-layout: horizontal
  Width: fill container, Height: fixed (e.g. 64px for desktop)
  Padding: semantic/spacing/md (left + right)

[FRAME] Content
  Auto-layout: vertical
  Width: fill container, Height: hug contents
  Padding: semantic/spacing/xl (top + bottom), semantic/spacing/2xl (left + right)
  Gap: semantic/spacing/lg

[FRAME] Footer
  Auto-layout: horizontal
  Width: fill container, Height: fixed (e.g. 80px)
  Padding: semantic/spacing/md
```

All values must reference variables — no hardcoded numbers.

---

## Step 4 — Create the component staging area

To the **left of the leftmost artboard** (with a `semantic/spacing/2xl` gap from the artboard edge):

```
[STAGING] <Page Name>
  Auto-layout: vertical
  Width: 400px (fixed)
  Height: hug contents
  Gap: semantic/spacing/lg
  Fill: none (transparent)
```

This is where new components are built and held before moving to the Parking Lot — it keeps the
artboard clean. Label it: `Component Staging — <Page Name>`.

---

## Step 5 — Add page annotation

Top-left corner, outside the artboard:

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

---

## Spec gate (Develop-loop sync)

This skill participates in the per-sprint Develop sync loop. Before setting up a new page:

1. **Check the spec exists** — verify `product-context/specs/SPEC-<area>-<n>.md` exists for this
   screen (the spec is the re-pathed successor to the canvas brief; `design-canvas` authors it). Do
   not set up a page without a spec (except exploratory prototyping).
2. **Check the sync hash** — if the spec carries a sync hash, confirm it is current (not stale from
   upstream requirement/research changes).
3. **Use the spec for structure** — page name, sub-frame structure, and breakpoints come from the
   spec's layout and breakpoint sections.

---

## Handoff to figma-screen-compose

When this skill completes (Header / Content / Footer / STAGING frames exist with auto-layout and
variable bindings), `figma-screen-compose` takes over to place published-library component instances
into the Content frame per the spec.
