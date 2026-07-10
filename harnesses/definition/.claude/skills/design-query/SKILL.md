---
name: design-query
description: >
  Two-phase compounding query mode over the product context. Phase A (graph bootstrap): ensure
  the [[wikilink]] overlay across product-context artefacts and build the ClawVault graph index,
  optionally generating per-entity synthesis pages. Phase B (ongoing query): answer
  natural-language questions with cited answers drawn from the corpus + graph, and file insights
  back (gaps → spec acceptance criteria, contradictions → lint queue, recurring patterns →
  governance) — always with confirmation. Triggers on: "design-query", "what do we know about",
  "which screens are affected by", "find all references to", "what have we decided about",
  "build the graph", "index the project", "search the artefacts", "who are our personas",
  "what rules apply to", "are there gaps in", or any cross-artefact knowledge question.
---

# Design Query — corpus search over the product context (ClawVault-backed)

> **Reconciled onto the compiled graph, not a parallel wiki.** This workspace already ships a
> graph layer: `product-context` is an Obsidian/ClawVault vault, and `scripts/graph-compile`
> compiles its markdown into a **typed** index (`.graph/graph.json` — nodes, typed edges,
> diagnostics; vocabulary in `harnesses/base/GRAPH-SCHEMA.md`) plus the untyped ClawVault
> projection (`.clawvault/graph-index.json`). So the artefacts *are* the nodes — there is no
> separate parallel wiki tree, and the compiled index is a **cache**: when it disagrees with the
> markdown, the markdown wins. Phase A builds/refreshes that graph; queries traverse it.
> (Distinct from specs: a spec aggregates upstream **per screen**; query aggregates
> **per entity** — orthogonal axes over the same corpus.)

## Dependency check

- **Phase A** — best after the solution is taking shape, but partial graphs are valid for partial
  projects. Reads across `research/`, `requirements/`, `specs/`, `design/`.
- **Phase B** — reads `.graph/graph.json` + targeted artefacts by topic.

## Phase A — graph bootstrap

1. **Build the index.** Run `scripts/graph-compile` to (re)generate
   `product-context/.graph/graph.json` — typed nodes (every entity and file), typed edges
   (`depends-on`, `renders-on`, `serves`, `cites`, …), and diagnostics — plus the ClawVault
   projection `.clawvault/graph-index.json`. This is the reverse-lookup substrate ("every
   artefact that cites PER-03"). It also runs automatically at session start.
2. **Overlay check.** Read the `rep` field and diagnostics: `fk-without-wikilink` /
   `wikilink-without-fk` findings are exactly where the dual-representation convention (plain ID
   = foreign key for scripts, `[[ID]]` = traversable edge) has drifted. If artefacts lack the
   overlay, note it — the graph is weaker until adopted, but stable-ID occurrences are still
   indexed. `dangling-target` findings are references to entities no register defines.
3. **Optional synthesis pages.** If the user wants per-entity summaries, generate them **within
   the active role's write-scope** (e.g. a persona synthesis under `research/user-models/`), each
   carrying a provenance header and a `tags: [graph/{type}]` block, with sections **Synthesis ·
   Claims · Cross-references · Delta log**. The Delta log is append-only and survives regeneration;
   Synthesis/Claims are overwritten. Shard a page when a cross-reference table passes ~200 rows.

## Phase B — query

1. **Route the question** to its sources:
   - users/personas → `research/user-models/` + persona nodes
   - screens/flows → `specs/` + `design/`
   - business rules → `requirements/process-flows/business-rules-register.md`
   - decisions/rationale → `decisions/` (ADRs) + Decision Log
   - gaps/health → run `design-lint`, then targeted reads
   - open-ended → graph index first, then targeted artefact reads
   - scoped work (a story's vertical, a slice) → `scripts/graph-compile --closure DS-NNN` (or
     `--closure "Slice N"`) lists exactly the files in the closure — read those, not the corpus
2. **Answer with citations.** Read the relevant nodes; write a direct answer with inline citations:
   source `[product-context/path/file.md@vN]`, stable ID `[DS-NNN]`/`[BR-NN]`, graph node `[[PER-03]]`.
3. **Evaluate for file-back** (always ask before writing; writes land only in the active role's scope):

   | Discovery | Action |
   |---|---|
   | Gap — something should exist but doesn't | offer an AC note on the relevant spec, or add to the lint queue |
   | Contradiction — two artefacts disagree | file to the lint findings queue (🟡) |
   | Recurring pattern — same structure in 3+ sources | flag as a governance candidate (never codify a principle here) |
   | Implicit decision, no rationale | offer an ADR entry in `decisions/` |
   | Node stale vs. its source | offer to refresh the synthesis page |

## Rules

- **Citations are mandatory** — the graph is for navigation/synthesis; always cite the source
  artefact as the authority.
- **Never auto-modify.** Every file-back is proposed and confirmed; writes respect the active
  role's write-scope.
- **One node per entity** — every `PER-/GP-/BR-/RF-/PA-/STU-` is a real artefact (a graph node),
  not just a row in an index.
- **Delta logs survive regeneration**; Synthesis/Claims are regenerated. Preserve append-only history.
- **Obsidian compatibility** — cross-references use `[[wikilinks]]`, never plain markdown links
  (plain links are invisible to the graph engine). Use `[[target|alias]]` for readable labels.
- Compounding loop: every answered query that surfaces a gap or pattern makes the next pass richer.
