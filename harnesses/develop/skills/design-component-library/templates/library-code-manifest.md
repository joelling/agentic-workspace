<!-- artifact: product-codebase/src/design-system/manifest.md | mode: design-component-library | spec: SPEC-<area>-<n> | updated: [DATE] | evidence: <figma-lib>@v[N] -->

# Code Design-System Manifest

The code-side mirror of the Figma foundation library. Tokens here are **generated** from Figma
variables via Style Dictionary; components re-implement the published Figma component surface.
This manifest is the source of truth for *what is mirrored, at which Figma version, under which
spec*.

## Tech stack

- Framework: [React / Vue / Svelte / vanilla TypeScript / Web Components]
- Token build: Style Dictionary [version]
- Code Connect: [available / unavailable]
- Storybook: [scaffolded / not used]
- Build: `[build command]`
- Run: `[run command]`
- Driving spec: [SPEC-<area>-<n>]

## Component mapping

Each row maps a published Figma component to its code counterpart. `CMP-` is local bookkeeping;
the `Spec` column carries the workspace traceability (code → spec). `Sync hash` records the Figma
version the code was last reconciled against.

| Component (CMP-) | Figma node ID | Code path | Code Connect file | Spec | Sync hash |
|---|---|---|---|---|---|
| [CMP-001 Button/Primary] | [12345:678] | [components/Button.tsx] | [code-connect/Button.figma.tsx] | [SPEC-<area>-<n>] | [abc123] |

## Token build status

| Collection | Last built (Figma version) | Status |
|---|---|---|
| [Semantic · Colour] | [v15] | [up-to-date / drift detected] |
| [Semantic · Size] | [v8] | [up-to-date / drift detected] |

## Upstream

Consumed Figma library versions are recorded in `_upstream.md` alongside this manifest. The Figma
foundation library is owned by the **Design** harness and is read-only from here — link it by
ClawVault wikilink, e.g. `[[product-context/design/foundation-library/inventory.md]]`.

<!-- PROJECT-SPECIFIC: fill the bracketed values at first bootstrap; append a row per component as the library grows. -->
