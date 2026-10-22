---
name: implement-screen
description: >
  Builds a running screen in code 1:1 from its Figma frame: screenshot the frame, compose it from
  the code component library and exported assets, then prove the match with a screenshot diff
  against the frame. Use when an approved UI spec's frame needs to become a screen, or a built
  screen does not match Figma. Triggers on: "build the screen", "build the UI from figma", "match
  the figma frame", "screenshot diff", "screen doesn't match figma".
---

# Implement Screen — build the UI 1:1 from its Figma frame

> **Develop role.** Writes screens under `product-codebase/src/screens/**` and the parity ledger at
> `src/screens/parity-ledger.md`. The Figma frame is the visual source of truth and the spec is the
> behavioural contract; a screen needs both. Why this mode exists: chapter
> [`19-implement-screen.md`](../../process/19-implement-screen.md).

## Hard rules

- **Open the frame before you build.** The spec is thin on visuals by design, so a screen built from
  the spec alone has nothing to match. No resolvable frame pointer means a spec gap: switch to the
  Design harness to set the `figma-readiness` pointer or amend the spec. Never build from imagination.
- **Assemble from the library; never fabricate.** Every button, field, card, icon and illustration
  comes from `src/design-system/components/` or `src/design-system/assets/`. A missing part is
  grown in the library first through `design-component-library`, then composed. Never hand-write
  a library part or redraw a graphic inline.
- **Build bottom-up:** atoms → molecules → organisms → screen. A screen is composed only once every
  part its frame uses exists, bound to the built tokens.
- **Construction parity.** Build the screen the way Design built the frame: the same tokens (never
  a raw hex or px), the same components, the same `parent → child → grandchild` container tree
  ([`layout-model.md`](layout-model.md)), and the same exported assets.
- **Never build OS device chrome.** The frame's status bar (the "9:41" clock, signal, battery) and
  home indicator are mockup furniture; the OS draws the real ones. Build neither, not even a gated
  "dev-only" copy: one shipped to the PWA as a fake clock. Reserve the space at the app shell with
  `env(safe-area-inset-*)` and `viewport-fit=cover`.
- **Every screen gets a parity diff.** Producing it is mandatory; its verdict is advisory, read by a
  human. Drift is resolved on purpose, never shipped silently.
- **Don't patch tokens in a screen.** A wrong font or colour value is a `design-component-library`
  re-sync from live Figma. A wrong frame is a Design amendment (the asymmetry rule).

## Workflow

1. **Read the frame.** Confirm the bridge with `figma_get_status`. Resolve the frame pointer (frame
   name plus `node-id`) from the spec and its `screen-inventory.md` row; the file key is in
   `src/design-system/figma-mapping.json`. Screenshot the frame with `figma_take_screenshot` or
   `figma_capture_screenshot`, and read variables or component sets as needed
   (`figma_get_variables`, `figma_get_design_system_kit`, `figma_analyze_component_set`). Use
   Figma read-only; the Design harness owns the frame.
   *Done when* you hold the frame screenshot you will build against and diff against.
2. **Plan, writing no code.** Map each region of the frame to a library component (with the props
   and variants it implies) and each graphic to an exported asset. Sketch the container tree and the
   spacing token each gap and padding binds to. Map the device chrome regions to nothing. List the
   spec's states, offline class and acceptance criteria.
   *Done when* you have a gap list of every component, token or asset the library lacks.
3. **Grow the library** for each gap through `design-component-library` (Phase B): sync the
   component, or export the illustration from Figma as SVG into `assets/`. A part missing in Figma
   too goes to the Design harness (`design-foundation-library` intake); file a handoff.
   *Done when* the gap list is empty.
4. **Compose** the screen from library components and assets as the planned container tree. Every
   colour, type, gap and padding value binds to a token; distribution is `flex-grow` plus
   alignment, never spacer elements.
5. **Cover the acceptance criteria with tests**, co-located as `*.test.tsx`. The `test-author`
   sub-agent helps. Use `tdd` when the tests should lead the code.
6. **Run the parity check.**
   - Serve the screen (`/dev` or `/s/SCR-xxx`) and screenshot it at the frame's own device size,
     such as 393×852 for a phone frame.
   - Run `scripts/parity-diff frame.png screen.png --ignore-top <px> --ignore-bottom <px>`, passing
     the frame's status-bar and home-indicator heights (typically 47 and 34 on a phone frame). It
     writes a diff image, with drift in red and the excluded chrome tinted, and prints the numeric
     drift. Exit code 2 means the two images differ in size: recapture at the frame's size.
   - Read the diff for typography, colour, spacing and the container tree, component variants,
     assets (the exported one, not a redraw), layout and states. Name the fix route for each real
     drift.
   - Record it with `--ledger src/screens/parity-ledger.md --screen <SCR-NNN> --frame-name <name>
     --spec <SPEC-…> --verdict match|drift`. The first run seeds the ledger from
     [`templates/screen-parity-ledger.md`](templates/screen-parity-ledger.md). The verdict is your
     reading of the diff, never the number alone.

   *Done when* the ledger row exists and every real drift is fixed or named.
7. **Open a PR linking the spec**, with the frame screenshot, the screen screenshot and the
   `*.parity-diff.png` attached. A human gates the merge.

Re-run steps 1 and 6 when the frame is revised or a shipped screen's ledger row is missing or stale.
