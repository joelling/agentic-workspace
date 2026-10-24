<!-- artifact: playbook ch.06 | mode: enablement | updated: 2026-10-23 | evidence: harnesses/*/process/*.md, harnesses/base/process/00-cross-cutting.md, harnesses/design/CLAUDE.md, harnesses/develop/process/00-overview.md -->

# 6 · The Embedded Design Method

← [The four roles](05-the-four-roles.md) · [Index](00-index.md) · next → [Using it daily](07-using-it-daily.md)

The four roles are the *containers*; the **method** is what fills them. This chapter explains how the
method is encoded (skills + process chapters), how artefacts chain together (IDs, registers, foreign
keys), and the two most intricate machines: the Develop loop and the Figma bridge.

## Skills-as-modes, with one home per fact

Each role ships a library of **skills**: instructions the agent loads and runs, triggered by natural
language ("build personas", "map the journey", "compose the screen"). Alongside them sit numbered
**process chapters** (`process/NN-*.md`). The two hold different things, and no fact sits in both:

- The **skill** holds what the agent does when it runs: the steps, their completion criteria and
  the hard rules, with longer branch-specific detail in reference files beside it.
- The **chapter** holds why the mode is shaped that way, how it connects to the other modes, and
  what changed over time. It is written for people, and for the `workflow-update` skill.

Two copies of the same rule drift apart, and the agent cannot tell which one to trust; that is why
the split is strict. The `workflow-update` skill makes each change in the fact's one home and turns
any other copy into a pointer (see [Chapter 10](10-contributing-and-extending.md)). Base, Develop and
Definition follow this layout, as do Design's modes outside Figma. Discovery and Design's Figma modes
are being moved to it, and until then their chapters still overlap
their skills.

## The operational lens: Ingest / Query / Lint

Orthogonal to *which role* owns a mode, every mode does one of three kinds of work
([`harnesses/base/process/00-cross-cutting.md`](../../harnesses/base/process/00-cross-cutting.md)):

- **Ingest** — produce authoritative artefacts from raw inputs or upstream artefacts (most Discovery,
  Definition, and Design modes).
- **Query** — aggregate the corpus into a retrieval surface (`design-query`).
- **Lint** — cross-check artefacts for drift, gaps, or principle violations (`design-lint`).

The cross-cutting modes implement Query (`design-query`) and Lint (`design-lint`,
`design-conformance`, `quality-loop`), with `workflow-update`, `handoff`, and `grilling` as
coordination for control-plane maintenance, cross-role findings, and decision interrogation;
all are available in every role. Both **Query and Lint now read the compiled graph**:
`design-query` traverses `.graph/graph.json` (and uses `graph-compile --closure DS-NNN` to list
exactly the files in a story's or slice's closure), and `design-lint` folds in the compiler's
diagnostics (`dangling-target`, `fk-without-wikilink`, `retired-still-cited`, …) alongside its
semantic checks.

## The artefact chain and its foreign keys

The method's backbone is the chain from [Chapter 2](02-why-it-exists.md), realised as concrete
artefacts, each citing its upstream:

```
research/          requirements/                    specs/ + design/       product-codebase/
─────────          ────────────                     ────────────────       ────────────────
STU- studies   →   DS- stories (AC, edges, INVEST)   →  SPEC-<area>-<n>  →  code + src/design-system/
PER- personas      BR-/EXC- registers                   RF-/GP-/PA-         figma-mapping.json
JOB- jobs          SCR- screens · INT-/DF- registers     design artefacts    tokens (from Figma)
```

Cross-cutting concerns never get copied down the chain. An exception's user-visible outcome becomes a
story acceptance criterion `[EXC-NN]`; its mechanics stay in the exception register. An integration
becomes a `depends-on(INT-NN)` edge, never an AC. A data-flow becomes a `moves-data(DF-NN)` edge. This
**cardinality rule** — one vocabulary shared across the Definition↔Design seam — is what keeps the
story spine technology- and UI-agnostic while still making a story's real dependencies walkable
([`harnesses/definition/process/00-overview.md`](../../harnesses/definition/process/00-overview.md),
[`harnesses/design/process/00-overview.md`](../../harnesses/design/process/00-overview.md)).

Every artefact also carries a **provenance header** so staleness is visible, and superseded artefacts
are **retired, not deleted** (Chapter 2). Foreign keys are resolved by *reading the owning file*,
never by joining a spreadsheet.

These references are exactly what the **compiled knowledge graph** turns into typed edges:
`scripts/graph-compile` reads the corpus and emits `depends-on`, `moves-data`, `renders-on`,
`constrained-by(BR)`, `handles-exception(EXC)`, `serves`, `serves-job`, `collects`, `cites`,
`promotes`, `blocks`, `requested-by`, `for-persona` and `supersedes` edges
(with a `mentions` fallback for prose the schema doesn't model), against the vocabulary in
[`harnesses/base/GRAPH-SCHEMA.md`](../../harnesses/base/GRAPH-SCHEMA.md). The story spine you author is
the graph; the compiler just makes it explicit and checks it. See [Chapter 3](03-architecture.md) for
how the graph is built, typed, and kept a cache rather than a source.

## The Develop loop (per sprint)

Inside the Design role, turning an approved requirement into build-ready screens is a strictly
sequential loop ([`harnesses/design/process/00-overview.md`](../../harnesses/design/process/00-overview.md)):

```
design-canvas  →  Figma screens                              →  design-prototype
  (the spec)       (a designer, or design-screen-compose)         (interactive)
```

- **`design-canvas`** writes the per-screen `SPEC-<area>-<n>` — a thin, Figma-*referencing* contract —
  and maintains the `figma-readiness` index. It heads the loop.
- A screen reaches Figma by **either of two peer paths**: a designer builds the frame directly
  (Figma-first), or `design-screen-compose` assembles it from published components. Neither is
  privileged; the designer chooses per screen.
- **`design-prototype`** makes approved screens interactive. Structure and flow are reviewed in
  Figma itself; there is no separate wireframe step.

### The loop is bidirectional but asymmetric

> "The loop Spec ↔ Figma ↔ Prototype is bidirectional but asymmetric: **Spec → Figma** auto-syncs
> trivial changes (content, state add/remove); **Figma → Spec** (via a composition log) **always
> requires designer approval** — proposed edits are written as a commented-out block at the end of
> the spec, never auto-applied. Rationale: the composition log is *evidence*; the spec is *intent*." —
> [`harnesses/design/process/00-overview.md`](../../harnesses/design/process/00-overview.md)

Intent flows down automatically; evidence flows up only through a human. This is the same
computation-vs-ratification split you see in `/spec-now`.

## The Figma bridge: two servers, one hard gate

Figma work uses two complementary MCP servers ([`harnesses/design/CLAUDE.md`](../../harnesses/design/CLAUDE.md),
[`harnesses/design/process/00-overview.md`](../../harnesses/design/process/00-overview.md)):

- **figma-console plugin MCP** (`mcp__figma-console__*`) — the **write-capable** Plugin-API path every
  `figma-*` execution skill needs, driving Figma Desktop over the Desktop Bridge plugin. It is wired
  in the Design harness `.mcp.json`; `FIGMA_TOKEN` is optional (REST fallback only — local
  Desktop-Bridge operations need no token).
- **Official Figma MCP** — can read and write files and ships its own skills, but is not wired by any
  harness; its optional use is Code Connect generation in Develop's `design-component-library`.

The **`figma-connect` skill is always first** in any Figma session — a hard gate that confirms the
connection is healthy and which file is active before any write. The per-sprint composition order is
fixed: `figma-connect` → `figma-handoff` → `figma-file-setup` →
`figma-screen-compose`, with the foundation-library sub-skills (`figma-tokens`, `figma-component`,
`figma-inventory`, `figma-parking-lot`, `figma-audit`, `figma-docs`, `figma-library-mode`) building
the durable design system underneath.

## The design system, on both sides

The design system exists twice, mirrored:

- **Figma side (Design role)** — `design-foundation-library` builds the 3-file DLS and the token
  schema (three tiers, collections by mode, CSS names stored on each variable). This is the durable surface every sprint consumes from.
- **Code side (Develop role)** — `design-component-library` mirrors the published Figma library into
  `product-codebase/src/design-system/`: Style Dictionary tokens **generated from Figma variables**
  (never authored — manual edits to `tokens/build/` are reverted at the next build), framework
  components, and the universal `figma-mapping.json` bridge
  ([`harnesses/develop/process/00-overview.md`](../../harnesses/develop/process/00-overview.md)).

Figma is authoritative for token values; any code↔Figma drift resolves by *rebuilding from Figma*.
This is Thesis 2 ("reference, don't mirror") applied to the design system: values live in exactly one
place.

## The implementation method (around the build)

Inside the Develop role, three method modes wrap every implementation pass
([`harnesses/develop/process/20-codebase-design.md`](../../harnesses/develop/process/20-codebase-design.md)
· [`21-tdd.md`](../../harnesses/develop/process/21-tdd.md)
· [`22-diagnosing-bugs.md`](../../harnesses/develop/process/22-diagnosing-bugs.md)): design the
module's seam before code (`codebase-design` — deep modules, the deletion test, design-it-twice),
test-drive each acceptance criterion red-first at the pre-agreed seam (`tdd` — vertical slices;
refactoring waits for review), and run failures through a feedback-loop diagnosis instead of
theory-first code reading (`diagnosing-bugs` — regression test before fix). The `code-reviewer`
sub-agent then reviews two-axis (Spec ∥ Standards + the classic code-smell baseline), so a change that
does the wrong thing well — or the right thing badly — can't hide one failure behind the other.

## The two-phase pattern (bootstrap / continuous)

Several modes — `design-foundation-library`, `design-component-library`, `design-governance`,
`design-research`, `design-query` — run in two phases:

- **Phase A (Bootstrap)** — runs **once**, gated on the appropriate upstream (e.g. a spec sanctioning
  the stack for the code library).
- **Phase B (Continuous)** — runs on upstream change with no fixed cadence, typically as a read-only
  **Plan** a human approves, then a scoped **Execute**.

Recognising this pattern tells you what a mode will do the first time versus every time after: build
the scaffold once, then sync deltas with drift detection forever.

---

**Next:** [Operating it day-to-day →](07-using-it-daily.md)
