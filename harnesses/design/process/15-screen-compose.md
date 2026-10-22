# Screen Composition

> **Design role** | Skills: [`design-screen-compose`](../skills/design-screen-compose/SKILL.md) (the sprint) and [`figma-screen-compose`](../skills/figma-screen-compose/SKILL.md) (one screen, with page setup) | Write-scope: `product-context/design/figma/`

This chapter explains why screen composition works the way it does. The steps live in the two skills,
the layout and frame-naming rules in
[`figma-screen-compose/layout-model.md`](../skills/figma-screen-compose/layout-model.md), and the
steps every Design mode shares in the role brain, [`CLAUDE.md`](../CLAUDE.md).

## Why this matters

A first draft in Figma, built from the spec, gives the designer something to react to instead of a
blank canvas. It is only useful if it is specific to the product and built the way the design system
is built. A generic draft costs more time to correct than it saves, and a draft assembled from
detached copies or raw frames breaks the library the moment it is accepted.

## The mental model

Composition is **assembly, not fabrication**. The published library supplies the parts; the spec
supplies what the screen must do; the product's principles and the designer's own screens supply how
it is arranged. The composer places parts and records what it built. When a part is missing it says
so on the canvas and asks the library for it, rather than improvising one.

## Why principles come before the draft

The spec deliberately says nothing about layout, because Figma owns layout. So something else must
decide where the primary action sits, how dense a list is, and what a status looks like. Left alone,
an agent decides from generic patterns. The generation brief makes those decisions come from the
product: the declared composition principles in `FOUNDATION.md`, earned principles and patterns, and
two or three screens the designer has already built. Each layout decision in the plan cites one of
them, so the designer reviews reasons as well as pixels, and a missing principle is found before it is
guessed.

## Why two phases

Phase A plans without touching Figma; Phase B builds. The designer approves the plan before any shared
file changes, because correcting intent in a plan is cheap and correcting it in placed frames is not.
Phase B then builds a section at a time with a screenshot each, because a full-page screenshot hides
truncation and overlap, and stops after three rounds on a section rather than thrashing.

## Why the layout model

Every screen is a strict `parent → child → grandchild` auto-layout tree in which all spacing binds to
a token, including zero. The geometry then becomes a function of a few tokens: re-tune them and every
screen re-breathes at once, and no raw number hides anywhere in the frame tree. Two shapes are
routinely mistaken for containers and are not tiers: a frame with its own padding is a component, and a
single-child frame is a crop. In one product's frame audit they were about a third of all frames, and
most of the apparent drift: with no tier that fit, composers reached for a raw number instead of asking
whether the thing was a tier at all.

## Why the unit is the sprint

One working file per sprint, one page per screen, screens in walking-skeleton order: the sprint
manifest already selects and freezes what the sprint builds, so composition follows it rather than
inventing its own scope. Working files are disposable; the library is what lasts.

## Why intent and evidence stay apart

The spec is intent; the composition log is evidence of what was built. Changes flow from spec to Figma
freely when they are trivial, but nothing flows back into the spec without the designer, because
auto-merging Figma drift into the spec would make the contract follow the canvas instead of the other
way round. The log is also never a readiness source: a screen is ready when the readiness handshake
says so, whichever path built it.

## Why missing parts never block

A missing component becomes a labelled placeholder and an inventory request; a missing requirement
becomes a handoff to Definition with the interim choice the frame shows. Blocking would stall a whole
sprint on one gap, and silently improvising would hide it. A visible placeholder keeps both the gap
and the rest of the draft moving.

## Feeds into

- **`design-canvas`**: the readiness handshake marks a reviewed screen ready; proposals return to the spec
- **[Foundation library](17-foundation-library.md)**: component requests, template candidates
- **[Prototype](16-prototype.md)**: reads the composition log to understand why a layout is as it is
- **Develop's `implement-screen`**: builds the same frame in code, against the same layout model
