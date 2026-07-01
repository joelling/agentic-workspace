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

> **Reconciled onto ClawVault, not a parallel wiki.** This workspace already ships a graph layer:
> `product-context` is an Obsidian/ClawVault vault, and `scripts/clawvault-index` walks its
> markdown nodes + `[[wikilinks]]` into `.clawvault/graph-index.json`. So the artefacts *are* the
> nodes — there is no separate parallel wiki tree. Phase A builds/refreshes that graph; queries
> traverse it. (Distinct from specs: a spec aggregates upstream **per screen**; query aggregates
> **per entity** — orthogonal axes over the same corpus.)

## Dependency check

- **Phase A** — best after the solution is taking shape, but partial graphs are valid for partial
  projects. Reads across `research/`, `requirements/`, `specs/`, `design/`.
- **Phase B** — reads `.clawvault/graph-index.json` + targeted artefacts by topic.

## Phase A — graph bootstrap

1. **Overlay check.** Confirm the `[[wikilink]]` overlay convention holds: every stable-ID
   reference (`PER-/DS-/BR-/RF-/GP-/PA-/STU-`, `SPEC-`) in any `product-context/**/*.md` also
   appears as `[[ID]]` on the same line/row. The plain ID is the foreign-key for scripts; the
   wikilink is the traversable edge. If artefacts lack the overlay, note it — the graph is weaker
   until adopted, but stable-ID occurrences are still indexed.
2. **Build the index.** Run `scripts/clawvault-index` to (re)generate
   `product-context/.clawvault/graph-index.json` — nodes (every md file) and edges (every
   `[[wikilink]]`). This is the reverse-lookup substrate ("every artefact that cites PER-03").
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
