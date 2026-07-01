# Visual Design

> **Design role** | Mode: `design-visual` | Method SSOT — change it through `workflow-update`.

## Why this matters

Visual design establishes **why** specific visual choices were made — so that when tokens are created,
they carry intent, not arbitrary values. A palette without rationale is a set of hex codes. A palette
with rationale ("this blue conveys clinical trust at AA contrast") is a design-system foundation.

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

## Token handoff

The rationale feeds the Develop role's token build, which produces a 3-level system (Primitives →
Semantic → Component). For the handoff to be unambiguous:

- **Colour → primitives.** Define the full step scale per hue (each step = one primitive). State the
  **dark-mode inversion rule** (step 100 light ↔ step 10 dark; mid-range 40–60 shared or adjusted —
  document exceptions; pure white/black anchors don't invert). Include a table mapping each semantic
  role (background, surface, border, text, interactive, success, warning, error, info) to its
  light-mode and dark-mode step.
- **Typography → primitive + semantic.** Each named style is built from **6 independent tokens**:
  family, weight, size, line height, paragraph spacing, letter spacing. Document all six per style,
  named to match the semantic token names (`text/body/default`, `text/heading/h1`).
- **Spacing / visual language → primitives.** Express the spacing scale as a named sequence
  (`space-1 = 4px` …). Name every discrete radius / elevation / grid value, even if there are two or three.

## Outputs

| File | Contains |
|---|---|
| `product-context/design/visual/brand-attributes.md` | personality spectrum, visual principles |
| `product-context/design/visual/color-rationale.md` | palette + rationale, WCAG contrast, dark-mode strategy |
| `product-context/design/visual/typography-rationale.md` | fonts, type scale (6 properties), hierarchy |
| `product-context/design/visual/visual-language.md` | spacing, elevation, radius, iconography, grid |

## Rules

- Every colour choice needs a rationale — "it looks good" is not sufficient.
- All text colours note WCAG contrast. Min 4.5:1 body, 3:1 large/UI.
- The spacing scale must be mathematical (multiples of 4 or 8).
- Typography considers screen rendering, licensing, and tool availability.
- Dark mode is a defined strategy, not a colour invert.
- Visual choices trace back to brand attributes — resolve contradictions.

## Feeds into

- **Token build (Develop)** — colour, type, and spacing become tokens (see Token handoff)
- **[Accessibility](10-accessibility.md)** — palette needs contrast auditing
- **[Canvas → Spec](13-canvas.md)** — visual specs inform density and token usage per screen
