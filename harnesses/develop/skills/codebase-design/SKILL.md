---
name: codebase-design
description: >
  Design deep modules at clean seams before writing them: shared vocabulary (module,
  interface, seam, depth, adapter, leverage, locality), the deletion test, and the
  design-it-twice comparison for contested interfaces. Also the vocabulary source when
  another skill needs deep-module language. Triggers on: "codebase design", "deep module",
  "design the interface", "where should the seam go", "module boundaries", "design it
  twice", "make this more testable".
---

# Codebase Design — deep modules at clean seams

> **Role: Develop** | Write-scope: `product-codebase/` — the design lands as the shape of the
> code it precedes; decisions are recorded in the PR / spec thread, no artefact directory.
> Deep method: [`process/20-codebase-design.md`](../../process/20-codebase-design.md).

Design **deep modules**: a lot of behaviour behind a small interface, placed at a clean seam,
testable through that interface. Use the chapter's glossary terms **exactly** — module,
interface, implementation, depth, seam, adapter, leverage, locality.

## Dependency check

- The driving `SPEC-<area>-<n>` (read-only) — the behaviour the module must carry.
- `product-codebase/CLAUDE.md` conventions + the callers the module will serve.
- Domain vocabulary from `product-context/INDEX.md` / the data dictionary — name things in
  the corpus's language, never a parallel glossary.

## Workflow

1. **Name the module and its callers.** What behaviour concentrates here; who crosses the
   interface (callers and tests cross the same seam).
2. **Draft the interface** — everything a caller must know: signature, invariants, ordering,
   error modes, configuration, performance characteristics. Ask: fewer methods? simpler
   params? more complexity hidden?
3. **Place the seam** — its own decision, distinct from what goes behind it. One adapter =
   hypothetical seam; two adapters (production + test) = real one. Dependency handling per
   [`DEEPENING.md`](DEEPENING.md) (in-process / local-substitutable / remote-but-owned /
   true-external).
4. **Contested interface → design it twice.** Spawn parallel sub-agents with radically
   different constraints per [`DESIGN-IT-TWICE.md`](DESIGN-IT-TWICE.md); compare on depth,
   locality, seam placement; recommend one (be opinionated — a strong read, not a menu).
5. **Apply the deletion test**, then record the decision (interface sketch + seam rationale)
   in the PR / spec thread and hand the agreed seams to `tdd`.

## Rules

- **The interface is the test surface** — wanting to test past it means the module is the
  wrong shape.
- **Never introduce a seam nothing varies across.**
- Module-internal restructuring is sanctioned within the spec's implementation; behaviour or
  architecture the spec doesn't cover → switch to Design and amend the spec (**the asymmetry
  rule**), never diverge in code.
- Shallow-module smells flagged at review (`code-reviewer`, Standards axis) come back here
  for a design, not a patch.
