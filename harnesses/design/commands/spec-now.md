---
description: Snapshot the next release slice into a frozen SPRINT manifest — if it is ready to build
argument-hint: [optional slice id, e.g. 0 — defaults to the next unfrozen slice]
allowed-tools: Read, Grep, Glob, Write, Edit, Bash(git -C:*), Bash(scripts/snapshot-slice:*), Bash(scripts/graph-gate:*)
---

Assess whether the next release slice is ready for implementation and, if it is, write its frozen
sprint snapshot. This is a **readiness gate first, a writer second** — it never fabricates a manifest
over screens or verticals that aren't ready. Method SSOT: `harnesses/design/process/13-canvas.md`
(*The sprint snapshot*).

## 1. Determine the slice

- If `$ARGUMENTS` names a slice, use it. Otherwise the target is the
  **lowest slice in `product-context/requirements/stories/release-slices.md` that has no *frozen* `SPRINT-<slice>.md`**
  in `product-context/specs/` (a manifest with `status: frozen`). A `draft` snapshot means the slice
  is mid-assessment — resume it, don't start a new one.
- Read the slice's stories from `release-slices.md`.

## 2. Walk the closure (deterministic, not hand-picked)

For each in-slice story file under `requirements/stories/`, walk its foreign keys to their transitive
closure — `[BR-NN]`/`[EXC-NN]` on AC, `depends-on(INT-NN)`, `moves-data(DF-NN)`, `renders-on(SCR-NNN)`,
`depends-on(DS-NNN)`. Run **`scripts/snapshot-slice <slice> --json`** — the deterministic walker (+
coverage audit); hand-walk only if the tool is unavailable. This selection is a graph walk — if you
hand-picked, you produced an inventory, not a manifest.

## 3. Readiness gate — three checks

- **Screens ready.** Every screen a story `renders-on` must be **`figma-readiness: ready`** on its
  `requirements/ia/screen-inventory.md` row. That field is the single readiness SSOT; it is set by the
  `design-canvas` readiness handshake (verified through the figma-console bridge), never inferred here.
- **Verticals resolved.** Every story's EXC / INT / DF analysis must resolve — a register row, an inline
  process-flow exception table, data-dictionary coverage, or a declared `INT: none` (a first-class
  resolution). Absence must be **declared**, not merely missing.
- **Reference integrity.** Run **`scripts/graph-gate`**.
  **Armed (stage 1) and failing → the slice is NOT ready**: a manifest must not be frozen over
  dangling references, FK↔wikilink drift, or retired
  artefacts still cited — list each finding with its file and owning role. Stage 0 (advisory) → record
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
- **Build-readiness audit** — per story: EXC/INT/DF resolved + all screens `ready` → build-ready yes/NO.
- **Excluded** — later-slice patches/stories left out on purpose (pull architecture patches *by slice*).

Leave `status: draft`. **A human freezes it** (`draft → frozen`); the agent never self-ratifies.

## 5. Commit

Commit to the product-context repo (`git -C product-context ...`) referencing `SPRINT-<slice>`.

> **Path A (now):** gate + report + write the manifest. **Path B (later, not yet):** when a slice is
> ready but its leaf specs are missing, offer to auto-draft the thin Figma-referencing specs via
> `design-canvas` before freezing — each still human-approved. Until B ships, missing leaf specs are
> reported as a gap, not generated.

$ARGUMENTS
