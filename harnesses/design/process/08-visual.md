# Visual Design

> **Design role** | Skill: [`design-visual`](../skills/design-visual/SKILL.md) | Write-scope: `product-context/design/foundation-library/FOUNDATION.md`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps every Design mode shares live in the role
brain, [`CLAUDE.md`](../CLAUDE.md), which every Design session loads.

## Why this matters

Visual design establishes **why** each visual choice was made: the Foundation style guidance that
gives the tokens their intent. A palette with a reason ("this blue conveys trust at AA contrast") is
a foundation; the hex behind it lives in Figma and code.

## The mental model

You are defining the product's visual personality. Every choice of colour, type, spacing and density
traces back to brand attributes and user needs. Ask: does it match the product's personality, serious
or playful, dense or spacious? Does it serve the primary persona's context? Does it meet the
accessibility floor?

## Why it is value-free

Visual truth has three homes. Figma holds the detailed UI, code holds the token values
(`product-codebase/src/design-system/`, built from Figma), and this mode holds the reasoning. A value
copied into the reasoning goes stale the first time a designer adjusts a variable, and then two
sources disagree with nothing to say which is right. Keeping the guidance value-free means it can
never contradict Figma.

`design/visual/` is retired as an output location; its four rationale files became the one
`FOUNDATION.md`.

## Why composition principles live here too

A first draft is only as specific as what guides it. Without stated rules for density, hierarchy,
action placement, navigation and the domain's own conventions, an agent drafting a screen falls back
on generic patterns. Writing those rules beside the brand attributes they follow from gives the
drafting step one place to read, and gives the designer one place to correct.

## Feeds into

- **Figma variables and Develop's token build**: the rationale gives them their intent
- **[Foundation library](17-foundation-library.md)**: `FOUNDATION.md` is its style-guidance input
- **[Accessibility](10-accessibility.md)**: colour rationale needs a contrast audit
- **[Canvas → Spec](13-canvas.md)**: density and token naming per screen (non-blocking; Figma is the visual truth)
