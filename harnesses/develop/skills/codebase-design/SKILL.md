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
> code it precedes. There is no artefact directory of its own, and decisions are recorded in
> the PR or spec thread. Deep method:
> [`process/20-codebase-design.md`](../../process/20-codebase-design.md).

A **deep module** carries a lot of behaviour behind a small interface. Place it at a clean
seam and make it testable through that interface. Use the chapter's glossary terms exactly:
module, interface, implementation, depth, seam, adapter, leverage, locality.

## Dependency check

- The driving `SPEC-<area>-<n>` (read-only) — the behaviour the module must carry.
- `product-codebase/CLAUDE.md` conventions, plus the callers the module will serve.
- Domain vocabulary from `product-context/INDEX.md` and the data dictionary — name things in
  the corpus's language, never a parallel glossary.

## Workflow

1. **Name the module and its callers.** Say what behaviour concentrates here, and who crosses
   the interface. Callers and tests cross the same seam.
2. **Draft the interface.** The interface is everything a caller must know: signature,
   invariants, ordering, error modes, configuration, and performance characteristics. Then ask
   whether it could have fewer methods, simpler params, or more complexity hidden.
3. **Place the seam.** A **seam** is the location at which a module's interface lives. Where
   to put it is its own decision, distinct from what goes behind it. One adapter means a
   hypothetical seam, and two adapters, production plus test, mean a real one. Handle
   dependencies per [`DEEPENING.md`](DEEPENING.md), which sorts them into in-process,
   local-substitutable, remote-but-owned, and true-external.
4. **Design it twice when the interface is contested.** Spawn parallel sub-agents with
   radically different constraints per [`DESIGN-IT-TWICE.md`](DESIGN-IT-TWICE.md). Compare them
   on depth, locality, and seam placement, then recommend one. Be opinionated: give a strong
   read rather than a menu.
5. **Apply the deletion test.** Imagine the module deleted. If complexity vanishes it was a
   pass-through; if complexity reappears across its callers it was earning its keep. Then
   record the decision, meaning the interface sketch and the seam rationale, in the PR or spec
   thread, and hand the agreed seams to `tdd`.

## Rules

- The interface is the test surface. Wanting to test past it means the module is the wrong
  shape.
- Never introduce a seam nothing varies across.
- Module-internal restructuring is sanctioned within the spec's implementation. Behaviour or
  architecture the spec doesn't cover goes to Design instead: switch roles, amend the spec, and
  never diverge in code. That split is **the asymmetry rule**.
- Shallow-module smells flagged at review by `code-reviewer`, on its Standards axis, come back
  here for a design rather than a patch.
