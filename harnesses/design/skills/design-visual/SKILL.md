---
name: design-visual
description: >
  Writes the visual language and the product's composition principles as value-free guidance in
  FOUNDATION.md: brand attributes, the reasoning behind colour, type, spacing and icons, and the
  layout rules every drafted screen follows. Triggers on: "visual language", "brand attributes",
  "colour rationale", "typography", "look and feel", "composition principles", "layout
  principles". Not for building tokens or components in Figma (design-foundation-library).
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
- **Composition principles are declared, specific and reasoned.** Each says what a screen does, in
  this product, and why: "the primary action sits bottom-right on forms, because users finish
  top-to-bottom on a phone", never "be consistent". Label them declared: governance may later
  confirm, refine or overturn one with evidence, but it never waits for evidence to let you state one.

## Inputs (read-only)

`research/design-brief.md` (principles), `research/user-models/personas/` and
`behavioral-archetypes.md` (context and density), and `requirements/ia/` (content density).

## Workflow — one section of FOUNDATION.md per step

Write it with the designer, not for them: propose, then ask. When screen composition finds the
composition principles missing or thin, it sends the designer here before drafting anything.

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
5. **Composition principles.** The product- and domain-specific rules a drafted screen follows,
   each with its reason:

   | Concern | The principle answers |
   |---|---|
   | Density | how much fits on a screen, for these users in their context |
   | Hierarchy | what dominates a screen, and how secondary content is reached |
   | Actions | where the primary action sits, how many a screen offers, how destructive ones are set apart |
   | Navigation | the pattern (tabs, stack, sidebar) and how a user always knows where they are |
   | Data | how lists, tables, numbers and status are presented, and what an empty or partial set looks like |
   | Domain conventions | rules the domain imposes: required disclosures, regulated wording, safety cues |

   Draw them from the design brief's principles, the brand attributes, the personas and any screens
   the designer has already built; ask the designer about each before writing it.

*Done when* FOUNDATION.md has its six sections (brand attributes, colour rationale, typography,
spacing and layout, iconography, composition principles) and contains no literal value.

## What uses it

| Guidance | Used by |
|---|---|
| Colour roles, type roles, spacing, dark-mode strategy | the Figma variables, then Develop's token build |
| Colour combinations | `design-accessibility`, which audits every text colour for contrast |
| Composition principles, density, brand attributes | screen composition's generation brief, before any first draft |
