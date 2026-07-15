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

> **This count drives the frame name.** A `· <Breakpoint>` segment is appended (trailing) to each
> artboard's name **only when more than one breakpoint frame exists** here. A single-breakpoint
> product (e.g. mobile-only) has one frame and omits the segment entirely. Canonical rule:
> `process/15-screen-compose.md` › *Frame naming*.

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

Inside each artboard frame, create the chrome frames plus the `parent` content region. The content
region follows the **parent/child layout model** (canonical definition:
`process/15-screen-compose.md`) — `figma-screen-compose` fills it with `child` blocks.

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

The artboard root itself binds gap + all four paddings to `spacing/0` (a declared zero). **Every
auto-layout frame binds gap and all four paddings to a variable — including zero. No hardcoded
numbers, and no unset defaults.**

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

The **screen artboard frame** itself takes no prefix — it is named to the canonical screen convention
`SCR-NNN · <descriptor>` (+ trailing ` · <Breakpoint>` only when the screen has >1 breakpoint), matching
its `screen-inventory` row. Canonical definition: `process/15-screen-compose.md` › *Frame naming*.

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

When this skill completes (Header / `parent` / Footer / STAGING frames exist with auto-layout and
variable bindings — every gap and padding bound, including zero), `figma-screen-compose` takes over
to fill the `parent` frame with `child` blocks of published-library component instances per the spec.
