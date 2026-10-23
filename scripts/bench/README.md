# Graph benchmark — "with graph" vs "without graph"

A self-contained experiment that measures whether the compiled knowledge graph
(`scripts/graph-compile`) is worth its cost, compared to just grepping the raw
markdown. **The with-graph side is charged the compile time**, not only the
query time — that is the whole point of the comparison.

Everything lives in this one folder. It touches nothing else in the workspace,
and all data it generates is disposable (see [Cleaning up](#cleaning-up)).

---

## TL;DR — run it

```sh
scripts/bench/bench-run
```

That runs the default sweep (100, 500, 2000 stories), prints a live summary, and
writes a report to `scripts/bench/generated/results/results.md`. Takes ~2 minutes.
Open the report:

```sh
cat scripts/bench/generated/results/results.md
```

Prerequisites (already present in this workspace): **python3** and **ripgrep (`rg`)**.

---

## What it actually compares

Two ways to answer the same question about the product-context corpus:

| | **With graph** | **Without graph** |
|---|---|---|
| how | compile the markdown into `graph.json`, then read that index | scan the raw markdown with `ripgrep` |
| cost counted | **compile time + query time** | query time only |
| tool | `graph-query` | `grep-query` |

…across two operations:

- **closure** — "list every file in story `DS-x`'s vertical" (its screen, fields,
  rules, exceptions, integrations, data-flow, study). A *multi-hop* walk. This is
  the real operation the harness uses at the `/spec-now` → `snapshot-slice` gate.
  It is the graph's **better** case.
- **reverse** — "which files reference study `STU-y`". A *single-pass* lookup.
  This is grep's **better** case.

…over a **synthetic corpus** generated at several sizes, so you can see how the
answer changes as the corpus grows.

---

## How to run it

```sh
# default sweep: 100, 500, 2000 stories
scripts/bench/bench-run

# custom sizes and more repetitions (more reps = steadier medians)
scripts/bench/bench-run --sizes 100,500,2000,8000 --reps 25

# re-render the report from the last run WITHOUT re-measuring
scripts/bench/bench-run --report-only

# keep the generated corpora on disk (default: each is deleted after measuring)
scripts/bench/bench-run --keep-corpora
```

| flag | meaning | default |
|---|---|---|
| `--sizes` | comma-separated story counts to test | `100,500,2000` |
| `--reps` | timed repetitions per query (median is reported) | `15` |
| `--compile-reps` | timed repetitions of the compile | `3` |
| `--probes` | how many different ids to probe per size | `8` |
| `--keep-corpora` | don't delete corpora after measuring | off |
| `--report-only` | re-render `results.md` and `results.csv` from the last `results.json` | off |

Outputs land in `scripts/bench/generated/results/`:
`results.md` (human), `results.csv` (spreadsheet), `results.json` (raw).

**Bigger is slower and bigger on disk.** Corpora are generated one at a time and
deleted right after, so peak disk stays at a single corpus. 8000 stories is a few
minutes and ~50 MB while it runs.

---

## How to read the results

Each row is one corpus size. Times are **median milliseconds**. There are two
clocks, and the difference matters:

- **work** — the algorithm only (graph: read + parse `graph.json`, then walk it;
  grep: the ripgrep scans). This is the fair *index-vs-scan* number.
- **wall** — end-to-end time for one process. Both query tools are Python, so both
  pay a ~20 ms interpreter-startup floor. `wall − work` ≈ that shared floor.

The headline number is **break-even N\***:

> **N\* = compile time ÷ (grep_work − graph_work)**
>
> "How many queries can you run between edits before compiling the graph pays for
> itself?" If grep is *also* faster per query, there's nothing to repay and it
> reads **`never`**.

Worked example — `closure` at 100 stories: compile ≈ 160 ms, graph query ≈ 4.7 ms,
grep query ≈ 21 ms. The graph saves ~16 ms per query but cost 160 ms to build, so
it breaks even at ≈ 10 queries. Run more than 10 closures before your next edit →
the graph wins. Run fewer → grep was cheaper.

Three things to look for:

1. **cold (compile + 1 query)** — the true cost of the *first* graph answer after
   an edit. Always far bigger than a single grep, because the compile runs first.
2. **the trend down each column** — `graph work` grows with corpus size (it
   re-parses the whole `graph.json` every query); `grep work` stays nearly flat
   (ripgrep only touches matching files). So the graph's advantage shrinks — and
   eventually reverses — as the corpus grows.
3. **closure vs reverse** — the graph does best on multi-hop closure over a small
   corpus; grep wins reverse lookups almost everywhere.

If a row is marked **⚠️WRONG**, the two methods disagreed with the ground truth —
the timings on that row are meaningless (see next section).

---

## Why you can trust the numbers (the correctness gate)

A speed comparison is worthless if the two methods return different answers. So
for every probe, the runner checks each method's answer against the oracle:

```
graph-query result  ==  oracle      (closure and reverse probes)
grep-query result   ==  oracle      (closure and reverse probes)
graph-compile --closure  ==  oracle (closure probes only)
```

- **oracle** = the ground-truth answer, written by the generator itself from its
  own bookkeeping (it knows exactly what it wrote).
- **graph-compile --closure** = the real shipped tool, used as an independent
  cross-check that our fast in-memory walk matches it. Reverse probes have no
  such cross-check. If `graph-compile --closure` exits non-zero for a probe, the
  cross-check is skipped for that probe without a message.

Any mismatch prints a diff and marks the row ⚠️WRONG, and `bench-run` exits
non-zero. A clean run means both query tools matched the oracle on every probe,
and `graph-compile --closure` matched it on every closure probe where it ran.

---

## What the corpus looks like

`gen-corpus <n>` writes a synthetic vault whose markdown matches the real
extraction shapes in `harnesses/base/GRAPH-SCHEMA.md`, so `graph-compile` parses
every intended node and edge. Each story gets a dedicated "vertical":

```
DS-k ─constrained-by→ BR-k     DS-k ─renders-on→ SCR-k ─collects→ FLD-2k-1, FLD-2k
DS-k ─handles-except→ EXC-k    DS-k ─cites→ STU-j   (studies shared across stories)
DS-k ─depends-on→ INT-k        SCR-k ─serves→ DS-k
DS-k ─moves-data→ DF-k
```

Registers are consolidated (all `BR` blocks in one file, etc.), exactly like a
real vault. The design is deterministic (same `n` → identical corpus) and each
story's closure is a fixed, predictable set of files — which is what makes the
two methods exactly comparable.

**Deliberate limitation:** this is a *tidy* corpus — every id lives in its
documented home register, and closures are shallow. That is charitable to grep
(it can map an id to a file by convention, no search needed). A messier or deeper
corpus would shift the result toward the graph. The numbers here are a floor on
the graph's value, not a ceiling. This is synthetic by necessity: the real
`product-context/` vault is a separate repo not present in this workspace.

---

## Files in this folder

| file | role |
|---|---|
| `bench-run` | orchestrator: generate → compile → time → gate → report |
| `gen-corpus` | deterministic synthetic-vault generator (+ ground-truth oracle) |
| `graph-query` | **with-graph** reader (loads prebuilt `graph.json`, walks it) |
| `grep-query` | **without-graph** baseline (ripgrep over raw markdown) |
| `benchlib.py` | shared helpers (id format, home paths, ripgrep wrapper) |
| `clean` | delete generated data |
| `generated/` | all corpora + results (git-ignored; safe to delete anytime) |

---

## Cleaning up

Everything generated is git-ignored and disposable.

```sh
scripts/bench/clean          # delete the big corpora, keep results/
scripts/bench/clean --all    # delete everything under generated/
rm -rf scripts/bench         # remove the entire benchmark tool, no side effects
```
