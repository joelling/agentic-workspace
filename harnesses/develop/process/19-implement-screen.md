# Implement Screen — build the UI 1:1 from the Figma frame

> **Role: Develop** | Skill: [`implement-screen`](../skills/implement-screen/SKILL.md) |
> Write-scope: `product-codebase/` (screens under `src/screens/**`; the parity ledger under
> `src/screens/`)
>
> The code-side mirror of the Design harness's `design-screen-compose` (chapter
> [`design/process/15-screen-compose.md`](../../design/process/15-screen-compose.md)). Where that
> mode **assembles a Figma frame** from published components, this mode **assembles a running screen
> in code** from the code library, to match that same frame.

This chapter explains why the mode is shaped the way it is and how it connects to its neighbours.
The steps, gates and rules the agent follows live in the skill, and the code translation of the
layout model in its [`layout-model.md`](../skills/implement-screen/layout-model.md).

## Why this mode exists (the mistake it prevents)

The spec is **thin by design on visuals** — the Design harness rule is *"the spec references Figma
for visual truth … it does not transcribe layout/visual."* So a screen built from the spec markdown
**alone** has no visual truth to build against: it reconstructs layout, spacing, and typography from
behavioural acceptance criteria, which cannot reproduce a frame. That produces UI that passes its
tests and still looks nothing like the approved design (the Slice-0 lesson: an entire app rendered in
the wrong typeface because the frame was never opened and the tokens were never re-checked against
live Figma). **This mode closes the half of the contract `/implement-spec` used to skip: open the
frame, build to it, and prove the match.**

## Why the parity verdict is advisory but the diff is mandatory

The prior failure was not a weak gate; it was no comparison at all. So producing the diff is a hard
requirement, and the verdict on how close the match is stays with a human. A pixel number cannot
tell an intended content change from drift, so it never fails a build on its own. What the mode
does not allow is the Slice-0 failure: drift shipped without anyone looking.

## Why device chrome is never built

Figma frames draw the screen inside a device, with the iOS status bar and home indicator around the
content. A gated "dev-only" status bar once shipped to production as a clock stuck at "9:41". The OS
draws the real chrome, so the app shell reserves its space and the parity diff carves the same bands
out of the comparison, visibly.

## Relationship to neighbouring modes

| Neighbour | Relationship |
|---|---|
| `design-component-library` (Develop) | **Hard upstream.** It supplies the code atoms and molecules, the token build and the exported assets this mode composes from; a missing or incorrect part routes there first. |
| `design-screen-compose` (Design harness) | **The Figma-side twin.** It assembles the frame; this mode assembles the running screen to match it. Same discipline, opposite plane. |
| `/implement-spec` (command) | **The orchestrator.** For a UI spec it runs this mode per screen, after the library check. |
| The driving `SPEC-<area>-<n>` | Behaviour source of truth and carrier of the Figma frame pointer. A spec with no frame pointer is a gap to flag. |
| `design-lint` (base) | Flags screens with a stale or absent parity-ledger entry, advisory only. |
