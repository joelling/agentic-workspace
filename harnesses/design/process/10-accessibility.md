# Accessibility

> **Design role** | Skill: [`design-accessibility`](../skills/design-accessibility/SKILL.md) | Write-scope: `product-context/design/accessibility/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps every Design mode shares live in the role
brain, [`CLAUDE.md`](../CLAUDE.md), which every Design session loads.

## Why this matters

Accessibility is not a layer added at the end. It is a set of requirements that shape component
design, colour, keyboard behaviour and content structure from the start. Retrofitting it is expensive
and usually leaves a poorer experience for the people who rely on assistive technology. **WCAG AA is
a workspace non-negotiable**: every role honours it.

## The mental model

For every design decision, ask: can someone use this if they cannot see it, cannot hear it, cannot
use a mouse, or cannot process information quickly? Accessibility means the answer is yes, through
semantic structure, keyboard operation, screen-reader announcements and contrast.

## Why contrast failures go back to visual design

A failing combination is a colour decision, not an accessibility decision. Fixing it in the audit
would leave `FOUNDATION.md` and the Figma variables saying something else, so the failure returns to
`design-visual`, and the fix flows down from there.

## Feeds into

- **Develop's token build**: a contrast fix may change a colour value
- **Figma components**: ARIA roles, focus states and keyboard behaviour
- **[Canvas → Spec](13-canvas.md)**: tab order and landmarks per screen
