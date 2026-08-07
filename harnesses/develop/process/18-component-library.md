# Component Library — the code-side mirror

> **Role: Develop** | Skill: `design-component-library` | Write-scope:
> `product-codebase/src/design-system/**`
>
> The code-side mirror of the Figma library. Tokens transform via Style Dictionary; components
> are built once per published Figma component; the bridge between Figma and code is
> `figma-mapping.json` always, plus Code Connect when the plan supports it.

This chapter is the deep method behind the `design-component-library` skill. The skill carries the
terse triggers and the create-paths; this chapter carries the reasoning, the architecture, and the
boundaries. Read it before a first bootstrap, or when a sync raises a judgement call the skill's
tables don't settle.

## Where this sits

The **Figma foundation library** — variables, styles, published components,
**and the Icons & Illustrations assets** — is built and owned by the **Design** harness, upstream of
you. It is the
visual and structural source of truth. You do not touch it; you read its published state and
**mirror it into code**. Everything flows one direction only:
**Figma is authoritative; code is generated.**

This code mirror has **three legs, one per Figma DLS file** (see the Design harness's file
architecture): **tokens** (← Foundation), **components** (← Components), and the **asset library** (←
Icons & Illustrations — see [Asset library](#asset-library-the-third-leg--illustrations--custom-graphics-exported-not-redrawn)).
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

## Mental model

Every published Figma component should have a code counterpart with matching variants, props, and
tokens. The code library re-implements the Figma surface — it does not invent a parallel one. Two
phases mirror the upstream library lifecycle:

- **Phase A (Bootstrap)** — once, after the Design harness publishes the Foundation file. Scaffold
  the code library, initialise Style Dictionary, build the first token output, scaffold the chosen
  framework's component skeletons.
- **Phase B (Continuous)** — whenever the Figma library publishes new components or revises tokens.
  Pull deltas, rebuild tokens, generate/update code components, refresh the bridge, bump the
  manifest. No fixed cadence — it is event-driven on upstream change.

**Technology is a project decision, not a process decision.** The method defines workflow, not
stack. React, Vue, Svelte, Web Components, vanilla TypeScript are all valid. Style Dictionary is
the canonical token transformer because it targets every framework; other tools may layer on top,
but every project gets Style Dictionary as the baseline. The framework choice is recorded in the
manifest at first invocation.

## Token SSOT: live Figma, never a hand-carried snapshot (the teeth)

The source of truth for a token value is the **live Figma variable**, read via the figma-console MCP
**at build time** — not any token JSON committed in the repo. A `tokens/source/` (or DTCG) file is a
**generated pull**, evidence of the last extraction; it is *never* a hand-authored source. The moment
a committed token file is edited by hand and treated as the source, it drifts from Figma silently —
which is exactly the Slice-0 failure: a hand-carried `tokens.dtcg.json` said
`font-family: JetBrains Mono / Caveat` while the live Figma variables had moved to
`TASA Explorer / DynaPuff`, and the app
shipped in the wrong typeface. The variable *names* had even diverged (`font-family/mono` in the file
vs `font-family/primary` in Figma) — proof the source was never re-pulled.

**Every token build re-pulls from live Figma and emits a parity report.** The report lists, per
variable, the live Figma value vs the built code value — **font families included** — and flags every
mismatch. It is **mandatory to produce** (recorded in the manifest's *Token build status* table and
surfaced in the PR). Its **verdict is advisory** — a human reads it and decides; there is no automated
build-fail — but drift must be **consciously resolved**: the resolution for any value mismatch is
always *rebuild from Figma* (Figma is authoritative), or, if Figma itself is wrong, flag it to the
Design harness. Advisory means *a human decides*, not *nobody looks* — the prior failure was the
latter, drift flagged and then ignored.

## Spec-driven discipline (the Develop boundary)

This mode *builds capability*, but the workspace is spec-driven and a fresh fork ships near-empty.
The build must be sanctioned before it runs:

- The design-system **stack and first-slice scope** are fixed by a spec — a canvas brief is
  spec-shaped and carries a `SPEC-<area>-<n>` ID. Read it from `product-context/specs/`
  (read-only) and ground the build in it. **If no spec exists, flag the gap and stop** — do not
  invent the stack to fill the hole.
- Branch per spec: `spec/SPEC-<area>-<n>`; reference the spec ID in commits.
- **If the spec is wrong or incomplete, switch to the Design harness and amend it** — a traceable
  change. Do not diverge silently in code; implementation that quietly contradicts the spec breaks
  the chain.
- A human gates the merge. The agent never self-merges to a protected branch.

The source toolchain's per-component stable IDs (`CMP-`) are kept as local bookkeeping in the
manifest, but top-level traceability rides the workspace chain
**research → requirement → spec → code**. Each code component traces to the spec it implements; a
decision about the library's shape
that needs a rationale is recorded as an `ADR-<n>` (in `product-context/decisions/`, by the role
that owns it — not here).

## Two spec-originated principles you consume (read, don't reinvent)

Greenfield today, but when Develop implements any spec that mutates server state, two cross-cutting
principles **already decided upstream** apply — read them from the spec, don't re-derive them:

- **Offline-write policy** — each mutating operation is classed in the spec as **unconditional**
  (server state can never newly refuse it → *queue* offline + optimistic UI) or **refusable** (a
  balance/token/availability flag can decline it → *block* offline, require connectivity). The
  classification lives in `[[product-context/specs/architecture/runtime.md]]` (the offline-write policy); honour it, don't
  reclassify in code.
- **RPC idempotency** — every side-effecting write must apply **exactly once** under retry or
  offline replay: prefer a **natural status-gate** where the state machine allows it, else a
  **client-supplied idempotency key**. Required *regardless* of block-vs-queue — an online
  timeout-retry can double-apply either way. Which operations need which guard is carried by the
  spec's exception register (`EXC-NN` rows); implement the mechanics it names, don't invent your own.

If the spec is silent on an operation's class or its idempotency guard, that is a spec gap —
**flag it and switch to Design to amend the spec**, per the asymmetry rule; don't decide it in code.

## Code Connect is optional; the JSON manifest is universal

Not every Figma plan includes Code Connect. The bridge is two layers:

1. **`figma-mapping.json` — always written.** The canonical, plan-agnostic map from Figma node ID
   to code component path. This is the universal bridge and is canonical when Code Connect is
   absent.
2. **`code-connect/*.figma.tsx` — enrichment, only when available.** Richer dev-mode integration,
   generated via the Figma Code Connect CLI when the plan supports it.

A consumer resolves the manifest first and treats Code Connect as enrichment. Never block a build
on Code Connect's availability.

## Asset library (the third leg) — illustrations & custom graphics, exported not redrawn

The Figma library's third file is **Icons & Illustrations**. Its
**illustrations and custom graphics** (a mascot, celebration art, decorative scenes, bespoke glyphs)
are *visual assets* — and
like tokens and components,
**the code must use the same asset Figma uses, not a hand-drawn approximation.** Redrawing an
illustration in code (inline SVG paths, CSS shapes) forks it from
Figma: the two diverge the moment either changes, and the running app stops matching the design. This
is the same failure class as the token drift — a parallel source of truth.

**The rule: export from Figma, maintain, reuse.**

- **Export** each illustration/custom-graphic node from Figma as **optimised SVG** (crisp at any size,
  themeable via `currentColor` where the design intends) into `assets/`. Use the figma-console export
  (`figma_take_screenshot` / `figma_capture_screenshot` with `format: SVG` on the node), or the
  official Figma MCP `download_assets` when wired.
- **Maintain** them as generated artefacts: each carries provenance (source Figma node + version),
  is listed in the bridge (`figma-mapping.json` `assets`), and is **re-exported on Figma change**
  (asset drift is a Phase-B trigger, same as token/component drift).
- **Reuse** them: components and screens import assets from this library; they never inline a one-off
  copy. One exported asset, many consumers — exactly as Figma reuses one published illustration.

**Icons vs illustrations.** Icons may legitimately come from the **project's icon strategy** — if the
project uses an icon library/font, icons resolve from there and need not be exported.
**Illustrations and custom graphics have no such library** — they are bespoke to this product, so
they **must** be
exported from Figma and maintained here. When in doubt (a custom-drawn "icon" that only exists in this
Figma file), treat it as a custom graphic: export it.

Create-path: `product-codebase/src/design-system/assets/` (e.g. `illustrations/`, and `icons/` only
if the project exports icons rather than using a library). Learn *what* is published from the Design
harness inventory (`[[product-context/design/foundation-library/inventory.md]]`), the same way
components are discovered.

## Phase A — Bootstrap

Runs once. Triggered after the Design harness publishes the Figma Foundation file, gated on a spec
that sanctions the stack and first slice.

### Inputs
- The published Figma Foundation file (variables, styles) and the seed components. Learn what is
  published from the Design harness's inventory —
  `[[product-context/design/foundation-library/inventory.md]]` (ClawVault wikilink; never a plain
  link).
- The driving `SPEC-<area>-<n>` — framework, platform targets, first-slice scope.

### Outputs (all under `product-codebase/src/design-system/`)
- `tokens/` — Style Dictionary `config.json`, `source/` (token JSON pulled from Figma), `build/`
  (generated CSS vars, JS const, platform-specific output)
- `components/` — code component skeletons in the chosen framework, styles bound to built tokens
- `assets/` — illustrations & custom graphics exported from Figma as optimised SVG (+ `icons/` only
  if the project exports icons rather than using a library)
- `figma-mapping.json` — seeded with the seed components **and assets** (always)
- `code-connect/` — `.figma.tsx` files (only if Code Connect available)
- `manifest.md` — tech stack, build/run commands, component mapping, token build status, driving
  spec
- `_upstream.md` — the consumed Figma library version

### Workflow
1. **Confirm the stack** — framework and platform targets come from the spec; record them in
   `manifest.md` (`tech_stack`). If unspecified, flag the gap and stop.
2. **Scaffold the library** — create the directory; copy `templates/library-code-manifest.md` →
   `manifest.md` and `templates/figma-mapping.json` → `figma-mapping.json`. Stamp provenance.
3. **Initialise Style Dictionary** — write `tokens/config.json` with the project's platform
   targets. Token source is the Figma variables, extracted via the figma-console MCP into
   `tokens/source/`.
4. **First token build** — run the Style Dictionary build into `tokens/build/`; verify the output
   values match the Figma variable values. Stamp the generated-file provenance header.
5. **Scaffold component skeletons** — per seed component, generate a code skeleton with matching
   variants/props, binding styles to the built token CSS vars (or framework equivalent). Mirror the
   Figma surface; add nothing the spec doesn't sanction.
6. **Export seed assets** — export each published illustration / custom graphic from the Figma Icons
   & Illustrations file as optimised SVG into `assets/` (figma-console SVG export). Stamp provenance;
   these are generated, never hand-drawn. Icons only if the project exports them (else they come from
   the icon library).
7. **Write `figma-mapping.json`** — map each seed Figma node ID to its code path (components
   **and assets**).
8. **Write Code Connect files** *(if available)* — generate `code-connect/<C>.figma.tsx` per
   component via the Code Connect CLI (official Figma MCP).
9. **Record upstream** — write `_upstream.md` with the consumed Figma library version.

After Phase A, the library is ready for consumers.

## Phase B — Continuous (Plan / Execute)

Runs on upstream change, with no fixed cadence. It mirrors the design-side drift pattern: a
read-only **Plan** that a human approves, then a scoped **Execute**. This split is the safety
mechanism — nothing mutates the codebase until the delta is reviewed.

### Triggers
- The Design harness publishes a new component.
- The Design harness revises a token value.
- The Design harness deprecates a component.
- A consumer reports drift between code tokens and Figma tokens.
- A manual code-side rebuild is requested.
- A coordinated library migration (Design migrates the Figma library first; this mode rebuilds
  against the migrated library second).

### Plan (read-only — no mutation)
1. **Diff Figma against code:**
   - **Tokens** — compare current Figma variable values against `tokens/build/` output; flag drift.
   - **Components** — compare published Figma components against the code component inventory; flag
     missing, deprecated, or revised.
   - **Mappings** — flag any Figma node ID with no `figma-mapping.json` entry, and any mapping entry
     whose Figma node no longer exists (orphan).
2. **Build a delta report** — tokens to rebuild, components to add/update/deprecate,
   **assets to re-export/add/deprecate**, mappings to add/refresh/remove.
3. **Get approval** — present the delta; a human approves before any mutation. For any token-value
   mismatch, the resolution is always "rebuild from Figma" — confirm Figma is authoritative.

### Execute (scoped to the approved delta)
1. **Rebuild tokens** — pull updated Figma variables into `tokens/source/`, run the Style Dictionary
   build into `tokens/build/`, re-stamp provenance.
2. **Update components** — new Figma component → generate a skeleton bound to tokens; revised →
   update variants/props to match Figma; deprecated → mark the code component deprecated,
   **do not delete** (retire-don't-delete keeps consumers building).
3. **Re-export assets** — illustration/custom-graphic changed in Figma → re-export the SVG into
   `assets/`, re-stamp provenance; new → export + map; deprecated → mark, don't delete. Never
   hand-patch an exported SVG — re-export from Figma.
4. **Refresh `figma-mapping.json`** — update node-ID↔path mappings (components + assets); remove
   orphans only once the delta flags them.
5. **Refresh Code Connect** *(if available)* — regenerate `.figma.tsx` for changed components.
6. **Bump the manifest** — append a version + change summary to `manifest.md`; update `_upstream.md`.

## Drift detection

The mode detects four kinds of drift between Figma and code:

| Drift type | Detection | Resolution |
|---|---|---|
| **Token value drift** | Build-time parity report: code build value ≠ live Figma variable value (**fonts/families included**) | Rebuild from Figma (Figma is authoritative); report is advisory but drift is consciously resolved, never ignored |
| **Component matrix drift** | Figma component variant set ≠ code component variant set | Update code variants to match Figma; never the reverse |
| **Asset drift** | Exported SVG ≠ current Figma illustration/graphic (or a mapped asset with no live node) | Re-export from Figma (never hand-patch the SVG); mark orphaned assets for removal |
| **Mapping drift** | Figma node ID exists with no mapping entry (or a mapping with no live node) | Update the mapping; flag orphaned mappings for removal |

**Manual edits to code tokens are reverted at the next Phase B build** — code tokens are generated,
not authored. If a token must change, change the Figma variable upstream, then rebuild here.

## Non-negotiables

- **Tokens are generated from live Figma, never authored in code.** The SSOT is the live Figma
  variable, re-pulled via figma-console **at build time** — not a committed token JSON. `tokens/source/`
  (or a DTCG file) is a generated pull, never a hand-authored source; hand edits to it or to
  `tokens/build/` are reverted at next build.
- **Every token build emits a parity report** (code value vs live Figma value, **fonts included**) —
  mandatory to produce, advisory verdict, drift consciously resolved (never flagged-then-ignored).
- **Style Dictionary is the canonical transformer.** Every project gets it as the baseline.
- **`figma-mapping.json` is the universal bridge and is always written — with real Figma node IDs.**
  A name-only mapping (no node id) is incomplete: it can't pin a component to a frame or support a
  parity check. Code Connect is optional enrichment, written only when the Figma plan supports it.
- **Code mirrors the Figma component surface.** Variants, props, and defaults come from Figma; code
  re-implements the same surface and adds no behaviour the spec doesn't sanction.
- **Illustrations & custom graphics are exported from Figma, never redrawn in code.** They are
  optimised SVG in `assets/`, mapped, provenance-stamped, re-exported on drift, and consumed as
  reusable assets. Icons may come from the project's icon library; bespoke graphics may not — they
  have no library but Figma. Inline-redrawing an illustration forks it from the design.
- **Framework choice is project-specific** and recorded in the manifest at first invocation.
- **Component lifecycle is owned upstream (Design harness).** This mode *reflects* state changes; it
  never initiates a deprecation or a new component in Figma.
- **Retire, don't delete.** A deprecated code component is marked, not removed, while consumers
  remain.
- **Generated artefacts carry provenance.** Token build files and `figma-mapping.json` declare that
  they are generated, what produced them, the spec, and the Figma version they trace to.
- **Write only under `product-codebase/src/design-system/`.** Needing to change a spec, a
  requirement, or the Figma library is a signal to switch roles — not to widen scope.

## Sync (workspace scripts only)

Use the workspace's own scripts:

```sh
scripts/sync-status         # provenance/version staleness sweep over the workspace
scripts/sync-traceability   # research → requirement → spec → code chain integrity
scripts/sync-retirement     # retire-don't-delete pointer integrity for deprecated components
# Style Dictionary build (project-defined; example):
cd product-codebase && npx style-dictionary build --config src/design-system/tokens/config.json
```

The code library's entries become part of the queryable corpus indexed by
`scripts/clawvault-index`, so `design-query` can answer "which code component implements
`[[CMP-001]]`" across the workspace.

## Figma MCP options

Phase B reads from Figma to detect drift. Two complementary servers, scoped per harness via this
harness's `.mcp.json` (credentials from environment variables, never literals):

- **figma-console MCP** — variable extraction during the token build (plugin-based, no rate limits).
- **Official Figma MCP** — Code Connect generation when available (REST-based, integrates with the
  Code Connect CLI).

This is the one mode that benefits from both servers being connected.

## Review checkpoints

| Where | What the human does |
|---|---|
| Phase A — stack | Confirm the framework/platform targets the spec fixes; recorded in `manifest.md` |
| Phase B — Plan | Approve the delta report before Execute |
| Drift resolution | Confirm Figma is authoritative for any token-value mismatch |
| Library migration | Coordinate timing with the Design harness's Figma library migration |
| Merge | Gate the PR that links the spec; the agent never self-merges |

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
