# Wireframes

> **Design role** | Skill: [`design-wireframe`](../skills/design-wireframe/SKILL.md) | Write-scope: `product-context/design/wireframes/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps every Design mode shares live in the role
brain, [`CLAUDE.md`](../CLAUDE.md), which every Design session loads.

## Why this matters

When stakeholders review polished screens, they comment on polish: colours, fonts, spacing. High
fidelity signals "this is finished, critique the surface" rather than "this is a draft, challenge
the structure." By the time someone says "this whole screen shouldn't exist", hours are already sunk
into Figma and code.

Clickable ASCII wireframes avoid that trap. Their roughness gives reviewers permission to question
the fundamentals, and they test flow, layout and content hierarchy at almost no cost, before any
Figma work.

## The mental model

You are sketching on a whiteboard that happens to be clickable. Stakeholders walk the flow and tap
between screens without anything visual to distract them. The wireframe answers: are the right
screens here, does the flow make sense, is the content grouped correctly, is anything missing? It
does not answer "does it look good?"

## Why the fidelity rules are non-negotiable

Each rule protects the kind of feedback the wireframe exists to collect. Monospace and box-drawing
keep it visibly unfinished; the review header resets every reviewer's expectations; feedback lands in
the spec, so structural decisions reach the contract rather than a throwaway file; archiving it when
Figma starts stops two versions of the layout drifting apart. Even the name matters: calling it a
"lo-fi prototype" invites prototype feedback.

## Position in the Develop loop

```
Spec ──► ASCII wireframe ──► Figma screens ──► Prototype
(intent)  (flow + layout)     (visual execution) (interaction)
```

Wireframes are a **validation gate**, not a sync node. They do not join the Spec ↔ Figma ↔ Prototype
loop and get no drift detection. The wireframe manifest records each screen's review state, and the
Figma composition skills read it as a soft gate: they warn when a screen's structure was never
reviewed, and the designer decides whether to go ahead.

## Feeds into

- **[Canvas → Spec](13-canvas.md)**: stakeholder feedback becomes spec changes
- **Figma page setup and composition**: the reviewed layout is the spatial reference and build order
