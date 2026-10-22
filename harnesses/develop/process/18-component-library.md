# Component Library — the code-side mirror

> **Role: Develop** | Skill: [`design-component-library`](../skills/design-component-library/SKILL.md)
> | Write-scope: `product-codebase/src/design-system/**`
>
> The code-side mirror of the Figma library. Tokens transform via Style Dictionary; components
> are built once per published Figma component; the bridge between Figma and code is
> `figma-mapping.json` always, plus Code Connect when the plan supports it.

This chapter explains why the library is built this way and where it sits. The steps and rules the
agent follows live in the skill and its two branch files, `phase-a-bootstrap.md` and
`phase-b-sync.md`.

## Where this sits

The **Figma foundation library** — variables, styles, published components,
**and the Icons & Illustrations assets** — is built and owned by the **Design** harness, upstream of
you. It is the
visual and structural source of truth. You do not touch it; you read its published state and
**mirror it into code**. Everything flows one direction only:
**Figma is authoritative; code is generated.**

This code mirror has **three legs, one per Figma DLS file** (see the Design harness's file
architecture): **tokens** (← Foundation), **components** (← Components), and the **asset library** (←
Icons & Illustrations; see [why illustrations are exported](#why-illustrations-are-exported-not-redrawn)).
All three are generated/exported from Figma, never hand-authored in code.

```
Design harness — Figma foundation library (3 DLS files: Foundation · Components · Icons & Illustrations)
        │ publishes tokens, components, illustration/graphic assets
        ▼
┌─────────────────────────────────────────────┐
│ Develop harness — design-component-library    │
│   Phase A (bootstrap)  /  Phase B (continuous) │
└────────┬──────────────────────────────────────┘
         │  writes only product-codebase/src/design-system/
         ├─► Style Dictionary token build  (tokens/build/)
         ├─► Code components               (components/, chosen framework)
         ├─► Asset library                 (assets/ — illustrations & custom graphics, exported SVG)
         ├─► figma-mapping.json            (universal bridge — components + assets, always)
         ├─► Code Connect .figma.tsx       (enrichment — if available)
         └─► manifest.md / _upstream.md    (what's mirrored, at which Figma version, under which spec)
                    │
                    ▼
         consumers (prototype, app code) resolve components/tokens/assets from this library
```

## Why tokens are re-pulled from live Figma on every build

A committed token file looks like a source, so people edit it, and from then on it drifts from
Figma without anyone noticing. That is the Slice-0 failure: a hand-carried `tokens.dtcg.json` said
`font-family: JetBrains Mono / Caveat` while the live Figma variables had moved to
`TASA Explorer / DynaPuff`, and the app shipped in the wrong typeface. Even the variable names had
diverged (`font-family/mono` in the file, `font-family/primary` in Figma), proof that the source had
never been re-pulled.

So the source of truth is the live variable, read at build time, and `tokens/source/` is only
evidence of the last pull. The parity report exists because the earlier failure was not a weak gate
but drift that was flagged and then ignored. Its verdict stays with a human, since a number cannot
tell an intended change from drift, but producing it is mandatory.

## Why illustrations are exported, not redrawn

Redrawing a graphic in code, as inline SVG paths or CSS shapes, forks it from Figma: the two diverge
the moment either changes, and the running app stops matching the design. It is the same failure
class as token drift, a parallel source of truth. Exporting the SVG keeps one asset with many
consumers, as Figma does. Icons are the exception, because a project may legitimately take them from
an icon library; bespoke graphics have no such library.

## Why the JSON mapping is universal and Code Connect optional

Not every Figma plan includes Code Connect. `figma-mapping.json` is plan-agnostic, so it is always
written and is sufficient on its own. Code Connect adds richer dev-mode integration where it exists,
and a build never waits on it.

## Relationship to neighbouring work

| Neighbour | Relationship |
|---|---|
| Design harness — Figma foundation library | Hard upstream — every publication and token revision triggers a Phase B here. Read-only from here. |
| Consumers (prototype, app code) | Hard downstream — they resolve components/tokens from this library; when it is not yet bootstrapped, they fall back and flag the gap. |
| `design-lint` (base) | Cross-cutting — checks parity between the Figma library and this code library; flags drift advisory-only. |
| `design-query` (base) | Cross-cutting — this library's entries join the queryable ClawVault corpus. |
| The driving `SPEC-<area>-<n>` | The contract this code implements; traceability anchor. |

## Watch list (skill-architecture)

The skill starts as one umbrella. Watch for a split into sub-skills if its `SKILL.md` grows past
~400 lines or if these forces appear:
- token rebuild run independently of component rebuild (different cadences),
- Code Connect using a different toolchain than Style Dictionary,
- context budget pressure.

Candidate split: `…-tokens` (Style Dictionary only) · `…-components` (generation) · `…-connect`
(Code Connect, when available) · `…-storybook` (optional docs).
