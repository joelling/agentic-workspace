# Content Strategy

> **Design role** | Skill: [`design-content`](../skills/design-content/SKILL.md) | Write-scope: `product-context/design/content/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps every Design mode shares live in the role
brain, [`CLAUDE.md`](../CLAUDE.md), which every Design session loads.

## Why this matters

Every interface element carries text: labels, messages, errors, empty states, help. Without a
content strategy, screens use different words for one concept, error messages vary, and buttons say
"OK" where they should say what they do. Content strategy makes the product speak with one voice and
one vocabulary.

## The mental model

Two dimensions and one source of truth. **Voice** is the product's personality and never changes;
**tone** is how that voice shifts with context. The **terminology guide** gives every concept one
canonical label, documented once and used everywhere.

## Why specs cite the guide

There is no generated requirements spreadsheet in this workspace. Specs cite `terminology.md` and
align their acceptance-criteria wording to its terms, so one change to a term reaches every spec
that uses it.

## Feeds into

- **Figma components**: text properties use these patterns
- **[Canvas → Spec](13-canvas.md)**: the exact labels and messages per screen
- **[Accessibility](10-accessibility.md)**: content shapes what screen readers announce
