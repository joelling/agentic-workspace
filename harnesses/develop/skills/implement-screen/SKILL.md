---
name: implement-screen
description: >
  Build a running screen in code 1:1 from its Figma frame: the code-side twin of the Design
  harness's design-screen-compose. The Figma frame is the visual source of truth; the spec is the
  behavioural contract; you need both. Resolve and screenshot the frame first (never build a screen
  blind), confirm the code library already publishes every atom/molecule the frame uses (grow it via
  design-component-library first if it does not; never fabricate a library part inline), compose the screen
  bottom-up from src/design-system/components, then prove the match with a screenshot-diff of the
  running screen against the frame (mandatory to produce; verdict advisory). Writes only under
  product-codebase/. Triggers on: "implement screen", "build the screen", "build the UI from figma",
  "compose the screen in code", "build screen 1:1", "match the figma frame", "screenshot diff",
  "visual parity", "screen doesn't match figma", "build the app UI", or when an approved UI spec with
  a ready Figma frame needs to become a running screen.
---

# Implement Screen — build the UI 1:1 from the Figma frame

> **Develop role, write-scope `product-codebase/`**. Screens live under `src/screens/**` and the
> parity ledger under `src/screens/`. The **Figma frame is the visual source of truth**, and the
> spec is the behavioural contract. The spec is thin on visuals *by design*, so a screen built from
> the spec markdown alone has no visual truth to build against. This mode opens the frame, composes
> the screen from the code library to match it, and proves the match. Deep method: chapter
> [`process/19-implement-screen.md`](../../process/19-implement-screen.md).

## Mental model — assembly, not fabrication

An **organism** is a whole screen, assembled from the molecules and atoms the code library already
publishes in `src/design-system/components/`.

You place code components, exactly as the Figma frame places its instances. You never hand-write raw
markup for a button, a field, a nav or a card the library owns. Where the frame uses a part the
library lacks, grow the library first with `design-component-library`, then compose.

This is the code twin of the Design harness's `design-screen-compose`, which applies the same
"assembly, not fabrication" discipline on the opposite plane. Assembly means placing a part the
library already publishes. Fabrication means writing that part inline in the screen instead.

## Build order (bottom-up, hard)

The order is **atoms → molecules → organisms → screen**. A screen may only be built once every atom
and molecule its frame uses exists in the library, bound to the built tokens. Never assemble a screen
before its parts exist. Doing so forces fabrication, which is the exact drift this mode prevents.

## Construction parity — build it the way Design built it

**Construction parity** means Develop constructs the screen the same granular way Design constructs
the frame. A match is not "looks about right". One method covers both planes. Four dimensions carry
it, each taken from the shared source and none of them re-invented in code.

- **Tokens.** Every colour, spacing, type and radius value binds to a design token, carrying the
  same value as Figma. Never a raw hex or px.
- **Components.** Compose from `src/design-system/components/`, which mirrors the Figma components.
  Never fabricate a parallel element for a part the library owns.
- **Layout model.** Reproduce the **`parent → child → grandchild`** container tree, with gap and
  padding bound to the **six semantic spacing tokens**. Distribution is `flex-grow` plus align,
  never spacer elements. The canonical definition is referenced rather than copied:
  [`design/process/15-screen-compose.md` → *The parent/child layout model*](../../../../design/process/15-screen-compose.md#the-parentchild-layout-model),
  and develop chapter [`19-implement-screen.md`](../../../process/19-implement-screen.md#construction-parity--build-it-the-way-design-built-it).
- **Assets.** Illustrations and custom graphics come from the exported `src/design-system/assets/`,
  which holds the same SVG Figma uses. Never inline-redraw a graphic.

## Workflow

1. **Figma read gate. Hard: never build blind.**
   - Confirm the bridge is live with `figma_get_status`.
   - Resolve the frame pointer from the spec and from the `screen-inventory.md` `figma-readiness`
     row. The pointer is a canonical frame name plus a `node-id`, in the project's Figma file whose
     key comes from `figma-mapping.json`.
   - **Screenshot the frame** with `figma_take_screenshot` or `figma_capture_screenshot`. Read its
     variables and structure as needed, using `figma_get_variables`, `figma_get_design_system_kit`
     and `figma_analyze_component_set`. This screenshot is the visual SSOT you build against and
     diff against later.
   - **No resolvable frame pointer → STOP.** That is a spec gap. Switch to the Design harness to set
     the `figma-readiness` Figma pointer or amend the spec, per the asymmetry rule. Do not build the
     screen from imagination.
2. **Plan. Phase A, read-only.**
   - Map each region of the frame to a `src/design-system/components/*`, with the props and variants
     it implies, and each illustration or graphic to an exported `src/design-system/assets/*`.
   - Sketch the `parent → child → grandchild` container tree, and the spacing token each gap and
     padding binds to.
   - Write a gap report listing the components, tokens or assets the library lacks. Grow the library
     for each of them first.
   - Note the spec's states, offline class, and acceptance criteria.
   - **The frame's OS device chrome (status bar "9:41", home indicator) maps to _nothing_.** It is
     Figma mockup furniture, not product UI. Skip it the way you would skip a redline, and see the
     chrome rule below.
3. **Grow the library if needed.** Any part the frame uses but the library lacks, whether a
   component or an illustration, routes to `design-component-library` (Phase B). Add or sync the
   component, or **export the illustration from Figma as SVG** into `assets/`, and then return here.
   Never fabricate or inline-redraw. A part missing in Figma too goes to Design harness intake.
4. **Compose. Phase B, writes code.** Assemble the screen from library components and assets as a
   `parent → child → grandchild` container tree. Every gap, padding, colour and type value binds to
   a token, never a raw hex or px. Distribution is `flex-grow` plus align, with no spacer elements.
   Reproduce the frame's structure and the spec's behaviour and states, which is
   [construction parity](#construction-parity--build-it-the-way-design-built-it).
5. **Cover the acceptance criteria with tests.** The `test-author` sub-agent helps, and the tests
   are co-located as `*.test.tsx`.
6. **Parity check. Producing it is mandatory, and its verdict is advisory.**
   - Serve the screen at `/dev` or `/s/SCR-xxx`, then screenshot it at the frame's device size.
   - Compute the evidence with `scripts/parity-diff frame.png screen.png`, passing
     `--ignore-top <status-bar px>` and `--ignore-bottom <home-indicator px>` for the frame's OS
     chrome bands. It emits the diff image, which shows drift in red and tints the excluded OS
     chrome so it is never silently dropped, together with the numeric drift.
   - **Read** the diff across the four parity dimensions: typography, colour, spacing and the
     parent-child-grandchild tree, component variants, illustrations, layout, and states. For
     illustrations, check that the exported asset is used rather than a redraw.
   - Append the ledger row with `--ledger src/screens/parity-ledger.md`, plus `--screen …`,
     `--frame-name …`, `--spec …` and `--verdict match|drift`. Attach both screenshots and the diff
     image to the PR, and report every real drift plainly.
7. **Open a PR linking the spec**, with the parity diff attached. A human gates the merge.

## Dependency check

- **Hard upstream:** `design-component-library`. It supplies the code atoms and molecules, the token
  build, and the exported asset library this mode composes from. Where the library is incomplete for
  this frame, grow it first.
- **Visual SSOT (read-only):** the Figma frame, reached through the figma-console MCP bridge.
- **Behaviour SSOT (read-only):** the driving `SPEC-<area>-<n>`, plus `screen-inventory.md`, which
  carries the frame pointer and the `figma-readiness` row.

## Rules (non-negotiable unless marked)

- **Open the frame before you build.** Building a screen without viewing its frame is the mistake
  this mode exists to stop. This is a hard gate.
- **Assemble from the library; never fabricate a library part inline.** Components and illustrations
  both come from the library, in `components/` and `assets/`. Where one is missing, grow the library
  first. Never inline-redraw a graphic.
- **Construction parity (hard).** The same tokens, the same components, the same
  `parent → child → grandchild` container model, and the same exported assets. Spacing binds to the
  six semantic tokens, and distribution is grow plus align with no spacer elements. Design's method
  and Develop's are one method.
- **Never build OS device chrome.** Device chrome is the frame's status bar, meaning the "9:41"
  clock and the signal and battery glyphs, together with the home-indicator bar. It is mockup
  furniture, and the OS draws the real ones. Reproduce neither, not even a gated "dev-only" one.
  That exact mistake shipped a fake "9:41" clock to the PWA. Reserve their space with
  `env(safe-area-inset-*)` at the app shell, not with a placeholder element inside a screen.
- **Bottom-up order.** Every atom, molecule and asset the screen uses exists before the screen is
  composed.
- **Every screen carries a parity diff.** It compares the frame with the running screen, and it goes
  in the PR and in the parity ledger. Producing it is mandatory, and the *verdict* is advisory: a
  human reads it and decides. Drift is consciously resolved, never silently shipped.
- **Token values are not patched in screens.** A font or colour mismatch is a
  `design-component-library` re-sync from live Figma, not a per-screen override.
- **If the frame is wrong, switch to Design.** That means a traceable amendment, never a silent code
  deviation.
- **Write only under `product-codebase/`.**

## Parity ledger (`product-codebase/src/screens/parity-ledger.md`)

One row per screen checked. The ledger is advisory, code-side evidence.
`scripts/parity-diff --ledger` appends the row, seeding a fresh ledger from this skill's template,
with the measured `px-diff N%` embedded in the notes. The verdict you pass is your own reading of
the diff, never the number alone.

```markdown
<!-- artifact: product-codebase/src/screens/parity-ledger.md | mode: implement-screen | updated: <DATE> -->

# Screen ↔ Figma frame parity ledger (advisory)

| Screen (SCR) | Figma frame (name · node-id) | Checked | Verdict | Drift notes | Spec |
|---|---|---|---|---|---|
| SCR-001 Welcome | Onboard · Welcome · 4:3391 | 2026-07-11 | drift | body font mono vs TASA Explorer (→ token re-sync) | SPEC-onb-1 |
```

Screenshots live in the PR because they are binary. The ledger is the greppable index.

## Outputs

- The screen under `src/screens/<area>/`, composed from `src/design-system/components/*` and bound
  to tokens.
- Co-located tests covering the spec's acceptance criteria.
- A `parity-ledger.md` entry, appended by `scripts/parity-diff --ledger`. The frame screenshot, the
  running-screen screenshot and the `*.parity-diff.png` evidence image attach to the PR.

## Figma MCP

This mode uses the **figma-console MCP**, meaning the tools from the `figma-console` MCP server. It
is wired in this harness's agent adapters, `adapters/claude/mcp.json` and
`adapters/codex/config.toml`, both of which launch `scripts/mcp/figma-console-mcp`.

Use here is **read-only**: status, screenshots, variables, the design-system kit, and component-set
analysis. This mode never mutates Figma, because the frame is owned upstream by the Design harness.
On Claude Code the read and screenshot tools are allow-listed in `adapters/claude/settings.json`, so
the frame probe is frictionless.
