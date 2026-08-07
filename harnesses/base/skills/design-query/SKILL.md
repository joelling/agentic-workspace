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

> **Answers reconcile onto the compiled graph rather than onto a separate wiki.** This
> workspace already ships a graph layer, so this mode uses it instead of building another one.
>
> `product-context` is an Obsidian/ClawVault vault. **ClawVault** is the graph layer that reads
> that vault. `scripts/graph-compile` compiles the vault's markdown into a **typed** index at
> `.graph/graph.json`, holding nodes, typed edges and diagnostics. The vocabulary for those
> types is in `harnesses/base/GRAPH-SCHEMA.md`. The same run also writes the untyped ClawVault
> projection at `.clawvault/graph-index.json`.
>
> The artefacts themselves are the nodes. There is no separate parallel wiki tree to maintain.
>
> The compiled index is a **cache**. When it disagrees with the markdown, the markdown wins.
>
> Phase A builds or refreshes that graph. Queries then traverse it.
>
> This is a different axis from a spec, not a competitor to one. A spec aggregates upstream
> material per screen. A query aggregates it per entity. The two are orthogonal views over the
> same corpus.

## Dependency check

**Phase A** is the graph bootstrap: the pass that builds the index the queries will read. It
works best after the solution is taking shape, but partial graphs are valid for partial
projects, so an early run still earns its keep. It reads across `research/`, `requirements/`,
`specs/` and `design/`.

**Phase B** is the ongoing query loop. It reads `.graph/graph.json` plus whichever artefacts the
topic points at.

## Phase A — graph bootstrap

1. **Build the index.** Run `scripts/graph-compile`. It builds or rebuilds
   `product-context/.graph/graph.json`, which holds typed nodes for every entity and every file,
   typed edges such as `depends-on`, `renders-on`, `serves` and `cites`, and diagnostics. The
   same run writes the ClawVault projection at `.clawvault/graph-index.json`. This index is what
   makes reverse lookups possible, meaning questions of the form
   "every artefact that cites PER-03". It also runs automatically at session start.

2. **Overlay check.** Read the `rep` field and the diagnostics. The
   **dual-representation convention** asks every referenced entity to carry two forms: the plain ID
   is the foreign key
   that scripts read, and `[[ID]]` is the traversable edge. The **overlay** is that second form,
   the wikilink layer laid over the plain IDs. `fk-without-wikilink` and `wikilink-without-fk`
   findings are exactly where the convention has drifted. Where artefacts lack the overlay, note
   it. The graph is weaker until the convention is adopted, though stable-ID occurrences are
   still indexed. `dangling-target` findings are references to entities that no register defines.

3. **Optional synthesis pages.** A **synthesis page** is a generated per-entity summary,
   gathering what the corpus says about one entity into one place. Generate these only if the
   user wants per-entity summaries, and only **within the active role's write-scope**. A persona
   synthesis under `research/user-models/` is one example. Each page carries a provenance header
   and a `tags: [graph/{type}]` block, and it has four sections:
   **Synthesis · Claims · Cross-references · Delta log**. The Delta log is append-only and survives
   regeneration.
   Synthesis and Claims are overwritten on each regeneration. Shard a page when a cross-reference
   table passes ~200 rows.

## Phase B — query

1. **Route the question** to its sources.

   | Question is about | Where to read |
   |---|---|
   | users, personas | `research/user-models/` plus the persona nodes |
   | screens, flows | `specs/` and `design/` |
   | business rules | `requirements/process-flows/business-rules-register.md` |
   | decisions, rationale | `decisions/` for the ADRs, plus the Decision Log |
   | gaps, health | run `design-lint`, then do targeted reads |
   | open-ended | the graph index first, then targeted artefact reads |
   | scoped work, such as a story's vertical or a slice | the closure walk described below |

   A **closure** is the set of files reachable from one seed by walking the graph's edges.
   `scripts/graph-compile --closure DS-NNN` seeds that walk with a story and lists exactly the
   files in the closure. `--closure "Slice N"` seeds it with a slice instead. Read the files it
   lists rather than the whole corpus.

2. **Answer with citations.** Read the relevant nodes, then write a direct answer with inline
   citations. Cite a source file as `[product-context/path/file.md@vN]`, a stable ID as
   `[DS-NNN]` or `[BR-NN]`, and a graph node as `[[PER-03]]`.

3. **Evaluate for file-back.** A **file-back** is a small write that returns to the corpus
   something the query surfaced, so the next pass starts from richer material. Always ask before
   writing, and write only inside the active role's write-scope.

   | Discovery | What it is | Action |
   |---|---|---|
   | Gap | something should exist but doesn't | offer an AC note on the relevant spec, or add to the lint queue |
   | Contradiction | two artefacts disagree | file to the lint findings queue (🟡) |
   | Recurring pattern | the same structure in 3+ sources | flag as a governance candidate; never codify a principle here |
   | Implicit decision | a decision taken with no rationale recorded | offer an ADR entry in `decisions/` |
   | Stale node | the node no longer matches its source | offer to refresh the synthesis page |

## Rules

- **Citations are mandatory.** The graph is for navigation and synthesis. Always cite the source
  artefact as the authority.
- **Never auto-modify.** Propose every file-back and wait for confirmation. Writes respect the
  active role's write-scope.
- **One node per entity.** Every `PER-/GP-/BR-/RF-/PA-/STU-` is a real artefact and therefore a
  graph node. It is more than a row in an index.
- **Delta logs survive regeneration.** Synthesis and Claims are regenerated each time. Preserve
  the Delta log's append-only history.
- **Obsidian compatibility.** Cross-references use `[[wikilinks]]`, never plain markdown links,
  because plain links are invisible to the graph engine. Use `[[target|alias]]` when you want a
  readable label.
- **Compounding loop.** Every answered query that surfaces a gap or a pattern makes the next pass
  richer.
