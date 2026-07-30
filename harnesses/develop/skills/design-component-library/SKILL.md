---
name: design-component-library
description: >
  The code-side mirror of the Figma design system. Builds code tokens via Style Dictionary
  (generated from Figma variables, never authored), generates framework components that
  re-implement published Figma components, and bridges Figma↔code via figma-mapping.json
  (universal, always written) plus optional Code Connect .figma.tsx (enrichment when the plan
  supports it). Phase A bootstraps the library once; Phase B continuously syncs deltas with
  drift detection. Implements only what a spec sanctions; writes only under
  product-codebase/src/design-system/. Triggers on: "design-component-library", "build the code
  tokens", "sync the design system to code", "Style Dictionary build", "generate component code",
  "Code Connect", "figma-mapping", "code tokens drifted", "mirror the Figma library in code",
  "rebuild tokens from Figma", "export illustrations from figma", "asset library", "custom graphics",
  "export the mascot/graphics", "SVG assets", or when the Design harness publishes/revises the Figma
  library (tokens, components, or illustration/graphic assets).
---

# Design Component Library — the code-side mirror of the Figma library

> **Develop role, write-scope `product-codebase/src/design-system/**` only.** The Figma
> foundation library (variables, styles, published components) is the **Design** harness's job,
> upstream of you and read-only here. You mirror it into code. Tokens flow one direction only:
> **Figma is authoritative; code is generated.** Code components re-implement the same surface
> the Figma components expose — they never define new behaviour the spec doesn't sanction.

## Mental model

The Figma library defines visual and structural truth. The code library mirrors it across **three
legs, one per Figma DLS file**: **tokens** (← Foundation), **components** (← Components), and the
**asset library** — illustrations & custom graphics (← Icons & Illustrations). Every published Figma
component has a code counterpart with matching variants/props/tokens; every published illustration is
**exported from Figma as SVG and reused**, never redrawn in code. Two phases mirror the upstream
Design-side library lifecycle:

- **Phase A (Bootstrap)** — runs once, after the Design harness publishes the Figma Foundation
  file. Scaffolds the code library, initialises Style Dictionary, builds the first token output,
  and scaffolds the chosen framework's component skeletons.
- **Phase B (Continuous)** — runs whenever the Figma library publishes new components or revises
  tokens. Pulls deltas, rebuilds tokens, generates/updates code components, refreshes the bridge,
  and bumps the manifest. No fixed cadence.

**Technology is a project decision, not a process decision.** This skill defines workflow, not
stack. React, Vue, Svelte, Web Components, vanilla TypeScript — all valid; record the choice in
the manifest at first invocation. **Style Dictionary is the canonical token transformer** because
it targets every framework; other tools may layer on top, but every project gets Style Dictionary
as the baseline.

## Token SSOT: live Figma, never a hand-carried snapshot

The source of truth for a token value is the **live Figma variable**, re-pulled via figma-console
**at build time** — not a committed token JSON. `tokens/source/` (or a DTCG file) is a *generated
pull*, never a hand-authored source. When a committed token file is hand-edited and treated as the
source, it drifts silently (the Slice-0 failure: a hand-carried `tokens.dtcg.json` froze `JetBrains
Mono / Caveat` while live Figma had moved to `TASA Explorer / DynaPuff` — the app shipped in the
wrong typeface). **Every build re-pulls from Figma and emits a parity report** (code value vs live
Figma value, fonts included): mandatory to produce, advisory verdict, drift consciously resolved
(rebuild from Figma) — never flagged-then-ignored.

## Spec gate (Develop discipline — read before any write)

This skill **builds capability**, but a fresh fork ships near-empty and the workspace is
spec-driven. Before scaffolding or generating, confirm the work is sanctioned:

- The design-system **stack and scope** (framework, platform targets, which components are in
  the first slice) should be fixed by a spec — a canvas brief is spec-shaped and carries a
  `SPEC-<area>-<n>` ID. Read it from `product-context/specs/` (read-only) and ground the build in
  it. If no spec exists yet, **flag the gap** and stop — do not invent the stack.
- Branch per spec: `spec/SPEC-<area>-<n>`; reference the spec ID in commits.
- If implementation reveals the spec is wrong or incomplete, **switch to the Design harness and
  amend the spec** (a traceable change) — do not diverge silently in code.
- A human gates the merge; never self-merge to a protected branch.

Component-method scaffolding keeps the source toolchain's stable IDs (`CMP-` per component) as a
local bookkeeping device in the manifest, but top-level traceability rides the workspace chain:
**research → requirement → spec → code**. Each code component traces to the spec it implements.

## Spec-originated principles you consume (read, don't reinvent)

When you implement any spec that mutates server state, two cross-cutting principles are **already
decided upstream** — read them from the spec, don't re-derive:

- **Offline-write policy** — the spec classes each mutating op as **unconditional** (never newly
  refusable → *queue* offline + optimistic UI) or **refusable** (a balance/token/availability flag
  can decline it → *block* offline). Read the class from `[[product-context/specs/architecture/runtime.md]]`
  (offline §); honour it, don't reclassify in code.
- **RPC idempotency** — every side-effecting write must apply **exactly once** under retry/offline
  replay: a **natural status-gate** where the state machine allows, else a **client-supplied
  idempotency key**. Required *regardless* of block-vs-queue (an online timeout-retry double-applies
  too). Which op needs which guard is carried by the spec's exception register (`EXC-NN` rows) —
  implement the mechanics it names.

If the spec is silent on an op's class or guard, that is a spec gap → **flag it and switch to Design
to amend the spec** (asymmetry rule); don't decide it in code.

## Dependency check

- **Upstream (read-only):** the Figma foundation library, owned by the **Design** harness. Its
  composition/inventory lives in `product-context/design/foundation-library/` — read it to learn
  what is published in Figma. Reference it by ClawVault wikilink (e.g.
  `[[product-context/design/foundation-library/inventory.md]]`); never plain markdown links.
- **Driving spec (read-only):** `product-context/specs/SPEC-<area>-<n>` — what the code library
  is sanctioned to implement.
- **Soft input:** existing `product-codebase/src/design-system/` (manifest, prior token build,
  component inventory) on a Phase B run.

## Create-targets (your write-scope, all under `product-codebase/src/design-system/`)

| Path | What it holds | Authored or generated |
|---|---|---|
| `tokens/source/` | Token JSON pulled from Figma variables (Style Dictionary source) | generated (pulled) |
| `tokens/config.json` | Style Dictionary config — sources, platform targets, transforms | authored once |
| `tokens/build/` | Platform token output (CSS vars, JS const, iOS/Android, etc.) | **generated — never edit by hand** |
| `components/` | Framework component implementations (project's chosen stack) | authored (mirrors Figma) |
| `assets/` | Illustrations & custom graphics exported from Figma as optimised SVG (`illustrations/`, and `icons/` only if the project exports icons) | **generated — exported from Figma, never redrawn** |
| `code-connect/*.figma.tsx` | Code Connect mappings | generated — **only when Code Connect available** |
| `figma-mapping.json` | Figma node ID ↔ code path (universal bridge — **components + assets**) | generated — **always written** |
| `manifest.md` | Tech stack, build/run commands, component mapping, token build status, sync state | maintained |
| `_upstream.md` | Consumed Figma library versions (the read-only upstream it mirrors) | maintained |

Create parent dirs on first write. Storybook (`storybook/`) is optional and project-specific —
scaffold it only if the project uses it; it is not a non-negotiable.

## Provenance header (stamp on every generated artefact)

Generated token files and `figma-mapping.json` MUST carry a header recording that they are
generated, what produced them, and the upstream Figma version they trace to — so a reader never
mistakes a build output for a hand-authored source, and a reviewer can see the source of truth:

```
/* GENERATED — do not edit by hand. Regenerated on the next Style Dictionary build.
   artifact: product-codebase/src/design-system/tokens/build/<file>
   mode: design-component-library | spec: SPEC-<area>-<n>
   source: Figma foundation library @ <figma-version> | built: <DATE> */
```

JSON cannot carry comments cleanly, so `figma-mapping.json` records the same provenance in a
top-level `"_provenance"` object (`generatedBy`, `spec`, `figmaVersion`, `built`). Markdown
artefacts (`manifest.md`, `_upstream.md`) use the workspace HTML-comment form
(`<!-- artifact: … | mode: design-component-library | spec: SPEC-<area>-<n> | updated: … | evidence: <figma-lib>@vN -->`).

## Code Connect is optional; the JSON manifest is universal

Not every Figma plan includes Code Connect. The bridge is therefore **two layers**:

1. **`figma-mapping.json` — always written.** The canonical, plan-agnostic map from Figma node
   ID to code component path. This is the universal bridge.
2. **`code-connect/*.figma.tsx` — enrichment, only when available.** Richer dev-mode integration,
   generated via the Figma Code Connect CLI when the plan supports it.

A consumer resolves the manifest first and treats Code Connect as enrichment. When Code Connect
is absent, `figma-mapping.json` is fully sufficient — never block the build on it.

## Phase A — Bootstrap (runs once)

Triggered after the Design harness publishes the Figma Foundation file, and only once a spec
sanctions the stack and first slice.

### Inputs
- The Figma Foundation file (variables, styles) and the seed components — read via the Design
  harness's published library; learn what exists from
  `[[product-context/design/foundation-library/inventory.md]]`.
- The driving `SPEC-<area>-<n>` (framework, platform targets, first-slice scope).

### Workflow
1. **Confirm the stack** — framework and platform targets come from the spec; record them in
   `product-codebase/src/design-system/manifest.md` (`tech_stack` block). If unspecified, flag
   the gap and stop.
2. **Scaffold the library** — create `product-codebase/src/design-system/` with `tokens/`,
   `components/`, and the manifest from `templates/library-code-manifest.md`; seed
   `figma-mapping.json` from `templates/figma-mapping.json`. Stamp provenance.
3. **Initialise Style Dictionary** — write `tokens/config.json` with the project's platform
   targets. Token **source** is the **live** Figma variables, pulled via the figma-console MCP
   (variable extraction, plugin-based, no rate limits) into `tokens/source/` **at build time**.
   `tokens/source/` is a generated pull, never a hand-authored source — see [Token SSOT](#token-ssot-live-figma-never-a-hand-carried-snapshot).
4. **First token build** — run the Style Dictionary build into `tokens/build/`, then **emit a parity
   report**: code build value vs live Figma value, per variable, **fonts/families included**. Flag
   every mismatch in the manifest's *Token build status* table + the PR. Advisory verdict, but drift
   is consciously resolved (rebuild from Figma). Stamp the generated-file provenance header.
5. **Scaffold component skeletons** — for each seed component in the published Figma library,
   generate a code skeleton in `components/` with matching variants/props, binding styles to the
   built token CSS vars (or framework equivalent). Mirror the Figma surface; add nothing the spec
   doesn't sanction.
6. **Export seed assets** — export each published illustration / custom graphic from the Figma Icons
   & Illustrations file as optimised SVG into `assets/` (figma-console SVG export). Generated, never
   hand-drawn; stamp provenance. Icons only if the project exports them (else from the icon library).
7. **Write `figma-mapping.json`** — map each seed Figma node ID to its code path (components **and
   assets**).
8. **Write Code Connect files** *(only if available)* — generate `code-connect/<C>.figma.tsx` per
   component via the Code Connect CLI (official Figma MCP, REST-based).
9. **Record upstream** — write `_upstream.md` with the consumed Figma library version.

After Phase A, the code library is ready to consume.

## Phase B — Continuous (Plan / Execute)

Runs whenever the Figma library changes. Mirrors the design-side Plan/Execute drift pattern: a
read-only Plan that a human approves, then a scoped Execute.

### Triggers
- The Design harness publishes a new component, revises a token value, or deprecates a component.
- A consumer reports drift between code tokens and Figma tokens.
- A manual code-side rebuild is requested.
- A coordinated library migration (the Design harness migrates the Figma library first; this
  skill rebuilds against the migrated library second).

### Plan (read-only — no mutation)
1. **Diff Figma against code:**
   - **Tokens** — compare current Figma variable values against `tokens/build/` output; flag drift.
   - **Components** — compare published Figma components against the code component inventory; flag
     missing, deprecated, or revised.
   - **Mappings** — flag any Figma node ID with no `figma-mapping.json` entry, and any mapping
     entry whose Figma node no longer exists (orphan).
2. **Build a delta report** — tokens to rebuild, components to add/update/deprecate, **assets to
   re-export/add/deprecate**, mappings to add/refresh/remove.
3. **Get approval** — present the delta; a human approves before any mutation. For any token-value
   mismatch, the resolution is always "rebuild from Figma" — confirm Figma is authoritative.

### Execute (scoped to the approved delta)
1. **Rebuild tokens** — pull updated Figma variables into `tokens/source/`, run the Style
   Dictionary build into `tokens/build/`, re-stamp provenance.
2. **Update components:** new Figma component → generate a skeleton bound to tokens; revised → update
   variants/props to match Figma; deprecated → mark the code component deprecated, **do not delete**
   (retire-don't-delete keeps consumers building).
3. **Re-export assets** — changed illustration/graphic → re-export the SVG into `assets/`, re-stamp
   provenance; new → export + map; deprecated → mark, don't delete. Never hand-patch an exported SVG.
4. **Refresh `figma-mapping.json`** — update node-ID↔path mappings (components + assets); remove
   orphans only after the delta flags them.
5. **Refresh Code Connect** *(if available)* — regenerate `.figma.tsx` for changed components.
6. **Bump the manifest** — append a version + change summary to `manifest.md`; update `_upstream.md`.

## Drift detection

| Drift type | Detection | Resolution |
|---|---|---|
| **Token value drift** | Build-time parity report: code value ≠ live Figma value (**fonts/families included**) | Rebuild from Figma — Figma authoritative; report advisory, drift consciously resolved (never ignored) |
| **Component matrix drift** | Figma component variant set ≠ code component variant set | Update code variants to match Figma; never the reverse |
| **Asset drift** | Exported SVG ≠ current Figma illustration/graphic (or a mapped asset with no live node) | Re-export from Figma (never hand-patch the SVG); mark orphans for removal |
| **Mapping drift** | Figma node ID with no mapping entry, or a mapping with no live node | Add the mapping; flag orphaned mappings for removal |

**Manual edits to code tokens are reverted at the next Phase B build** — code tokens are
generated, not authored. If a token must change, change the Figma variable (in the Design
harness), then rebuild here.

## Non-negotiables

- **Tokens are generated from live Figma, never authored in code.** The SSOT is the live Figma
  variable, re-pulled at build time; `tokens/source/` is a generated pull, not a source. Hand edits
  to it or `tokens/build/` are reverted at next build.
- **Every token build emits a parity report** (code vs live Figma value, **fonts included**) —
  mandatory to produce, advisory verdict, drift consciously resolved (never flagged-then-ignored).
- **Style Dictionary is the canonical transformer.** Every project gets it as the baseline.
- **`figma-mapping.json` is the universal bridge and is always written — with real Figma node IDs**
  (a name-only mapping can't pin a component to a frame or support a parity check). Code Connect is
  optional enrichment, written only when the Figma plan supports it.
- **Code mirrors the Figma component surface.** Variants, props, and defaults come from Figma; code
  re-implements the same surface and **adds no behaviour the spec doesn't sanction**.
- **Illustrations & custom graphics are exported from Figma, never redrawn.** Optimised SVG in
  `assets/`, mapped, provenance-stamped, re-exported on drift, consumed as reusable assets. Icons may
  come from the project's icon library; bespoke graphics may not — inline-redrawing forks them from the design.
- **Framework choice is project-specific** and recorded in the manifest at first invocation.
- **Component lifecycle is owned upstream (Design harness).** This skill *reflects* state changes;
  it never initiates a deprecation or a new component in Figma.
- **Retire, don't delete.** A deprecated code component is marked, not removed, while it still has
  consumers.
- **Write only under `product-codebase/src/design-system/`.** If you need to change a spec, a
  requirement, or the Figma library, that is a signal to switch roles — not to widen scope.

## Sync (workspace scripts only)

Use the workspace's own scripts. After a build, keep the chain walkable:

```sh
scripts/sync-status         # provenance/version staleness sweep
scripts/sync-traceability   # research → requirement → spec → code chain integrity
scripts/sync-retirement     # retire-don't-delete pointer integrity (deprecated components)
# Style Dictionary build (project-defined; example):
cd product-codebase && npx style-dictionary build --config src/design-system/tokens/config.json
```

The code library's entries become part of the queryable corpus picked up by `scripts/clawvault-index`.

## Manifest format (`manifest.md`)

```markdown
<!-- artifact: product-codebase/src/design-system/manifest.md | mode: design-component-library | spec: SPEC-<area>-<n> | updated: <DATE> | evidence: <figma-lib>@vN -->

# Code Design-System Manifest

## Tech stack
- Framework: [React / Vue / Svelte / vanilla / Web Components]
- Token build: Style Dictionary [version]
- Code Connect: [available / unavailable]
- Storybook: [scaffolded / not used]
- Build: [build command]   - Run: [run command]
- Driving spec: SPEC-<area>-<n>

## Component mapping
| Component (CMP-) | Figma node ID | Code path | Code Connect file | Spec | Sync hash |
|---|---|---|---|---|---|
| CMP-001 Button/Primary | 12345:678 | components/Button.tsx | code-connect/Button.figma.tsx | SPEC-DS-004 | abc123 |

## Token build status
| Collection | Last built (Figma version) | Status |
|---|---|---|
| Colour Tokens | v15 | up-to-date |
| Spacing | v8 | drift detected |
```

## Figma MCP

Phase B reads from Figma to detect drift. This harness is wired for **figma-console MCP**
(`figma-console-mcp`, in this harness's `.mcp.json`) — the plugin-based server (Figma Desktop +
Desktop Bridge, no rate limits) used for **both** variable extraction during the token build and
Code Connect context. `FIGMA_TOKEN` (from `.env`) is optional — used only for the REST fallback;
local Desktop-Bridge operations need no token.

The REST-based Official Figma MCP is an optional add-on for teams that drive Code Connect through
the Code Connect CLI; it is **not** wired by default. MCP servers are scoped per harness via this
harness's `.mcp.json`; credentials come from environment variables, never literals.

## Templates (co-located)

- `templates/library-code-manifest.md` → `product-codebase/src/design-system/manifest.md`
- `templates/figma-mapping.json` → `product-codebase/src/design-system/figma-mapping.json`
- `templates/component-versioning.md` → an optional in-library versioning policy note (semver:
  major = breaking, minor = additive, patch = fix), kept inside the design-system dir
- `templates/component-changelog.md` → an optional in-library changelog seed (generated/appended,
  not hand-edited)

Stamp the provenance header on copy; create parent dirs on first write.
