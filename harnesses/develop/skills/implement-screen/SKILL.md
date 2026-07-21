---
name: implement-screen
description: >
  Build a running screen in code 1:1 from its Figma frame — the code-side twin of the Design
  harness's design-screen-compose. The Figma frame is the visual source of truth; the spec is the
  behavioural contract; you need both. Resolve and screenshot the frame FIRST (never build a screen
  blind), confirm the code library already publishes every atom/molecule the frame uses (grow it via
  design-component-library first if not — never fabricate a library part inline), compose the screen
  bottom-up from src/design-system/components, then prove the match with a screenshot-diff of the
  running screen against the frame (mandatory to produce; verdict advisory). Writes only under
  product-codebase/. Triggers on: "implement screen", "build the screen", "build the UI from figma",
  "compose the screen in code", "build screen 1:1", "match the figma frame", "screenshot diff",
  "visual parity", "screen doesn't match figma", "build the app UI", or when an approved UI spec with
  a ready Figma frame needs to become a running screen.
---

# Implement Screen — build the UI 1:1 from the Figma frame

> **Develop role, write-scope `product-codebase/`** (screens under `src/screens/**`, the parity
> ledger under `src/screens/`). The **Figma frame is the visual source of truth**; the spec is the
> behavioural contract. A screen built from the spec markdown alone has no visual truth to build
> against — the spec is thin on visuals *by design*. This mode opens the frame, composes the screen
> from the code library to match it, and proves the match. Deep method: chapter
> [`process/19-implement-screen.md`](../../process/19-implement-screen.md).

## Mental model — assembly, not fabrication

A screen is an **organism** assembled from **molecules + atoms** the code library already publishes
(`src/design-system/components/`). You place code components, exactly as the Figma frame places its
instances — you never hand-write raw markup for a button/field/nav/card the library owns. Missing a
part → **grow the library first** (`design-component-library`), then compose. This is the code twin
of the Design harness's `design-screen-compose` ("assembly, not fabrication") — same discipline,
opposite plane.

## Build order (bottom-up, hard)

**atoms → molecules → organisms → screen.** A screen may only be built once every atom/molecule its
frame uses exists in the library, bound to the built tokens. Never assemble a screen before its parts
exist — that forces fabrication, the exact drift this mode prevents.

## Construction parity — build it the way Design built it

Match isn't "looks about right" — Develop **constructs** the screen the same granular way Design
constructs the frame. One method, both planes. Four dimensions, each from the shared source, none
re-invented in code:

- **Tokens** — every colour/spacing/type/radius value binds to a design token (same value as Figma), never a raw hex/px.
- **Components** — compose from `src/design-system/components/` (mirrors the Figma components); never fabricate a parallel element for a part the library owns.
- **Layout model** — reproduce the **`parent → child → grandchild`** container tree with gap/padding bound to the **six semantic spacing tokens**, distribution by `flex-grow` + align (never spacer elements). Canonical definition (referenced, not copied): [`design/process/15-screen-compose.md` → *The parent/child layout model*](../../../../design/process/15-screen-compose.md#the-parentchild-layout-model), and develop chapter [`19-implement-screen.md`](../../../process/19-implement-screen.md#construction-parity--build-it-the-way-design-built-it).
- **Assets** — illustrations & custom graphics come from the exported `src/design-system/assets/` (the same SVG Figma uses); never inline-redraw a graphic.

## Workflow

1. **Figma read gate (hard — never build blind).**
   - Confirm the bridge is live (`figma_get_status`).
   - Resolve the frame pointer from the spec + the `screen-inventory.md` `figma-readiness` row —
     canonical frame name + `node-id`, in the project's Figma file (key from `figma-mapping.json`).
   - **Screenshot the frame** (`figma_take_screenshot` / `figma_capture_screenshot`); read its
     variables/structure as needed (`figma_get_variables`, `figma_get_design_system_kit`,
     `figma_analyze_component_set`). This screenshot is the visual SSOT you build and diff against.
   - **No resolvable frame pointer → STOP.** Spec gap → switch to the Design harness to set the
     `figma-readiness` Figma pointer / amend the spec (asymmetry rule). Do not build from imagination.
2. **Plan (Phase A, read-only).** Map each region of the frame to a `src/design-system/components/*`
   (props/variants) and each illustration/graphic to an exported `src/design-system/assets/*`; sketch
   the `parent → child → grandchild` container tree and the spacing token each gap/padding binds to;
   write a gap report (components, tokens, or **assets** the library lacks → grow first); note the
   spec's states, offline class, and acceptance criteria. **The frame's OS device chrome (status bar
   "9:41", home indicator) maps to _nothing_** — it is Figma mockup furniture, not product UI; skip it
   like a redline (see the chrome rule below).
3. **Grow the library if needed.** Any part the frame uses but the library lacks — component **or
   illustration** — → switch to `design-component-library` (Phase B): add/sync the component, or
   **export the illustration from Figma as SVG** into `assets/`, **then** return here. Never fabricate
   or inline-redraw. Missing in Figma too → Design harness intake.
4. **Compose (Phase B, writes code).** Assemble the screen from library components + assets as a
   `parent → child → grandchild` container tree, **every gap/padding and colour/type value bound to a
   token** (never a raw hex/px; distribution by `flex-grow` + align, no spacer elements). Reproduce
   the frame's structure and the spec's behaviour/states — [construction parity](#construction-parity--build-it-the-way-design-built-it).
5. **Cover the ACs with tests** (`test-author` sub-agent), co-located `*.test.tsx`.
6. **Parity check (mandatory to produce, advisory verdict).** Serve the screen (`/dev` or
   `/s/SCR-xxx`), screenshot it at the frame's device size, then compute the evidence:
   `scripts/parity-diff frame.png screen.png --ignore-top <status-bar px> --ignore-bottom
   <home-indicator px>` — it emits the diff image (drift in red, excluded OS chrome tinted, never
   silently dropped) and the numeric drift. Then **read** the diff across the four parity
   dimensions: typography, colour, **spacing / the parent-child-grandchild tree**, component
   variants, **illustrations (the exported asset, not a redraw)**, layout, states. Append the
   ledger row with `--ledger src/screens/parity-ledger.md --screen … --frame-name … --spec …
   --verdict match|drift` and attach **both screenshots + the diff image** to the PR. Report every
   real drift plainly.
7. **PR** linking the spec, with the parity diff attached. A human gates the merge.

## Dependency check

- **Hard upstream:** `design-component-library` (the code atoms/molecules, token build, **and
  exported asset library** this mode composes from). Library incomplete for this frame → grow it first.
- **Visual SSOT (read-only):** the Figma frame, via the figma-console MCP bridge.
- **Behaviour SSOT (read-only):** the driving `SPEC-<area>-<n>` + `screen-inventory.md` (frame
  pointer, `figma-readiness`).

## Rules (non-negotiable unless marked)

- **Open the frame before you build.** Building a screen without viewing its frame is the mistake
  this mode exists to stop. Hard gate.
- **Assemble from the library; never fabricate a library part inline.** Components AND illustrations
  come from the library (`components/`, `assets/`); missing → grow first. Never inline-redraw a graphic.
- **Construction parity (hard)** — same tokens, same components, the same `parent → child →
  grandchild` container model (spacing bound to the six semantic tokens; grow+align, no spacer
  elements), same exported assets. Design's method and Develop's are one method.
- **Never build OS device chrome.** The frame's status bar ("9:41", signal/battery) and home-indicator
  bar are mockup furniture — the OS draws the real ones. Reproduce neither, not even a gated "dev-only"
  one (that exact mistake shipped a fake "9:41" clock to the PWA). Reserve their space with
  `env(safe-area-inset-*)` at the app shell, not with a placeholder element inside a screen.
- **Bottom-up order** — atoms/molecules (+ assets) exist before the screen is composed.
- **Every screen carries a parity diff** — frame vs running screen, in the PR + the parity ledger.
  Producing it is mandatory; the *verdict* is advisory (a human reads it and decides — drift is
  consciously resolved, never silently shipped).
- **Token values are not patched in screens** — a font/colour mismatch is a
  `design-component-library` re-sync from live Figma, not a per-screen override.
- **If the frame is wrong, switch to Design** — a traceable amendment, never a silent code deviation.
- **Write only under `product-codebase/`.**

## Parity ledger (`product-codebase/src/screens/parity-ledger.md`)

One row per screen checked — advisory, code-side evidence. `scripts/parity-diff --ledger` appends
it (seeding a fresh ledger from this skill's template) with the measured `px-diff N%` embedded in
the notes; the verdict you pass is the human/agent reading of the diff, never the number alone:

```markdown
<!-- artifact: product-codebase/src/screens/parity-ledger.md | mode: implement-screen | updated: <DATE> -->

# Screen ↔ Figma frame parity ledger (advisory)

| Screen (SCR) | Figma frame (name · node-id) | Checked | Verdict | Drift notes | Spec |
|---|---|---|---|---|---|
| SCR-001 Welcome | Onboard · Welcome · 4:3391 | 2026-07-11 | drift | body font mono vs TASA Explorer (→ token re-sync) | SPEC-onb-1 |
```

Screenshots live in the PR (binary); the ledger is the greppable index.

## Outputs

- The screen under `src/screens/<area>/`, composed from `src/design-system/components/*`, token-bound.
- Co-located tests covering the spec's acceptance criteria.
- A `parity-ledger.md` entry (via `scripts/parity-diff --ledger`) + the frame/running-screen
  screenshots and the `*.parity-diff.png` evidence image attached to the PR.

## Figma MCP

Uses the **figma-console MCP** (tools from the `figma-console` MCP server, wired in this harness's
agent adapters — `adapters/claude/mcp.json`, `adapters/codex/config.toml` →
`scripts/mcp/figma-console-mcp`) — **read-only** here (status, screenshots, variables, design-system
kit, component-set analysis). This mode never mutates Figma; the frame is owned upstream by the
Design harness. On Claude Code the read/screenshot tools are allow-listed in
`adapters/claude/settings.json` so the frame probe is frictionless.
