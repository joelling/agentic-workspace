---
name: design-visual
description: >
  Establishes the visual language and brand expression — colour rationale, typography rationale,
  spacing philosophy, iconography, visual hierarchy — the WHY behind every token value. Answers
  why these colours/type/spacing so that token creation knows what to build. Creates artefacts
  into product-context/design/visual/. Triggers on: "visual design", "brand", "colour palette",
  "typography", "visual language", "moodboard", "look and feel", "aesthetic", "brand attributes",
  "colour rationale", "spacing philosophy", "density", "iconography". Reads requirements/research
  read-only; feeds the spec's visual section and downstream token work.
---

# Visual Design — brand & visual language

> **Quick reference**
> - **Purpose:** Establish visual language — the WHY behind token values.
> - **Inputs (read-only):** design brief / personas (`research/`), IA (`requirements/`) — soft deps.
> - **Outputs:** brand attributes, colour rationale, typography rationale, visual language → `product-context/design/visual/`.
> - **Hard rules:** every colour choice needs a rationale; all text colours need WCAG contrast ratios; the spacing scale must be mathematical.
> - **Common mistake:** choosing colours without documenting WCAG contrast — failures found later force rework.

> **Write-scope.** Writes only to `product-context/design/visual/`. `research/` and
> `requirements/` are read-only. The rationale here feeds the **spec's** visual section and the
> Develop role's token build — it does not itself set tokens.

## Dependency check

Soft inputs (warn if missing, don't block) — read-only:

- `research/design-brief.md` — principles guide visual direction
- `research/user-models/personas/` — user context affects density and complexity
- `research/user-models/behavioral-archetypes.md` — archetype patterns inform information density
- `requirements/ia/` — content density affects spacing and hierarchy

## Step 0 — ground & check staleness

1. **Traceability check.** Visual choices trace back to brand attributes and, behind them, a
   documented user need or principle. If a choice can't be connected, question whether it belongs.
2. **Staleness sweep.** Run `scripts/sync-status`. If upstream changed, report the delta
   (additive / corrective / structural) and ask: re-process or proceed? Process the delta incrementally.

## Workflow

### Step 1 — brand attributes

Position the product on personality spectrums (playful↔serious, casual↔formal, simple↔complex,
bold↔restrained, warm↔cool), each with a rationale tied to domain and users. Derive 3–5 visual
principles. Create `product-context/design/visual/brand-attributes.md`.

### Step 2 — colour rationale

Every colour choice answers "why?". Document the primary palette (interactive, background, surface,
text) with rationale; semantic colours (success/warning/error/info) **with WCAG contrast ratios**;
domain-specific colours if any; the full step scale per hue (maps to primitive tokens); and the
**dark-mode strategy** (not just "invert" — shifted backgrounds, adjusted contrast, mirrored steps).
Create `product-context/design/visual/color-rationale.md`.

> Include a table mapping each semantic role (background, surface, border, text, interactive,
> success, warning, error, info) to its **light-mode step and dark-mode step** — the dark-mode
> inversion rule the token build depends on.

### Step 3 — typography rationale

Choose fonts (headings, body, monospace/data) with rationale; define the type scale (sizes, line
heights, use cases). The token system builds each named style from **6 independent properties** —
font family, weight, size, line height, paragraph spacing, letter spacing — so document all six for
every named style (e.g. Body/Default, Heading/H1), not just size and weight. Name styles to match
the semantic token names that will appear downstream (e.g. `text/body/default`). Create
`product-context/design/visual/typography-rationale.md`.

### Step 4 — visual language

Define the rest: spacing philosophy (4px or 8px grid, density, **named** mathematical scale —
`space-1 = 4px` …), elevation/depth, border radius scale, iconography (style, size grid, stroke,
source), grid & layout (columns, gutter, max width, breakpoints). Name every discrete value, even if
there are only two or three. Create `product-context/design/visual/visual-language.md`.

## Create — paths & provenance

Stamp a provenance header on first write; bump the delta on re-processing:

```
<!-- artifact: product-context/design/visual/color-rationale.md | mode: design-visual | updated: <DATE> | evidence: design-brief.md@vN, personas/@vN -->
```

Create parent dirs on first write. Never write outside `product-context/design/**`.

## Bridge to the spec, tokens & accessibility

| Visual artefact | Consumed by | How |
|---|---|---|
| Colour scale + semantic colours | Develop token build (`design-system/tokens`) | `primitive/color/*`, `semantic/color/*` |
| Type scale (6 properties) | token build | primitive + semantic type tokens |
| Spacing / radius / elevation | token build | `semantic/spacing/*`, `semantic/radius/*` |
| Dark-mode strategy | token build | Light/Dark mode in the Semantic collection |
| Colour combinations | `design-accessibility` | every text colour audited for contrast |
| Density + key tokens | spec §Visual (per screen) | which tokens apply where |

## Output checklist

- [ ] `product-context/design/visual/brand-attributes.md` — personality spectrum, visual principles
- [ ] `product-context/design/visual/color-rationale.md` — palette + rationale, WCAG contrast noted, dark-mode strategy
- [ ] `product-context/design/visual/typography-rationale.md` — fonts, type scale (6 properties), hierarchy
- [ ] `product-context/design/visual/visual-language.md` — spacing, elevation, radius, iconography, grid

## Rules

- Every colour choice needs a rationale — "it looks good" is not sufficient. Tie it to a brand attribute, accessibility, or domain meaning.
- All text colours note their WCAG contrast against their intended background. Min 4.5:1 body, 3:1 large text / UI.
- The spacing scale must be mathematical (multiples of 4 or 8) — no arbitrary values.
- Typography selections consider screen rendering, licensing, and availability in the design tool.
- Dark mode is a defined strategy, not a colour invert.
- Visual decisions trace back to brand attributes — resolve any contradiction.
