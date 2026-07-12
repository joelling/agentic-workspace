# Develop — method index

> **Develop role** · the converge half of the **solution** diamond. Method index for this role.
> Read-only reference; the per-mode chapter ([18-component-library](18-component-library.md)) is the
> deep SSOT. Change it through the `workflow-update` skill, which propagates to the SKILL.md.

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

| Mode | Produces |
|---|---|
| `design-component-library` | The **code-side mirror** of the Figma design system: Style Dictionary code tokens (generated from Figma variables, never authored), framework components re-implementing published Figma components, and the `figma-mapping.json` Figma↔code bridge (+ optional Code Connect). |

The day-to-day implementation workflow (branch per spec, cover acceptance criteria with tests, open
a PR linking the spec) is carried by the `/implement-spec` command and the `code-reviewer` /
`test-author` sub-agents. Cross-cutting modes (`design-lint`, `design-query`, `workflow-update`)
ride above the role split — see [base/process/00-cross-cutting.md](../../base/process/00-cross-cutting.md).

## Operational lens — Ingest / Query / Lint

`design-component-library` is **Ingest**: it generates code artefacts from an upstream source (the
Figma library) under a spec. `design-lint` (base) checks parity between the Figma library and this
code library; `design-query` (base) picks up the code library's entries into the queryable corpus.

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

Every create-path sits inside `product-codebase/src/design-system/` (Develop's write-scope).

| Mode | Output | Create-path |
|---|---|---|
| `design-component-library` | Token source (pulled from Figma) | `product-codebase/src/design-system/tokens/source/` |
| `design-component-library` | Style Dictionary config | `product-codebase/src/design-system/tokens/config.json` |
| `design-component-library` | Built token output (generated) | `product-codebase/src/design-system/tokens/build/` |
| `design-component-library` | Framework components | `product-codebase/src/design-system/components/` |
| `design-component-library` | Figma↔code bridge (universal) | `product-codebase/src/design-system/figma-mapping.json` |
| `design-component-library` | Code Connect (enrichment, optional) | `product-codebase/src/design-system/code-connect/*.figma.tsx` |
| `design-component-library` | Library manifest | `product-codebase/src/design-system/manifest.md` |
| `design-component-library` | Consumed upstream versions | `product-codebase/src/design-system/_upstream.md` |

> **Inputs (read-only):** the driving `product-context/specs/SPEC-<area>-<n>`; the Design harness's
> published Figma library, learned from `[[product-context/design/foundation-library/inventory.md]]`
> (ClawVault wikilink). Both are referenced, never written.

## Gates

| Gate | Kind | Rule |
|---|---|---|
| Spec gate | hard | No bootstrap/generation without a `SPEC-<area>-<n>` fixing the stack and first slice; else flag the gap and stop. |
| Phase B approval | hard | The read-only Plan/delta is approved by a human before any Execute mutates the codebase. |
| Figma is authoritative | hard | Tokens are generated from Figma, never authored; manual edits to `tokens/build/` are reverted at next build. |
| Branch + merge gate | hard | Branch per spec (`spec/SPEC-<area>-<n>`); reference the spec ID in commits; a human gates the PR merge — never self-merge to a protected branch. |
| `figma-mapping.json` universal | hard | Always written; Code Connect is optional enrichment, written only when the Figma plan supports it. |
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
