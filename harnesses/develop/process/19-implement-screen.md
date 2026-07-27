# Implement Screen — build the UI 1:1 from the Figma frame

> **Role: Develop** | Skill: `implement-screen` | Write-scope: `product-codebase/` (screens under
> `src/screens/**`; the parity ledger under `src/screens/`)
>
> The code-side mirror of the Design harness's `design-screen-compose` (chapter
> [`design/process/15-screen-compose.md`](../../design/process/15-screen-compose.md)). Where that
> mode **assembles a Figma frame** from published components, this mode **assembles a running screen
> in code** from the code library — to match that same frame. The Figma frame is the **visual source
> of truth**; the spec is the behavioural contract. You need **both** to build a screen.

This chapter is the deep method behind the `implement-screen` skill. Read it before building any
screen, and whenever a parity call the skill's tables don't settle.

## Why this mode exists (the mistake it prevents)

The spec is **thin by design on visuals** — the Design harness rule is *"the spec references Figma
for visual truth … it does not transcribe layout/visual."* So a screen built from the spec markdown
**alone** has no visual truth to build against: it reconstructs layout, spacing, and typography from
behavioural acceptance criteria, which cannot reproduce a frame. That produces UI that passes its
tests and still looks nothing like the approved design (the Slice-0 lesson: an entire app rendered in
the wrong typeface because the frame was never opened and the tokens were never re-checked against
live Figma). **This mode closes the half of the contract `/implement-spec` used to skip: open the
frame, build to it, and prove the match.**

## Mental model — assembly, not fabrication (in code)

A screen is an **organism** composed from **molecules** and **atoms** the code library already
publishes. You do **not** hand-write raw markup for a button, a field, a nav bar, a card — you place
the code component, exactly as the Figma frame places its instance. If the library doesn't yet have a
part the frame uses, you **grow the library first** (`design-component-library`), then compose — you
never fabricate the missing part inline. Composition is assembly; fabrication is the anti-pattern.

```
Design harness — Figma frame (visual SSOT)   Design harness — SPEC-<area>-<n> (behaviour SSOT)
        │  canonical name + node id                     │  states · a11y · offline · AC · traceability
        └───────────────┬───────────────────────────────┘
                        ▼
        ┌──────────────────────────────────────────────┐
        │ Develop — implement-screen                     │
        │  resolve frame → confirm library covers it →   │
        │  compose screen from library → screenshot-diff │
        └───────┬────────────────────────────────────────┘
                │ writes product-codebase/src/screens/**
                ├─► screen composed from src/design-system/components (never raw markup)
                └─► parity-ledger.md entry + PR screenshot-diff (frame vs running screen)
```

## The build order is bottom-up (hard)

Mirror the design phase's own order — **atoms → molecules → organisms → screen** — in code:

1. **Atoms & molecules first** — the code library (`design-component-library`,
   `src/design-system/components/`). A screen may only be built once every atom/molecule its Figma
   frame uses exists in the library, bound to the built tokens. Missing a part → **grow the library
   first** (see [Missing-part handling](#missing-part-handling-no-fabrication)).
2. **Organism / screen last** — this mode. Compose the published code components into the screen,
   reproducing the frame's structure and the spec's behaviour.

Never invert this. A screen assembled before its parts exist forces fabrication, which is the exact
drift this mode prevents.

## Construction parity — build it the way Design built it

Matching a frame is not just "looks about right." Develop must **construct** a screen the same
granular way the Design harness constructs it in Figma — one method, both planes. Design cannot work
one way and Develop another; that is how the two drift. Four dimensions, each sourced from the shared
truth, none re-invented in code:

| Dimension | The rule | Shared source |
|---|---|---|
| **Tokens** | Every colour/spacing/type/radius value binds to a design token — never a raw hex/px. Same token, same value as Figma. | `design-component-library` token build (from live Figma variables) |
| **Components** | Compose from the code component library that mirrors the published Figma components. Never fabricate a parallel element for something the library owns. | `src/design-system/components/` (← Figma Components) |
| **Layout model** | Reproduce the **parent → child → grandchild** container hierarchy and its spacing-token bindings — the *same* model Design enforces in Figma auto-layout. See below. | design `15-screen-compose.md` → *The parent/child layout model* |
| **Assets** | Illustrations & custom graphics come from the exported **asset library** — the same SVG Figma uses. Never inline-redraw a graphic. | `src/design-system/assets/` (← Figma Icons & Illustrations) |

### The parent/child/grandchild layout model (in code)

The Design harness builds every frame as a strict **`parent → child → grandchild` auto-layout tree**
where **all spacing binds to a token, including zero** (six semantic spacing tokens; distribution by
grow + align, never spacer frames). This is the house layout contract — its canonical definition is
[`design/process/15-screen-compose.md` → *The parent/child layout model*](../../design/process/15-screen-compose.md#the-parentchild-layout-model)
(**referenced, not copied** — do not re-transcribe the token table here; read it there).

**Translate it faithfully into code** — the geometry must be a function of the *same* tokens, so the
whole app re-breathes when a base value changes, exactly as in Figma:

- **`parent` / `child` / `grandchild` → container elements** (flex/grid), one per tier — the content
  region (`parent`), its semantic blocks (`child`: header · form · actions · footnote …), and tight
  tight clusters of ≥2 loose atoms — text *or* placed components — on either axis (`grandchild`):
  a title+subtitle stack and a two-button action row are the same tier, so both bind
  `--spacing-grandchild-gap`. A padded box is a **component**, not a tier; a single-child wrapper is
  a **crop frame**, not a tier.
- **Gap and padding bind to the same six spacing tokens** (`--spacing-parent-gap`,
  `--spacing-parent-padding`, `--spacing-child-gap`, `--spacing-child-padding`,
  `--spacing-grandchild-gap`, …) — never a raw px. A declared zero binds to `--spacing-0`, never an
  unset default.
- **Distribution is `flex-grow` + alignment, never spacer elements.** To centre or pin, grow the
  content container and set its main-axis alignment (`center` / `flex-start`) — the code analogue of
  `layoutGrow` + `primaryAxisAlignItems`. No empty pushing `<div>`s.
- **Component internals are out of scope** — a `Card` / `TextInput` owns its own spacing; the screen
  composes only the *between-block* rhythm.

If the project's tokens don't yet expose the six semantic spacing tokens, that is a
`design-component-library` gap (grow the token build from Figma) — not a reason to hardcode spacing.

## The Figma read gate (mandatory — you cannot build a screen blind)

Before any screen code is written:

1. **Resolve the frame.** Read the frame pointer the spec (and the `screen-inventory.md`
   `figma-readiness` row) carries — canonical frame name + `node-id`, in the project's Figma file
   (whose key is recorded in `src/design-system/figma-mapping.json`). Confirm the figma-console
   bridge is live (`figma_get_status`).
2. **View it.** Screenshot the frame (`figma_take_screenshot` / `figma_capture_screenshot`) and read
   its structure/variables as needed (`figma_get_variables`, `figma_get_design_system_kit`,
   `figma_analyze_component_set`). This screenshot is the visual SSOT you build against and diff
   against later.
3. **No resolvable frame pointer → STOP and flag.** A spec that references a screen but carries no
   resolvable Figma frame is a **spec gap**. Per the asymmetry rule, **switch to the Design harness
   to amend the spec / set the `figma-readiness` pointer** — do not build the screen from imagination.

> **This step is a hard gate even though parity is advisory.** The prior failure was not a weak
> gate — it was **no comparison at all**. Opening the frame is non-negotiable; the *verdict* on how
> close the match is is where human judgement (advisory) comes in.

### What NOT to build: OS device chrome (status bar, home indicator)

Figma frames mock a screen **inside** a device: they draw the iOS status bar (the "9:41" clock,
signal/battery glyphs) and the home-indicator bar around the actual content. **That chrome is Figma
mockup furniture, not product UI.** Never reproduce it in code — no simulated status bar, no fake
clock, no home-indicator element, not even a hidden/gated one.

- **The OS already draws it.** In the running app (and the deployed PWA) the platform renders its own
  status bar and home indicator. A simulated copy is redundant, steals vertical space, and leaks into
  production as a fake clock stuck at "9:41" (this happened — a gated "dev-only" status bar shipped).
- **The safe area is the app shell's job, not a component's.** Reserve the OS chrome's space with
  `env(safe-area-inset-*)` at the shell/layout level (with `viewport-fit=cover`) — not by drawing a
  placeholder bar inside a screen.
- **When the frame's top/bottom is device chrome, map it to nothing.** In the Phase-A component matrix,
  the status-bar and home-indicator regions of the frame resolve to **no component** — skip them, the
  same way you would skip a Figma annotation or a redline.

The parity check treats this region as expected drift — see [the parity check](#the-parity-check-mandatory-to-produce-advisory-verdict).

## Two-phase composition (Plan / Execute)

Mirrors the house Phase A/B pattern — reason about the frame before writing code.

### Phase A — Plan (read-only, no code written)
Read the spec + the frame screenshot together. Produce a short composition plan:
- **Component matrix** — which `src/design-system/components/*` each region of the frame maps to,
  with the prop/variant values the frame and spec imply.
- **Layout tree** — the `parent → child → grandchild` container structure (header · content ·
  actions · footnote …) and which of the six semantic **spacing tokens** each gap/padding binds to
  (never a raw px/hex — [construction parity](#construction-parity--build-it-the-way-design-built-it)).
- **Assets** — which illustrations / custom graphics the frame uses, resolved to the exported
  `src/design-system/assets/*` (never an inline redraw).
- **Gap report** — parts the frame uses the **library does not yet publish** (components, tokens, or
  **assets** → grow the library first); ambiguous content.
- **Behaviour/AC** — the states, offline class, and acceptance criteria from the spec this screen
  must satisfy.

### Phase B — Execute (writes code)
Compose the screen from library components + assets per the plan, region by region, as a
`parent → child → grandchild` container tree with **every gap/padding and every colour/type value
bound to a token** (never a raw value; distribution by `flex-grow` + align, never spacer elements).
Cover the spec's acceptance criteria with tests (the `test-author` sub-agent helps). Then run the
[parity check](#the-parity-check-mandatory-to-produce-advisory-verdict).

## Missing-part handling (no fabrication)

When the frame uses a part the code library does not yet publish — an atom/molecule **or an
illustration/custom graphic** — **do not hand-write or inline-redraw it in the screen.** Instead:

1. **Grow the library first** — switch to `design-component-library` (Phase B): add/sync the missing
   code component from its published Figma component (bound to the built tokens), or **export the
   missing illustration/graphic from Figma as SVG** into `assets/`.
2. **Then compose** the screen from the now-complete library.
3. If the part is missing **in Figma too** (no published component/asset to mirror), that is an
   upstream gap → flag it and switch to the Design harness (`design-foundation-library` intake). Do
   not invent a component or draw a graphic the design system hasn't sanctioned.

This is the code analogue of `design-screen-compose`'s `[MISSING]` placeholder + intake routing:
the screen mode never *creates* library parts; it consumes them and routes gaps to the library mode.

## The parity check (mandatory to produce, advisory verdict)

Once the screen is composed, **prove the match** — this is the step the old loop lacked entirely:

1. **Render the running screen.** Serve it (dev gallery `/dev`, or the screen's `/s/SCR-xxx` route)
   and screenshot it at the **frame's own device size** (e.g. 393×852 for an iPhone-sized mobile frame).
2. **Diff mechanically — `scripts/parity-diff`.** The evidence is computed, not eyeballed:

   ```sh
   scripts/parity-diff frame.png screen.png \
     --ignore-top 47 --ignore-bottom 34        # the frame's OS chrome bands (per device)
   ```

   It emits a **diff image** (pale frame, drift in red, excluded chrome tinted blue — the
   exclusion is visible, never silent) and the **numeric drift** (`N differing px, P%` at a
   per-channel threshold that absorbs antialiasing, default 24). The `--ignore-*` bands implement
   [What NOT to build](#what-not-to-build-os-device-chrome-status-bar-home-indicator): the OS
   chrome the app doesn't render is carved out of the comparison *and shown as carved out*. A
   dimension mismatch (screen captured at the wrong device size) exits 2 — that is a capture
   error to fix, not a diff. Stdlib-only; no install needed.
3. **Read the diff — the four dimensions.** The numbers say *how much*; a human/agent reading the
   diff image says *what and why*. Walk the four
   [construction-parity](#construction-parity--build-it-the-way-design-built-it) dimensions:
   **typography** (family, weight, size), **colour**, **spacing rhythm / the
   parent-child-grandchild container tree**, **component variants**, **illustrations & graphics
   (the exported asset, not a redraw)**, layout structure, and states — and name each real drift's
   resolution route.
4. **Write the verdict** — record the parity entry (`parity-diff --ledger … --verdict …` appends
   the row with the measured px-diff embedded; see [Outputs](#outputs)) and attach **both
   screenshots + the diff image** to the PR. State each drift plainly.

**The verdict is advisory, not a hard block** (project decision): drift is reported *loudly* and must
be **consciously resolved** — either fixed in code, or, if the frame itself is wrong, flagged to
Design (asymmetry rule). What is **not** allowed is the Slice-0 failure mode: drift silently shipped.
Advisory means *a human decides*, not *nobody looks*. Producing the diff is mandatory; ignoring it is
not an option the mode offers.

> **Token drift is out of this mode's hands.** If the parity gap is a *token* mismatch (wrong font,
> wrong colour value), the fix is not in the screen — it is a `design-component-library` token
> re-sync from live Figma (chapter [18](18-component-library.md)). Screens consume tokens; they do
> not patch them.

## Outputs

- **The screen**, composed from `src/design-system/components/*` (never raw markup for a library
  part), every value token-bound, under `product-codebase/src/screens/<area>/`.
- **Tests** covering the spec's acceptance criteria, co-located (`*.test.tsx`).
- **A parity-ledger entry** — appended to `product-codebase/src/screens/parity-ledger.md` by
  `scripts/parity-diff --ledger` (it seeds a fresh ledger from the skill template): screen id
  (`SCR-NNN`), Figma frame name + `node-id`, date checked, verdict (`match` / `drift` + notes,
  with the measured `px-diff N%` embedded), driving `SPEC-<area>-<n>`. Advisory evidence,
  greppable, code-side (Develop's write-scope).
- **PR attachments** — the frame screenshot, the running-screen screenshot, and the
  `*.parity-diff.png` evidence image, in the PR that links the spec. A human gates the merge.

## Gates

| Gate | Kind | Rule |
|---|---|---|
| Frame resolved | **hard** | No screen code before its Figma frame is resolved and screenshotted. No resolvable pointer → flag the gap, switch to Design. |
| Library covers the frame | **hard** | Every part the frame uses — atom/molecule **and illustration/graphic** — exists in the code library first (`components/`, `assets/`). Missing → grow the library (`design-component-library`); never fabricate or inline-redraw. |
| Construction parity | **hard** | Same tokens, same components, the same `parent → child → grandchild` container model (spacing bound to the six semantic tokens; grow+align, no spacer elements), same exported assets — the four dimensions, none re-invented in code. |
| Parity check produced | **hard** | A `scripts/parity-diff` run (diff image + numeric drift) + a parity-ledger entry is produced for every screen. Skipping it is not allowed. |
| Parity verdict | **advisory** | Drift is reported loudly and consciously resolved (fix in code, or flag the frame to Design). Not an automated build-fail — a human reads the diff and decides; the number never auto-fails anything. |
| Token-bound values | hard (house style) | Every colour/spacing/type value binds to a built token — never a raw hex/px. |
| Branch + merge | hard | Branch per spec; reference the spec ID in commits; a human gates the PR merge — never self-merge. |

## Non-negotiables

- **Open the frame before you build.** The frame is the visual SSOT; the spec is thin on visuals by
  design. Building a screen without viewing its frame is the mistake this mode exists to stop.
- **Assemble from the library; never fabricate a library part inline.** Missing part (component **or
  illustration/graphic**) → grow the library first (bottom-up), then compose. Illustrations come from
  the exported `assets/` — never inline-redraw a graphic Figma already owns.
- **Construction parity is non-negotiable.** Build the screen the way Design built the frame: same
  tokens, same components, the same `parent → child → grandchild` container model with spacing bound
  to the six semantic tokens (grow+align, no spacer elements), same exported assets. Design's method
  and Develop's method are one method — see
  [Construction parity](#construction-parity--build-it-the-way-design-built-it).
- **Every screen carries a parity diff.** Frame vs running screen, attached to the PR, logged in the
  parity ledger. Advisory verdict; mandatory production.
- **Never build OS device chrome.** The Figma frame's status bar ("9:41", signal/battery) and
  home-indicator bar are mockup furniture — the OS draws the real ones. Reproduce neither, not even
  gated "dev-only"; reserve their space with `env(safe-area-inset-*)` at the app shell. See
  [What NOT to build](#what-not-to-build-os-device-chrome-status-bar-home-indicator).
- **Token values are not patched in screens.** A typography/colour mismatch is a
  `design-component-library` re-sync from live Figma, not a per-screen override.
- **If the frame is wrong, switch to Design — don't diverge in code.** The asymmetry rule holds:
  a traceable spec/frame amendment, never a silent code deviation.
- **Write only under `product-codebase/`.** Needing to edit a spec, a requirement, or the Figma
  frame is a signal to switch roles — not to widen scope.

## Relationship to neighbouring modes

| Neighbour | Relationship |
|---|---|
| `design-component-library` (Develop) | **Hard upstream** — supplies the code atoms/molecules and the token build this mode composes from; a missing/incorrect part routes here first. |
| `design-screen-compose` (Design harness) | **The Figma-side twin** — it assembles the frame; this mode assembles the running screen to match it. Same discipline, opposite plane. |
| `/implement-spec` (command) | The orchestrator — for a UI spec it runs the [Figma read gate](#the-figma-read-gate-mandatory--you-cannot-build-a-screen-blind) → library check → this mode → parity check, per screen. |
| The driving `SPEC-<area>-<n>` | Behaviour SSOT + carrier of the Figma frame pointer; traceability anchor. A spec with no frame pointer is a gap to flag. |
| `design-lint` (base) | Cross-cutting — flags screens with a stale/absent parity-ledger entry, and screen↔frame drift, advisory-only. |

## Triggers

- A UI `SPEC-<area>-<n>` is approved and its Figma frame is `figma-readiness: ready` → build the
  screen through this mode.
- `/implement-spec` reaches a screen-bearing spec → this mode runs per screen (bottom-up: library
  first, then screen, then parity).
- A screen's Figma frame is revised (new frame version) → re-run: re-screenshot, re-diff, resolve
  drift.
- A parity-ledger entry is missing or stale for a shipped screen → re-run the parity check.
