# Wireframes

> **Design role** | Mode: `design-wireframe` | Method SSOT — change it through `workflow-update`.

## Why this matters

When stakeholders review polished prototypes, they give feedback on visual polish — colours, fonts,
spacing — instead of structure. This is the fidelity trap: high fidelity signals "this is finished,
critique the surface" rather than "this is a draft, challenge the structure." By the time someone says
"actually, this whole screen shouldn't exist," hours are already sunk into Figma and code.

Clickable ASCII wireframes solve this. Their deliberate roughness creates psychological permission for
fundamental feedback. They validate flow, layout, and content hierarchy at near-zero cost — before any
Figma investment.

## The mental model

You are sketching on a whiteboard with a marker, except the whiteboard is clickable. Stakeholders walk
through the flow, tap between screens, and experience the information architecture — without anything
visual to distract them. The wireframe answers: "Are the right screens here? Does the flow make sense?
Is the content grouped correctly? Is anything missing?" It does **not** answer "Does it look good?"

## Position in the Develop pipeline

```
Spec ──► ASCII Wireframe ──► Figma Screens ──► Prototype
(intent)  (flow + layout      (visual           (interaction
           validation)         execution)         fidelity)
```

Wireframes are a **validation gate**, not a sync node. They do not participate in the Develop sync
loop (which stays three nodes: Spec ↔ Figma ↔ Prototype). They are created from specs, reviewed for
structural feedback, fed back into the spec, and **archived** when Figma execution begins — never
maintained alongside Figma, no drift detection.

## Inputs

| Artefact | Provides | Path |
|---|---|---|
| Specs | frame inventory, layout, components, content, states | `product-context/specs/SPEC-*.md` |
| Walking skeleton | flow order for wiring screens | `requirements/stories/walking-skeleton.md` (read-only) |
| Screen inventory | screen list and purposes | `requirements/ia/screen-inventory.md` (read-only) |

## Process

**0. Upstream sync + traceability.** Every wireframed screen traces to a spec — wireframe nothing
un-spec'd. Run `scripts/sync-status`; compare recorded spec versions; rebuild only affected wireframes.

**1. Scaffold** `product-context/design/wireframes/` (`screens/`, `feedback/`, `archive/`). Copy the
`wireframe-style.css` template to `screens/style.css` — static, never regenerated.

**2. Build screen by screen.** Per spec: frame inventory → how many wireframes; layout hierarchy →
arrangement; components → labels match exactly; states → each significant state its own page; content
spec → real labels, never lorem ipsum. Render ASCII (box-drawing `┌ ┐ └ ┘ ├ ┤ ─ │`, `↓`/`→` for
auto-layout, `[sticky]`/`[scrollable]`/`[collapsed]`, `(optional)`, `{SlotName}`, max 72 chars). Wrap
in HTML with the shared stylesheet, the review-framing header, and a footer (screen, spec ref, frame
number). One file per frame per significant breakpoint.

**3. Wire navigation.** Walking skeleton as primary flow: mark `[▸ Label →]`, link to target files,
wire IA navigation, add secondary-flow links, ensure every screen is reachable from the index.

**4. Add review framing.** Header on every page: *"You're reviewing STRUCTURE and FLOW. What's missing?
What's in the wrong place? What shouldn't be here?"*

**5. Generate index** (`screens/index.html`): screen map, flow diagram, legend, entry point.

**6. Stakeholder review gate.** Per round, copy the `wireframe-feedback` template to
`feedback/round-N.md`. Collect structured feedback per screen (missing / wrong / unnecessary /
misplaced) and at the flow level.

**7. Incorporate feedback.** Update the relevant **spec** (a hand-off to `design-canvas`), regenerate
affected wireframes, record the round in the manifest.

**8. Archive.** When Figma execution begins: move HTML to `archive/`, note the date. No longer maintained.

## Fidelity anchoring rules (non-negotiable)

1. **Visual anchoring.** Monospace, box-drawing, no colour except a single accent for clickable
   regions. No CSS mistakable for design intent; no images, icons, gradients.
2. **Review framing.** The header prompt on every page resets expectations.
3. **Feedback capture.** The structured template feeds back into the **spec**, never into Figma.
4. **Deliberate disposability.** Archived when Figma starts.
5. **Naming discipline.** This is `design-wireframe`, never "lo-fi prototype"; the directory is
   `wireframes/`. Language shapes perception.

## Visual conventions

Box-drawing `┌ ┐ └ ┘ ├ ┤ ─ │`; component labels match spec component names exactly; `↓`/`→`
auto-layout direction; `[sticky]`/`[scrollable]`/`[collapsed]`; `(optional)`; `{SlotName}`; clickable
`[▸ Label →]`; `── breakpoint NNNpx ──` separators; max 72 chars.

## Outputs

| File | Type | Contains |
|---|---|---|
| `product-context/design/wireframes/manifest.md` | synthesis | screen-to-file mapping, review status, round history |
| `product-context/design/wireframes/screens/*.html` | synthesis | clickable ASCII wireframe pages |
| `product-context/design/wireframes/screens/style.css` | pure template | shared monospace stylesheet — never regenerated |
| `product-context/design/wireframes/feedback/round-N.md` | pure template | structured feedback capture per round |

## Rules

- **Specs are the source.** Changes go to the spec first, then regenerate.
- **Component labels must match** spec component names. No invented names.
- **Use real content** from the spec; lorem ipsum defeats content validation.
- **Walking skeleton first**, then secondary flows.
- **One wireframe per frame per significant breakpoint.**
- **Wireframes are disposable** — archived when Figma starts, never synced.
- **If stakeholders comment on aesthetics, it's too refined** — strip it back.
- **Soft gate for composition** — `figma-screen-compose` warns if no wireframe exists (designer can proceed).

## Feeds into

- **[Canvas → Spec](13-canvas.md)** — stakeholder feedback flows back as spec updates
- **Figma Page Setup / Component** — wireframe layout provides spatial reference and build order
