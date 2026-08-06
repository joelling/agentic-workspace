---
name: design-visual
description: >
  Establishes the visual language and brand expression — colour, typography, spacing rationale,
  iconography, visual hierarchy — the WHY behind every token value, as **value-free Foundation
  guidance**. The visual truth lives in Figma; the token values in code. Creates the single
  product-context/design/foundation-library/FOUNDATION.md. Triggers on: "visual design", "brand",
  "colour palette", "typography", "visual language", "moodboard", "look and feel", "aesthetic",
  "brand attributes", "colour rationale", "spacing philosophy", "density", "iconography". Reads
  requirements/research read-only; feeds the Foundation library, the Figma variables, and the spec's
  (non-blocking) visual section.
---

# Visual Design — brand & visual language (Foundation guidance)

## Quick reference

- Purpose. Establish the visual language, which is the reasoning behind every token value.
  The output is **Foundation guidance**. Foundation guidance is the rationale and the rules
  that give the tokens their intent, written without stating any values.
- Inputs, all read-only. The design brief and the personas under `research/`, and the
  information architecture under `requirements/`. Both are soft dependencies.
- Output. One file, `product-context/design/foundation-library/FOUNDATION.md`. It carries the
  brand attributes plus the colour, typography and spacing rationale. Figma holds the
  visuals, and code holds the values.
- Hard rules. Every colour choice needs a rationale. Every colour rationale notes its WCAG
  contrast intent. The document is **value-free**. Value-free means it states the token name
  or the rule, and never writes out a hex code or a pixel measurement.
- Common mistake. Transcribing values into this plane. A hex code or a pixel value written
  here means the fact belongs in Figma or in code instead.

## Write-scope

This mode writes one file: the value-free
`product-context/design/foundation-library/FOUNDATION.md`. That file sits under `design/`,
which is the Design role's scope. `research/` and `requirements/` are read-only here.

The rationale written here gives the Figma variables and the Develop token build their
intent. It does not set token values. It carries no hex codes and no pixel measurements,
because those live in Figma and in code.

## The three planes

Three separate places hold visual truth, and each holds a different kind of it.

Figma is the source of truth for detailed UI, so the visuals live there. Token values live in
code, under `product-codebase/src/design-system/`. That directory holds the DTCG source and
the Style-Dictionary build, refreshed from Figma.

This mode writes the third kind, which is guidance: the rationale and the rules that give the
tokens their intent. Never write a hex code here, and never write a pixel measurement.

## Dependency check

These four inputs are soft dependencies. Warn when one is missing, then carry on rather than
blocking. All four are read-only.

| Input | Why it matters |
|---|---|
| `research/design-brief.md` | its principles guide the visual direction |
| `research/user-models/personas/` | user context affects density and complexity |
| `research/user-models/behavioral-archetypes.md` | archetype patterns inform information density |
| `requirements/ia/` | content density affects spacing and hierarchy |

## Step 0 — ground the work and check staleness

1. Traceability check. Visual choices trace back to brand attributes, and behind those to a
   documented user need or principle. Where a choice cannot be connected to one, question
   whether it belongs.
2. Staleness sweep. Run `scripts/sync-status`. If anything upstream has changed, report the
   delta and classify it as additive, corrective or structural. Then ask whether to
   re-process or to proceed. Process the delta incrementally.

## Workflow — compose FOUNDATION.md, section by section

Each step below writes one section of the single `foundation-library/FOUNDATION.md`. None of
them writes values.

### Step 1 — brand attributes

Position the product on personality spectrums: playful↔serious, casual↔formal,
simple↔complex, bold↔restrained, warm↔cool. Give each position a rationale tied to the domain
and to the users. From those, derive three to five visual principles.

This becomes the Brand attributes section.

### Step 2 — colour rationale

Every colour choice answers the question "why?". Name each semantic role and give its
rationale. The roles are interactive, background, surface and text, plus success, warning,
error and info. Each rationale states its WCAG contrast intent.

State the dark-mode approach as well. A **dark-mode strategy** is a defined approach rather
than an inversion. It covers shifted backgrounds and adjusted contrast, so it is more than
just "invert".

Name the roles rather than the hex codes. The step scales and the hex values live in Figma
and in code.

This becomes the Colour rationale section.

### Step 3 — typography rationale

Choose the fonts for headings, body and data, each with a rationale. Describe the logic of
the type scale and its hierarchy, and describe the role of each named style.

The family, weight and size values bind in Figma. Name the roles here rather than the pixel
values.

This becomes the Typography section.

### Step 4 — spacing, layout and iconography

Define the spacing philosophy. It may be a grid or it may be hand-tuned. Document the logic
either way, and do not force a grid onto a product that does not use one.

Define the parent/child layout model, the intent behind elevation and radius, and the
iconography: its style, its stroke and its source.

Name the scale roles. The pixel values live in Figma and in code.

This becomes the Spacing & layout section and the Iconography section.

## Create — path and provenance

Stamp a provenance header on the first write, then bump the delta when re-processing:

```
<!-- artifact: product-context/design/foundation-library/FOUNDATION.md | mode: design-visual | updated: <DATE> | evidence: design-brief.md@vN, personas/@vN, Figma OtAjkyYUwgP6vISUjTFFDg -->
```

Create parent directories on the first write. Never write outside `product-context/design/**`.
Keep the file value-free: carry no hex codes and no pixel values, and cite the token name and
its rule instead.

## Bridge to Figma, tokens and accessibility

| Guidance | Consumed by | How |
|---|---|---|
| Colour roles + rationale | Figma variables → Develop token build (`design-system/tokens`) | intent for `primitive/color/*`, `semantic/color/*` (values set in Figma) |
| Type roles + hierarchy | Figma variables → token build | intent for the type styles (values bind in Figma) |
| Spacing / radius / layout | Figma variables → token build | intent for `semantic/spacing/*` etc. (px in Figma/code) |
| Dark-mode strategy | Figma variables → token build | the Light/Dark intent for the Semantic collection |
| Colour combinations | `design-accessibility` | every text colour audited for contrast |
| Density + token naming | spec §Visual (per screen, non-blocking) | which tokens apply where |

## Output checklist

- [ ] `product-context/design/foundation-library/FOUNDATION.md` exists as one value-free
      style-guidance document. It carries no hex codes and no pixel values, because those
      live in Figma and in code.

It has five sections:

| Section | Also carries |
|---|---|
| Brand attributes | |
| Colour rationale | the WCAG contrast intent |
| Typography | the roles and the hierarchy |
| Spacing & layout | the philosophy and the parent/child model |
| Iconography | |

## Rules

- The document is value-free. State the rationale and the token name or rule, and never the
  hex or the pixel value. Values live in Figma, which is the source of truth, and in code.
- Every colour choice needs a rationale. "it looks good" is not sufficient. Tie the choice to
  a brand attribute, to accessibility, or to domain meaning.
- All colour rationale notes WCAG contrast intent against its intended background. The
  minimum is 4.5:1 for body text, and 3:1 for large text and UI.
- The spacing scale is deliberate, whether mathematical or hand-tuned. Document the logic,
  and do not force a grid onto a product that does not use one.
- Typography selections consider screen rendering, licensing, and availability in the design
  tool.
- Dark mode is a defined strategy, not a colour invert.
- Visual decisions trace back to brand attributes. Resolve any contradiction.
