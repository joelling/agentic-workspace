---
name: design-prototype
description: >
  Builds a throwaway coded prototype from specs and Figma screens so the experience can be clicked
  through and tested, and keeps spec, Figma and prototype in sync with drift checks. Triggers on:
  "build the prototype", "make it interactive", "wire the flows", "the prototype has drifted from
  Figma". Not for clickable structure before Figma (design-wireframe) or for production code
  (Develop).
---

# Coded prototype — making the design usable before it is built

> **Design role.** Writes `design/prototype/`: the prototype's source, `manifest.md`,
> `drift-log.md` and a `.gitignore`. Run **Before you write** and **Close out** in the Design role
> rules (always loaded). Why a coded prototype: chapter
> [`16-prototype.md`](../../process/16-prototype.md).

Figma shows what a screen looks like; a running prototype shows what it feels like: transitions,
responsive behaviour, keyboard flow and screen-reader announcements. It is the only code the house
rules allow in `product-context`, because it is thrown away. `product-codebase` never imports it,
and it never becomes the production build.

## Hard rules

- **Confirm before scaffolding.** Never write code until the designer has agreed the stack, the
  screens in scope and the folder (step 0).
- **The spec owns intent; Figma owns visuals; the prototype owns interaction.** When they disagree,
  the spec wins on what a screen contains, Figma wins on how it looks, and the drift log records it.
- **Never edit the spec.** A prototype discovery goes to the spec as a proposed edit, a commented
  block at its end, once the designer approves it.
- **Every screen traces to a spec.** The one exception is an exploratory spike labelled as one.
- **Walking skeleton first**, before any secondary flow.
- **Dependencies and build output are never committed.** The prototype's `.gitignore` lists them.
- **Keep the manifest current** after every screen added and every drift resolved.

## Inputs

| Needed | Path | If missing |
|---|---|---|
| The screen's spec | `specs/SPEC-<area>-<n>.md` | stop |
| Figma screens | through the figma-console bridge | stop |
| Walking skeleton | `requirements/stories/walking-skeleton.md` | stop |
| Interaction model | `design/interaction/interaction-model.md` | stop |
| Release slices, behavioural spec, error strategy, keyboard plan, microcopy | `requirements/stories/release-slices.md`, `design/interaction/`, `design/accessibility/`, `design/content/` | note it |
| Composition logs | `design/figma/composition-logs/<SCR-NNN>_composition-log.md` | note it; read them when spec and Figma disagree |

## Workflow

0. **Confirm.** On the first run, or when the stack changes, tell the designer the stack you
   propose, the screens in scope, and that the code is throwaway under `design/prototype/`. Say
   whether Develop's code library exists (`product-codebase/src/design-system/figma-mapping.json`).
   Wait for agreement.
1. **Scaffold** in `design/prototype/`. Any stack the project chooses works: plain HTML, CSS and
   JavaScript is simplest; React or Next.js is closest to production. Write a `.gitignore` listing
   `node_modules/` and the build output. Copy
   [`templates/prototype-manifest.tpl.md`](templates/prototype-manifest.tpl.md) to `manifest.md` and
   [`templates/drift-log.tpl.md`](templates/drift-log.tpl.md) to `drift-log.md` if absent. If the
   code library exists, use its components and token build through `figma-mapping.json`. If not,
   use plain CSS and file an `action` handoff to Develop to bootstrap `design-component-library`.
2. **Build screen by screen**, in spec priority. Read the spec; take a screenshot of the Figma frame
   and inspect its components for exact properties and variants. Then implement the layout,
   content, components and every state the spec names (at least empty, loading, populated, error).
   Add the screen to the manifest with its sync hash.
3. **Wire the flows.** The walking skeleton first, then secondary flows in release-slice order.
   Navigation follows the IA navigation model; transitions and feedback follow the interaction
   model; behavioural specs (given/when/then) become working behaviour.
4. **Check each screen** against the spec's acceptance criteria, the keyboard plan and the spec's
   breakpoints; confirm every state renders, and run the walking skeleton end to end.
5. **Sync check** (below). Resolve flagged drift before calling a screen done.

*Done when* the walking skeleton runs end to end, every screen in scope matches its spec and its
frame, and the drift log has nothing `pending`.

## The sync check

Use the manifest's sync hashes to find the screens whose spec, frame or code changed since they
last agreed, then compare those screens four ways:

1. **Figma → prototype:** a screenshot of the frame against the rendered screen.
2. **Spec → prototype:** every component, state and content string in the spec exists, and nothing
   extra does.
3. **Prototype → spec:** interaction improvements found while building, to propose back.
4. **Token values:** the prototype's CSS custom properties against the Figma variables. Tag a
   mismatch `[TOKEN-DRIFT]`, decide which side is right, and correct the other.

Classify each drift, log it in `drift-log.md` as `DRIFT-NNN`, and act on it:

| Change | Example | What happens |
|---|---|---|
| Content | a label, error message or placeholder | sync all three |
| State | a new empty state, a removed loading state | sync all three |
| Visual | a colour, spacing, radius or font size | Figma → prototype; the spec notes it |
| Structural | a new section, a reordered layout, a component added or removed | flag it; the designer approves, and the spec changes first |
