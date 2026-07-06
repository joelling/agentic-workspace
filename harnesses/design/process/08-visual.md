# Visual Design

> **Design role** | Mode: `design-visual` | Method SSOT — change it through `workflow-update`.

## Why this matters

Visual design establishes **why** specific visual choices were made — the **Foundation style guidance**
that gives the tokens their intent. It is **value-free**: the visual truth lives in **Figma** (the
source of truth for detailed UI) and the token **values** in **code**
(`product-codebase/src/design-system/`). This mode writes the *rationale and rules*, not the hex codes —
a palette with rationale ("this blue conveys trust at AA contrast") is a foundation; the hex behind it
lives in Figma and code.

## The mental model

You are defining the product's visual personality. Every choice — colour, typography, spacing,
density — traces back to brand attributes and user needs. Ask: does it match the product's personality
(serious vs. playful, dense vs. spacious)? Does it serve the primary persona's context? Does it meet
accessibility requirements?

## Inputs (read-only)

- `research/design-brief.md` — principles guide visual direction
- `research/user-models/personas/`, `.../archetypes/` — user context affects density and complexity
- `requirements/ia/` — content density affects spacing decisions

## Upstream sync

**On entry:** run `scripts/sync-status`; report and classify any change; re-process the delta
incrementally. **On completion:** bump provenance on changed outputs; report stale downstream
(accessibility, canvas, token build).

## Process

**0. Check upstream + alignment.** Visual choices trace to brand attributes and a documented user
need. Question any choice that can't be connected.

**1. Define brand attributes.** Position on personality spectrums (playful↔serious, casual↔formal,
simple↔complex, bold↔restrained, warm↔cool), each with a rationale tied to domain and users. Derive
3–5 visual principles.

**2. Choose colours with rationale.** Every colour answers "why?". Primary palette (interactive,
background, surface, text); semantic colours **with WCAG contrast ratios**; domain-specific colours;
the full step scale per hue; the dark-mode strategy.

**3. Select typography with rationale.** Fonts (headings, body, monospace/data); the type scale
(sizes, line heights, use cases); hierarchy rules.

**4. Define the visual language.** Spacing philosophy (4px/8px grid, density, named mathematical
scale); elevation/depth; border radius; iconography; grid & layout.

## Token handoff — via Figma, into code

The rationale here gives the tokens their **intent**; it does **not** enumerate values. Values are set
in **Figma** (the 3-tier `component → semantic → primitive` variable system — the visual SoT) and
compiled in **code** (`product-codebase/src/design-system/` — the DTCG source + Style-Dictionary build,
refreshed from Figma). Hand off *intent*, not tables:

- **Colour.** Name each semantic role and *why* (e.g. "reward = gold, love = blossom; chrome stays
  neutral"), and the dark-mode intent. The step scales + hex live in Figma/code.
- **Typography.** Name each style's role and hierarchy; the family/weight/size values bind in Figma.
- **Spacing / layout.** State the density philosophy + the parent/child layout model (see
  `FOUNDATION.md`); the px live in Figma/code.

## Outputs

| File | Contains |
|---|---|
| `product-context/design/foundation-library/FOUNDATION.md` | the single **Foundation style-guidance** doc — brand attributes + colour / typography / spacing / iconography **rationale and rules**, value-free. Colour rationale notes WCAG contrast intent; the values live in Figma + code. |

> **`design/visual/` is retired** as an output location — its four rationale files consolidate into the
> one value-free `FOUNDATION.md` (the design-context "Foundation"). Overlap removed on purpose.

## Rules

- **Value-free.** State the rationale and the token *name/rule*, never the hex/px — values live in
  Figma (SoT) + code. If a line here carries a literal value, it is in the wrong plane.
- Every colour choice needs a rationale — "it looks good" is not sufficient.
- All colour rationale notes WCAG contrast intent. Min 4.5:1 body, 3:1 large/UI.
- The spacing scale is deliberate (mathematical *or* hand-tuned) — document the logic; don't force a grid the product doesn't use.
- Typography considers screen rendering, licensing, and tool availability.
- Dark mode is a defined strategy, not a colour invert.
- Visual choices trace back to brand attributes — resolve contradictions.

## Feeds into

- **Figma variables + token build (code, Develop)** — the rationale gives the Figma variables + the
  Style-Dictionary build their intent (see Token handoff); values live there, not here
- **[Foundation library](17-foundation-library.md)** — `FOUNDATION.md` is its style-guidance input
- **[Accessibility](10-accessibility.md)** — colour rationale needs contrast auditing
- **[Canvas → Spec](13-canvas.md)** — Foundation guidance informs density + token *naming* per screen (non-blocking; Figma is the visual truth)
