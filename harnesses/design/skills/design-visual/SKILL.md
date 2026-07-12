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

> **Quick reference**
> - **Purpose:** Establish visual language — the WHY behind token values, as value-free guidance.
> - **Inputs (read-only):** design brief / personas (`research/`), IA (`requirements/`) — soft deps.
> - **Output:** one value-free `product-context/design/foundation-library/FOUNDATION.md` (brand +
>   colour/type/spacing rationale). Figma holds the visuals; code holds the values.
> - **Hard rules:** every colour choice needs a rationale; colour rationale notes WCAG contrast intent;
>   **value-free** — state the token name/rule, never the hex/px.
> - **Common mistake:** transcribing values into this plane — a hex or px here means it belongs in
>   Figma / code instead.

> **Write-scope.** Writes the value-free `product-context/design/foundation-library/FOUNDATION.md`
> (`design/` is Design's scope). `research/` and `requirements/` are read-only. The rationale here gives
> the Figma variables + the Develop token build their intent — it does not set token values, and
> carries no hex/px (those live in Figma + code).

## The three planes

Visual truth lives in **Figma** (source of truth for detailed UI). Token **values** live in **code**
(`product-codebase/src/design-system/` — DTCG + Style-Dictionary, refreshed from Figma). This mode
writes **guidance** — the rationale and rules that give the tokens intent. Never a hex, never a px.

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

## Workflow — compose FOUNDATION.md, section by section

Each step writes a **section** of the one `foundation-library/FOUNDATION.md`; none writes values.

### Step 1 — brand attributes
Position the product on personality spectrums (playful↔serious, casual↔formal, simple↔complex,
bold↔restrained, warm↔cool), each with a rationale tied to domain and users. Derive 3–5 visual
principles. → the **Brand attributes** section.

### Step 2 — colour rationale
Every colour choice answers "why?". Name each semantic role (interactive, background, surface, text;
success/warning/error/info) and its rationale, **with WCAG contrast intent**, plus the **dark-mode
strategy** (not just "invert" — shifted backgrounds, adjusted contrast). Name the roles, not the hex —
the step scales + hex live in Figma / code. → the **Colour rationale** section.

### Step 3 — typography rationale
Choose fonts (headings, body, data) with rationale; describe the type scale's logic and hierarchy, and
each named style's role. The family/weight/size **values** bind in Figma; name the roles here, not the
px. → the **Typography** section.

### Step 4 — spacing, layout & iconography
Define the spacing philosophy (grid or hand-tuned — document the logic, don't force a grid the product
doesn't use), the parent/child layout model, elevation/radius intent, and iconography (style, stroke,
source). Name the scale roles; the px live in Figma / code. → the **Spacing & layout** + **Iconography**
sections.

## Create — path & provenance

Stamp a provenance header on first write; bump the delta on re-processing:

```
<!-- artifact: product-context/design/foundation-library/FOUNDATION.md | mode: design-visual | updated: <DATE> | evidence: design-brief.md@vN, personas/@vN, Figma OtAjkyYUwgP6vISUjTFFDg -->
```

Create parent dirs on first write. Never write outside `product-context/design/**`. **Value-free:** no
hex/px — cite the token name and its rule.

## Bridge to Figma, tokens & accessibility

| Guidance | Consumed by | How |
|---|---|---|
| Colour roles + rationale | Figma variables → Develop token build (`design-system/tokens`) | intent for `primitive/color/*`, `semantic/color/*` (values set in Figma) |
| Type roles + hierarchy | Figma variables → token build | intent for the type styles (values bind in Figma) |
| Spacing / radius / layout | Figma variables → token build | intent for `semantic/spacing/*` etc. (px in Figma/code) |
| Dark-mode strategy | Figma variables → token build | the Light/Dark intent for the Semantic collection |
| Colour combinations | `design-accessibility` | every text colour audited for contrast |
| Density + token naming | spec §Visual (per screen, **non-blocking**) | which tokens apply where |

## Output checklist

- [ ] `product-context/design/foundation-library/FOUNDATION.md` — one value-free style-guidance doc:
      **Brand attributes** · **Colour rationale** (WCAG intent) · **Typography** (roles + hierarchy) ·
      **Spacing & layout** (philosophy + parent/child model) · **Iconography**. No hex/px — values in Figma + code.

## Rules

- **Value-free** — state the rationale and the token *name/rule*, never the hex/px; values live in Figma (SoT) + code.
- Every colour choice needs a rationale — "it looks good" is not sufficient. Tie it to a brand attribute, accessibility, or domain meaning.
- All colour rationale notes WCAG contrast intent against its intended background. Min 4.5:1 body, 3:1 large text / UI.
- The spacing scale is deliberate (mathematical *or* hand-tuned) — document the logic; don't force a grid the product doesn't use.
- Typography selections consider screen rendering, licensing, and availability in the design tool.
- Dark mode is a defined strategy, not a colour invert.
- Visual decisions trace back to brand attributes — resolve any contradiction.
