---
name: design-wireframe
description: >
  Builds deliberately rough, clickable ASCII wireframes from specs so stakeholders can review
  structure and flow before any Figma work, then feeds their feedback into the spec. Disposable:
  archived when Figma starts. Triggers on: "wireframe this screen", "clickable wireframe",
  "structural review", "sketch the flow", "wireframe feedback". Not for an interactive prototype of
  finished screens (design-prototype).
---

# Clickable ASCII wireframes — structure before Figma

> **Design role.** Writes `design/wireframes/`. Run **Before you write** and **Close out** in the
> Design role rules (always loaded). Why wireframes are rough on purpose: chapter
> [`14-wireframe.md`](../../process/14-wireframe.md).

## Hard rules

- **Every wireframe renders a spec.** Wireframe nothing that has no spec; a change goes to the spec
  first and the wireframe is regenerated.
- **Fidelity stays low.** Monospace, box-drawing characters, and one accent colour for clickable
  regions only. No images, icons, gradients, or CSS that could pass for design intent. If
  stakeholders comment on looks, it is too refined: strip it back.
- **Every page carries the review header:** *"You're reviewing STRUCTURE and FLOW. What's missing?
  What's in the wrong place? What shouldn't be here?"*
- **Feedback goes into the spec**, never into Figma and never straight into the wireframe.
- **Real names and words.** Component labels match the spec's component names; content comes from
  the spec's content specification, never lorem ipsum.
- **Disposable.** Archived when Figma work on the screen starts; never maintained alongside it.
- **Call it a wireframe**, never a "lo-fi prototype": the word sets what reviewers comment on.

## Inputs

The specs in scope (`specs/SPEC-*.md`; stop if none). Read-only and noted if missing:
`requirements/stories/walking-skeleton.md` (the order screens are wired in),
`requirements/ia/screen-inventory.md` and `requirements/stories/story-map.md` (secondary flows).

## Workflow

1. **Scaffold** `design/wireframes/` with `manifest.md`, `feedback/`, `archive/` and `screens/`.
   Copy [`templates/wireframe-style.css`](templates/wireframe-style.css) to `screens/style.css` if
   absent; it is never regenerated.
2. **Build screen by screen.** From each spec, the frame inventory sets how many wireframes, the
   components set the labels, each significant state gets its own page, and the content
   specification supplies the words. Render with `┌ ┐ └ ┘ ├ ┤ ─ │` for structure, `↓` and `→` for
   layout direction, `[sticky]`, `[scrollable]`, `[collapsed]`, `(optional)` for conditional
   regions, `{SlotName}` for dynamic content, and `── breakpoint NNNpx ──` between breakpoints, at
   most 72 characters wide. Wrap it in HTML using the shared stylesheet, with the review header and a
   footer naming the screen, spec and frame number. One file per frame per breakpoint where the
   layout really changes: `SPEC-<area>-<n>_<screen>[_state][_breakpoint].html`.
3. **Wire navigation.** Mark clickable regions `[▸ Label →]` and link each to its target page. Wire
   the walking skeleton first, then the IA navigation paths, then secondary flows.
4. **Index** in `screens/index.html`: every screen with its description and link, the flow in
   walking-skeleton order, a legend, and the entry point for review. Every screen is reachable from
   it.
5. **Review.** For each round, copy
   [`templates/wireframe-feedback.tpl.md`](templates/wireframe-feedback.tpl.md) to
   `feedback/round-N.md`. Collect, per screen, what is missing, wrong, unnecessary or misplaced, and
   at flow level missing screens, wrong order and dead ends.
6. **Feed it back.** Change the spec for each structural point (that is `design-canvas`'s file),
   regenerate the affected pages and record the round. Repeat when the changes were large.
7. **Archive** a screen's pages to `archive/` when Figma work on it starts, with the date.

`manifest.md` has one row per screen, which the Figma composition skills read as their soft gate:

| Screen | Spec | Pages | Review | Rounds |
|---|---|---|---|---|
| SCR-004 [[SCR-004]] | SPEC-CLM-1 [[SPEC-CLM-1]] | `screens/SPEC-CLM-1_claim-list.html` | `pending`, `reviewed` or `archived` | `feedback/round-1.md` |

*Done when* every screen in scope has its pages and manifest row, the walking skeleton is navigable
end to end, and every page carries the review header.

### Example

```
┌─────────────────────────────────────────┐
│ TopNav [sticky]                         │
│  Logo   [▸ Search →]   [▸ Profile →]    │
├─────────────────────────────────────────┤
│ ┌───────────┐ ┌───────────────────────┐ │
│ │ Sidebar ↓ │ │ Main Content ↓        │ │
│ │ [▸ Users] │ │ PageHeader            │ │
│ │   Reports │ │ "Active Records"      │ │
│ │   Settings│ │ DataTable [scrollable]│ │
│ │           │ │ ActionBar             │ │
│ │           │ │ [▸ Add New →]         │ │
│ └───────────┘ └───────────────────────┘ │
└─────────────────────────────────────────┘
```
