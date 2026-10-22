---
name: design-visual
description: >
  Writes the visual language as value-free guidance in FOUNDATION.md: brand attributes and the
  reasoning behind colour, typography, spacing and iconography, which gives the Figma variables
  their intent. Triggers on: "visual language", "brand attributes", "colour rationale",
  "typography", "spacing philosophy", "look and feel". Not for building tokens or components in
  Figma (design-foundation-library).
---

# Visual design — the reasoning behind every token

> **Design role.** Writes one file, `design/foundation-library/FOUNDATION.md`. Run
> **Before you write** and **Close out** in the Design role rules (always loaded). Why: chapter
> [`08-visual.md`](../../process/08-visual.md).

Visual truth lives in three places. Figma holds the detailed UI. Code holds the token values
(`product-codebase/src/design-system/`, built from Figma). This mode writes the third: the
reasoning that gives each token its intent.

## Hard rules

- **Value-free.** Name the role or token and its rule; never write a hex code or a pixel value. A
  value written here belongs in Figma or code instead.
- **Every colour has a reason**: a brand attribute, accessibility or domain meaning. "It looks
  good" is not one.
- **Every colour rationale states its WCAG contrast intent** against its background: at least
  4.5:1 for body text, and 3:1 for large text and UI.
- **Dark mode is a strategy** (shifted backgrounds, adjusted contrast), not an inversion.
- **The spacing logic is deliberate**, a grid or hand-tuned. Document it; never force a grid onto
  a product that does not use one.
- **Every choice traces to a brand attribute.** Resolve contradictions rather than keeping both.

## Inputs (read-only)

`research/design-brief.md` (principles), `research/user-models/personas/` and
`behavioral-archetypes.md` (context and density), and `requirements/ia/` (content density).

## Workflow — one section of FOUNDATION.md per step

1. **Brand attributes.** Place the product on each spectrum (playful to serious, casual to formal,
   simple to complex, bold to restrained, warm to cool), each with a reason tied to the domain and
   the users. Derive three to five visual principles.
2. **Colour rationale.** For each semantic role (interactive, background, surface, text, success,
   warning, error, info): why it exists and its contrast intent. State the dark-mode strategy.
3. **Typography.** The heading, body and data fonts, each with a reason that covers screen
   rendering, licensing and availability in Figma; the logic of the scale and hierarchy; the role
   of each named style.
4. **Spacing, layout and iconography.** The spacing philosophy, the parent and child layout model,
   the intent behind elevation and radius, and the icon style, stroke and source.

*Done when* FOUNDATION.md has its five sections (brand attributes, colour rationale, typography,
spacing and layout, iconography) and contains no literal value.

## What uses it

| Guidance | Used by |
|---|---|
| Colour roles, type roles, spacing, dark-mode strategy | the Figma variables, then Develop's token build |
| Colour combinations | `design-accessibility`, which audits every text colour for contrast |
| Density and token naming | each spec's Visual section (non-blocking) |
