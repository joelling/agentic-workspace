---
description: Snapshot the next release slice into a frozen SPRINT manifest — if it is ready to build
argument-hint: [optional slice id, e.g. 0 — defaults to the next unfrozen slice]
allowed-tools: Read, Grep, Glob, Write, Edit, Bash(git -C:*), Bash(scripts/snapshot-slice:*), Bash(scripts/graph-gate:*), Bash(scripts/plan-tasks:*), Bash(scripts/graph-compile:*)
---

Assess whether the next release slice is ready for implementation and, if it is, write its frozen
sprint snapshot. This is a **readiness gate first, a writer second** — it never fabricates a manifest
over screens or verticals that aren't ready. These steps are the only copy of the sprint method; the
`design-canvas` skill sends sprint requests here. Why it works this way:
`harnesses/design/process/13-canvas.md`.

## 1. Determine the slice

- If `$ARGUMENTS` names a slice, use it. Otherwise the target is the
  **lowest slice in `product-context/requirements/stories/release-slices.md` that has no *frozen* `SPRINT-<slice>.md`**
  in `product-context/specs/` (a manifest with `status: frozen`). A `draft` snapshot means the slice
  is mid-assessment — resume it, don't start a new one.
- **A named slice that is already frozen is a revision request** — the human wants the sprint's
  scope changed mid-flight. Jump to step 6; do not write a second manifest for the slice, and do
  not edit the frozen one in place.
- Read the slice's stories from `release-slices.md`.

## 2. Walk the closure (deterministic, not hand-picked)

For each in-slice story file under `requirements/stories/`, walk its foreign keys one hop:
`[BR-NN]`/`[EXC-NN]` on AC, `depends-on(INT-NN)`, `moves-data(DF-NN)`, `renders-on(SCR-NNN)`, and the
fields those screens collect. Run **`scripts/snapshot-slice <slice> --json`**, the deterministic
walker and coverage audit; hand-walk only if the tool is unavailable. This selection is a graph
walk: if you hand-picked, you produced an inventory, not a manifest.

**Stories outside the slice.** If the JSON has `outside_slice_dependencies`, some in-slice story
`depends-on(DS-NNN)` a story the slice did not select. Stop and ask the human, with this choice:

- **Run the full walk** (`--transitive`). Those stories, and the stories they depend on, join the
  closure: their rules, exceptions, integrations, data flows and screens are frozen with the sprint,
  and the readiness gate checks them too. Choose it when the dependency is not built yet, so the
  sprint builds on everything its stories rely on. It grows the sprint beyond the selected slice,
  and a pulled story that fails the gate blocks the freeze.
- **Keep the slice** (the default). Record each dependency in the manifest's build-readiness audit
  as an assumption, for example "DS-001 is built in Slice 0". Choose it when the dependency already
  exists or ships in an earlier sprint.

Re-run with `--transitive` if the human picks the full walk; the JSON then lists them under
`pulled_in`.

## 3. Readiness gate — three checks

- **Screens ready.** Every screen a story `renders-on` must be **`figma-readiness: ready`** on its
  `requirements/ia/screen-inventory.md` row. That field is the single readiness SSOT; it is set by the
  `design-canvas` readiness handshake (verified through the figma-console bridge), never inferred here.
- **Verticals resolved.** Each of every story's EXC, INT and DF dimensions must resolve on its own.
  The gate is on the analysis, not on a file of a given name; each edge resolves to the first of
  these that exists:

  | Edge | Resolves to |
  |---|---|
  | `[BR-NN]` | the business-rules register |
  | `[EXC-NN]` | an exception register, else the *Decision nodes & exception paths* table in the flow's `requirements/process-flows/<flow>.md` |
  | `moves-data(DF-NN)` | a data-flows register, else `requirements/ia/data-dictionary.md` (`FLD-` rows) plus `specs/architecture/data.md` |
  | `depends-on(INT-NN)` | an integration register, else a declared `INT: none` |

  Absence must be **declared**, as exactly one line `N/A — <reason>`, never merely missing: a silent
  gap reads as covered. The line stands alone in the story file and names its dimension (`INT: none`,
  `EXC: N/A — <reason>`). `snapshot-slice` counts it as resolving that dimension (`declared_na` in
  the JSON, `int: none (declared)` in the report). `unanalysed` lists each story's dimensions that
  have neither an edge nor a declaration; `happy_path_only` is the stories that resolve none.
- **Reference integrity.** Run **`scripts/graph-gate`**.
  **Armed (stage 1) and failing → the slice is NOT ready**: a manifest must not be frozen over
  dangling references, FK↔wikilink drift, unknown tokens, or a superseded
  artefact cited without its successor. List each finding with its file and owning role. Stage 0 (advisory) → record
  the findings in the manifest's build-readiness audit as advisory blockers; they do not block the
  freeze yet.

## 4. Branch

**Not ready → report, do not write.** List precisely what blocks the slice and route each gap:

- Screens not `ready` → *"prep `SCR-NNN` in Figma, then run the `design-canvas` readiness handshake to
  mark it `ready`."* If the bridge is down, say so.
- Verticals unresolved → *"hand off `DS-NNN`'s EXC/INT/DF walk to Definition."*
- Graph-gate armed + failing → name each error finding (`file:line` from the gate output) and route it:
  a dangling `BR-/EXC-/INT-/DF-/SCR-/FLD-` reference or register drift → Definition (`/handoff`); a
  spec-side dangling reference or retired-still-cited → fix here in Design.

Stop here. A slice with any not-build-ready story does not get a manifest for those stories — flag the
gap, don't invent grounding. (This is expected early: with nothing built, Slice 0 will report its
spine screens as not yet `ready`.)

**Ready → cut + freeze.** Copy `harnesses/design/skills/design-canvas/templates/sprint-manifest.tpl.md`
→ `product-context/specs/SPRINT-<slice>.md` and fill it:

- **Frozen register versions** — pin `@vN`/date for BR / EXC / INT / DF / ARCHITECTURE
  **and the `figma-readiness` states** this closure froze. Frozen means frozen: later edits read as
  drift.
- **Selected leaf specs** — the per-screen `SPEC-<area>-<n>` files this sprint builds.
- **Transitive closure** — one row per pulled story with the edges it dragged in.
- **Build-readiness audit** — per story: EXC/INT/DF resolved (edge or declared N/A) + all screens
  `ready` → build-ready yes/NO.
- **Build order** — run **`scripts/plan-tasks <slice> --markdown`** and paste the output into the
  `## Build order` section: library tasks first, screens in walking-skeleton order, `∥` rows safe to
  parallelise. The human may reorder before freezing — the frozen section is then the decision of
  record. It stores **no status**; `plan-tasks --status` derives the live board from codebase
  evidence.
- **Revision log** — add the `v1` row (date · driver "initial freeze" · approver).
- **Excluded** — later-slice patches/stories left out on purpose (pull architecture patches *by slice*).

Leave `status: draft`. **A human freezes it** (`draft → frozen`); the agent never self-ratifies.

## 5. Commit

Commit to the product-context repo (`git -C product-context ...`) referencing `SPRINT-<slice>`.

## 6. Revising a frozen sprint (mid-sprint scope change)

Never edit a frozen manifest in place, and never hand-append to it — re-walk instead:

1. **Triage: this slice, or the next?** Work that can wait goes into `release-slices.md` under the
   next slice — no revision at all, and the freeze stays meaningful. Recommend a routing; the human
   decides.
2. **Land the upstream change first.** Requirements are Definition's (`/handoff` if the change starts
   there). Amend or author the affected leaf specs here: an amended spec drops to `status: draft` and
   is **re-approved by a human**; a descoped spec is **retired, never deleted**.
3. **Re-run steps 2–3 in full** — re-walk the closure with `scripts/snapshot-slice`, re-apply the
   readiness gate and `scripts/graph-gate`. The revision earns its freeze the same way the original
   did; a change that fails the gate blocks the revision, not the report.
4. **Re-seed the build order** (`plan-tasks <slice> --markdown`), bump `version:` in the frontmatter,
   and add the Revision log row (date · driver · approver). The change set is **not** written into
   the manifest — `scripts/plan-tasks <slice> --delta` derives it on demand, naming **added**,
   **removed**, and **invalidated** tasks (built against wording that has since changed).
5. `status: draft` → **a human re-freezes**. Commit referencing `SPRINT-<slice>`; Develop picks up
   the delta from `plan-tasks --delta` / `--status`.

> **Path A (now):** gate + report + write the manifest. **Path B (later, not yet):** when a slice is
> ready but its leaf specs are missing, offer to auto-draft the thin Figma-referencing specs via
> `design-canvas` before freezing — each still human-approved. Until B ships, missing leaf specs are
> reported as a gap, not generated.

$ARGUMENTS
