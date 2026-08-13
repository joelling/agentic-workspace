# Develop — method index

> **Develop role** · the converge half of the **solution** diamond. Method index for this role.
> Read-only reference; the per-mode chapters ([18-component-library](18-component-library.md),
> [19-implement-screen](19-implement-screen.md), [20-codebase-design](20-codebase-design.md),
> [21-tdd](21-tdd.md), [22-diagnosing-bugs](22-diagnosing-bugs.md),
> [23-quality-conformance](23-quality-conformance.md)) are the deep SSOTs. Change
> them through the `workflow-update` skill, which propagates to the SKILL.md.

## Place in the double-diamond

Develop **converges** the solution space: it implements approved specs in code. It is the **only**
role with write access to `product-codebase/` and has **no** product-context write access.

```
research/ (Discovery)  →  requirements/ (Definition)  →  specs/ (Design)  →  product-codebase/ (you)
```

**Write-scope: `product-codebase/` only** (the ported design-system mode scopes itself further to
`product-codebase/src/design-system/`). You **consume** specs; you do not rewrite them.

> **The asymmetry rule (enforced).** If a spec is wrong or incomplete, **switch to the Design
> harness and amend it** — a traceable change. Do not diverge silently in code; implementation that
> quietly contradicts the spec breaks the `research → requirement → spec → code` chain.

## Modes

**Build modes (Figma-first, bottom-up):**

| Mode | Produces |
|---|---|
| `design-component-library` | The **code-side mirror** of the Figma design system across **three legs** (one per Figma DLS file): **tokens** (Style Dictionary, generated from **live** Figma variables, never authored), **components** re-implementing published Figma components (atoms & molecules), and the **asset library** — illustrations & custom graphics exported from Figma as SVG. Plus the `figma-mapping.json` bridge (components + assets, real node IDs; + optional Code Connect). Emits a build-time token-parity report; re-exports assets on drift. |
| `implement-screen` | The **screen (organism)** built **1:1 from its Figma frame** with **construction parity** — same tokens, same components, the same `parent → child → grandchild` layout model, same exported assets: the frame is the visual SSOT, resolved + screenshotted first; the screen is composed **from the code library** (never fabricated markup / redrawn graphics); a screenshot-diff of the running screen vs the frame + a `parity-ledger.md` entry prove the match. The code-side twin of the Design harness's `design-screen-compose`. |

**Method & gate modes (the implementation pass around the build):**

| Mode | Produces |
|---|---|
| `codebase-design` | A **module/seam design** — the interface sketch + seam-placement decision (a design-it-twice comparison when contested), recorded in the PR/spec thread; the shared vocabulary (module, interface, seam, depth, adapter) every other Develop mode uses. No artefact directory — the design lands as the shape of the code it precedes. |
| `tdd` | **AC-mapped tests, red-first, at pre-agreed seams** — each acceptance criterion → ≥1 legibly-named test (the `test-author` constraint), co-located with the code; the red→green loop `/implement-spec` runs per slice. |
| `diagnosing-bugs` | A **pinned reproduction** (the feedback loop), the fix, a **regression test at a correct seam** (or the documented absence of one — itself a finding, routed to `codebase-design`), instrumentation grep-clean, and the confirmed-hypothesis post-mortem line in the commit/PR with the driving spec id. |
| `quality-conformance` | The **product-plane ISO 5055 gate**: stack-native analyzer config covering the four characteristics, the rule→CWE→characteristic **mapping manifest** (`docs/quality/iso5055-map.md`), and a blocking **`audit:code`** script wired into product CI beside `lint:design` (warn-before-block staging for existing codebases). |

**The build order is bottom-up** — `design-component-library` (atoms/molecules) **then**
`implement-screen` (organism/screen), mirroring the design phase's own atoms→molecules→organisms→screen
order. A screen is only built once every part its frame uses exists in the library. Within the
pass, module shape is designed before code (ch. 20), tests lead implementation (ch. 21), and
unexplained failures run the diagnosis loop (ch. 22).

The day-to-day workflow (branch per spec, cover acceptance criteria with tests, open a PR linking the
spec) is orchestrated by the **`/implement-spec`** command, which is now **Figma-first**: for every
screen a spec builds it resolves + screenshots the frame, confirms the library covers it (growing it
first if not), runs `implement-screen` to compose, and produces a frame-vs-running-screen parity diff.
For a `SPRINT-<slice>` manifest it consumes the manifest's frozen **`## Build order`** through
`scripts/plan-tasks <slice> --status` and works the **frontier** — the first tasks whose prerequisites
are all evidenced — instead of re-deriving the sequence each session. Commits reference the driving
**task key** (`SPEC-<area>-<n>:AC-NN`) beside the spec id; the status board is derived from exactly
that evidence plus the parity ledger, never stored in the manifest. On a revised manifest
(`version:` > 1), `plan-tasks <slice> --delta` names the added / removed / **invalidated** work — an
invalidated task's test proves the old AC wording, so it is re-verified, not trusted.
The `code-reviewer` / `test-author` sub-agents assist. Cross-cutting modes (`design-lint`,
`design-conformance`, `design-query`, `grilling`, `quality-loop`, `workflow-update`, plus the `handoff`
queue) ride above the role split — see
[base/process/00-cross-cutting.md](../../base/process/00-cross-cutting.md).

> **Why Figma-first (the mistake this prevents).** The spec is thin on visuals *by design* — it
> *references* a Figma frame, it does not transcribe layout. A screen built from the spec markdown
> alone therefore has no visual truth to build against and reconstructs the UI from behavioural ACs,
> which cannot reproduce a frame. Slice-0 shipped an entire app in the wrong typeface this way. The
> frame **must** be opened and diffed; only the *verdict* on closeness is advisory (a human decides),
> never the *act of comparing*.

## Operational lens — Ingest / Query / Lint

`design-component-library` is **Ingest**: it generates code artefacts from an upstream source (the
Figma library) under a spec. `design-lint` (base) checks parity between the Figma library and this
code library; `design-query` (base) picks up the code library's entries into the queryable corpus.
The three method modes (`codebase-design`, `tdd`, `diagnosing-bugs`) are **method**, not
Ingest/Query/Lint — their `Kind` is `—`, mirroring the base coordination modes.

## Pipeline & ordering

The design-system mode mirrors the upstream Design-side library lifecycle in two phases:

1. **Phase A (Bootstrap)** — runs **once**, after the Design harness publishes the Figma Foundation
   file and **only once a spec sanctions** the stack and first slice. Scaffolds the library,
   initialises Style Dictionary, builds the first token output, scaffolds component skeletons, writes
   `figma-mapping.json`.
2. **Phase B (Continuous, Plan/Execute)** — runs on upstream change with no fixed cadence. A
   read-only **Plan** (diff Figma against code, build a delta report) that a human approves, then a
   scoped **Execute** (rebuild tokens, update components, refresh the bridge, bump the manifest).

### Key trigger rules (distilled)

- **Design publishes the Figma Foundation file (first time)** → Phase A bootstrap — but **only if a
  `SPEC-<area>-<n>` fixes the stack and scope**. If no spec exists, **flag the gap and stop**; don't
  invent the stack.
- **Design publishes a new component / revises a token / deprecates a component** → Phase B (Plan →
  approval → Execute).
- **A consumer reports code↔Figma drift** → Phase B; resolution for any token-value mismatch is
  always "rebuild from Figma" (Figma is authoritative).
- **A coordinated library migration** → Design migrates the Figma library first; this mode rebuilds
  against the migrated library second.
- **A token must change** → change the Figma variable upstream (Design), then rebuild here; manual
  edits to `tokens/build/` are reverted at the next build.

## Where outputs land

`design-component-library` writes under `product-codebase/src/design-system/`; `implement-screen`
writes the screens themselves under `product-codebase/src/screens/` (both inside Develop's
`product-codebase/` write-scope).

| Mode | Output | Create-path |
|---|---|---|
| `implement-screen` | Screen composed from the code library | `product-codebase/src/screens/<area>/` |
| `implement-screen` | Screen↔frame parity ledger (advisory) | `product-codebase/src/screens/parity-ledger.md` |
| `design-component-library` | Token source (pulled from live Figma) | `product-codebase/src/design-system/tokens/source/` |
| `design-component-library` | Asset library (illustrations/graphics, exported SVG) | `product-codebase/src/design-system/assets/` |
| `design-component-library` | Style Dictionary config | `product-codebase/src/design-system/tokens/config.json` |
| `design-component-library` | Built token output (generated) | `product-codebase/src/design-system/tokens/build/` |
| `design-component-library` | Framework components | `product-codebase/src/design-system/components/` |
| `design-component-library` | Figma↔code bridge (universal) | `product-codebase/src/design-system/figma-mapping.json` |
| `design-component-library` | Code Connect (enrichment, optional) | `product-codebase/src/design-system/code-connect/*.figma.tsx` |
| `design-component-library` | Library manifest | `product-codebase/src/design-system/manifest.md` |
| `design-component-library` | Consumed upstream versions | `product-codebase/src/design-system/_upstream.md` |
| `tdd` | AC-mapped tests (red-first, seam-level) | `product-codebase/` — co-located with the code they test |
| `diagnosing-bugs` | Regression test + cleaned fix | `product-codebase/` — co-located at the correct seam |
| `diagnosing-bugs` | Throwaway repro/HITL harnesses (deleted at Phase 6 cleanup) | `product-codebase/scripts/debug/` |
| `codebase-design` | Interface sketch + seam decision (design-it-twice comparison when contested) | the PR / spec thread — no directory |
| `quality-conformance` | Rule→CWE→characteristic mapping manifest | `product-codebase/docs/quality/iso5055-map.md` |
| `quality-conformance` | Analyzer config + the blocking `audit:code` script + CI wiring | `product-codebase/` toolchain + CI files |

> **Inputs (read-only):** the driving `product-context/specs/SPEC-<area>-<n>` (behaviour SSOT +
> Figma frame pointer); the **Figma frame** each screen builds (visual SSOT, via figma-console); the
> Design harness's published Figma library, learned from
> `[[product-context/design/foundation-library/inventory.md]]` (ClawVault wikilink). All referenced,
> never written.

## Gates

| Gate | Kind | Rule |
|---|---|---|
| Spec gate | hard | No bootstrap/generation without a `SPEC-<area>-<n>` fixing the stack and first slice; else flag the gap and stop. |
| Phase B approval | hard | The read-only Plan/delta is approved by a human before any Execute mutates the codebase. |
| Figma is authoritative | hard | Tokens generated from **live** Figma (re-pulled at build time), never authored; manual edits to `tokens/build/` or `tokens/source/` are reverted at next build. |
| Token parity report | produce=hard / verdict=advisory | Every token build emits a code-vs-live-Figma parity report (**fonts included**); a human resolves drift — never flagged-then-ignored. |
| Frame resolved before build | hard | `implement-screen`: no screen code before its Figma frame is resolved + screenshotted; no resolvable pointer → flag the gap, switch to Design. |
| Compose from library, bottom-up | hard | `implement-screen`: every part the frame uses — component **and illustration/graphic** — exists in the code library first; screens are composed from it, never fabricated or inline-redrawn. |
| Construction parity | hard | `implement-screen`: same tokens, same components, the same `parent → child → grandchild` layout model (spacing bound to the six semantic tokens; grow+align, no spacers), same exported assets — one method with the design phase, none re-invented in code. |
| Assets exported, not redrawn | hard | `design-component-library`: illustrations & custom graphics are exported from Figma as SVG, mapped, re-exported on drift; never hand-drawn in code (icons may come from an icon library). |
| Screen parity diff | produce=hard / verdict=advisory | `implement-screen`: every screen carries a frame-vs-running-screen screenshot-diff + a `parity-ledger.md` entry; drift is consciously resolved, never silently shipped. |
| Branch + merge gate | hard | Branch per spec (`spec/SPEC-<area>-<n>`); reference the spec ID in commits; a human gates the PR merge — never self-merge to a protected branch. |
| `figma-mapping.json` universal | hard | Always written **with real node IDs**; Code Connect is optional enrichment, written only when the Figma plan supports it. |
| Tests lead | hard | Within `/implement-spec`, each AC's failing test precedes its implementation at a pre-agreed seam (ch. 21); test-after is the exception and is named in the PR. |
| Schema-grounded queries | hard | No join, column reference, or key mapping written from recall — resolved against the schema SSOT (schema MCP when wired, else migrations); an unresolvable relationship is a flagged gap, not a guess. |
| Fixture anti-collision | hard | Test fixtures assign disjoint ID ranges per entity type (ch. 21) — a mis-joined key fails red, never matches by coincidence. |
| Blast radius enumerated | hard | Callers of any modified exported/shared symbol are enumerated (language-server MCP when wired, else search); `code-reviewer` re-checks at review. |
| Regression test or documented absence | hard | Every diagnosed bug ends with a regression test at a **correct seam**, or the absence-of-seam finding recorded and routed to `codebase-design` (ch. 22). |
| Instrumentation cleanup | hard | No `[DEBUG-…]` tag and no `scripts/debug/` harness survives the PR (ch. 22 Phase 6). |
| Product quality gate | staged | `quality-conformance` (ch. 23): `audit:code` + the mapping manifest in product CI — advisory for existing codebases until the manifest's Staging condition arms it; coverage gaps flagged, never faked. |
| Retire, don't delete | hard | A deprecated code component is marked, not removed, while consumers remain. |

After a build, keep the chain walkable:

```sh
scripts/sync-status         # provenance/version staleness sweep
scripts/sync-traceability   # research → requirement → spec → code chain integrity
scripts/sync-retirement     # retire-don't-delete pointer integrity (deprecated components)
scripts/clawvault-index     # the code library joins the queryable corpus
```

## Tools (Figma MCP)

Phase B reads from Figma to detect drift, and benefits from **both** servers being connected (scoped
per harness via this harness's `.mcp.json`, credentials from environment variables):

- **figma-console MCP** (tools from the `figma-console` MCP server) — variable extraction during the token build
  (plugin-based, no rate limits).
- **Official Figma MCP** — Code Connect generation when available (REST-based, integrates with the
  Code Connect CLI).

### Code-plane SSOT slots (per product)

Two further MCP slots ground Develop in the code plane's own SSOTs — **wired per product in
both adapters** (`adapters/claude/mcp.json` + `adapters/codex/config.toml`; `doctor` asserts
MCP parity), credentials from `.env`:

- **Schema MCP** — a read-only database/schema server; the "schema-grounded queries" gate
  resolves joins and key mappings against it (else the migration files), never from recall.
- **Language-server MCP** — caller enumeration for the "blast radius" gate; else search.

Neither is bundled — the framework cannot know the product's stack; the slot and the gates
above are the contract. Do not compile a parallel code graph and do not mirror the schema
into markdown: reference the richer SSOT, live-query what a tool already owns.
