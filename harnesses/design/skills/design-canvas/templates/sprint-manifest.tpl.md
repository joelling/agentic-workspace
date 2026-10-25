<!-- artifact: product-context/specs/SPRINT-<slice>.md | mode: design-canvas | updated: [DATE] | evidence: release-slices.md@vN, story files@vN, business-rules-register.md@vN, exceptions (register or inline process-flow tables)@vN, integrations (register or INT:none)@vN, data-flows (register or data-dictionary)@vN, specs/architecture/**@vN.N each, screen-inventory.md figma-readiness@vN -->

<!--
  ┌─ HOW TO USE THIS TEMPLATE ────────────────────────────────────────────────┐
  │ A sprint manifest is a FROZEN one-hop closure over the requirement          │
  │ foreign-key graph, cut from ONE release slice. It is NOT a hand-picked list.│
  │ It SELECTS + FREEZES the per-screen leaf specs a sprint builds, and it is a  │
  │ READINESS GATE: a pulled story with ANY of EXC/INT/DF not RESOLVED           │
  │ (register row, inline flow exception table, data-dictionary, or a declared   │
  │ INT: none) is flagged not build-ready — absence must be DECLARED, not missing.│
  │                                                                            │
  │ Tooling: scripts/snapshot-slice walks the closure; scripts/plan-tasks       │
  │ compiles the ## Build order. Copy this to                                   │
  │   product-context/specs/SPRINT-<slice>.md .                                 │
  │                                                                            │
  │ REVISING A FROZEN SPRINT: never edit a frozen manifest in place, and never  │
  │ hand-append to it — a hand-extended closure is an inventory, and in-place   │
  │ edits erase the drift baseline. Amend upstream, RE-WALK, bump `version:`,   │
  │ add a Revision log row, and re-freeze (/spec-now, step 6). The change set   │
  │ is derived on demand: scripts/plan-tasks --delta.                           │
  └────────────────────────────────────────────────────────────────────────────┘
-->

---
manifest_id: SPRINT-<slice>
slice: [release slice id, e.g. 0 — the walking skeleton]
status: draft            # [GATE] draft → frozen only when a HUMAN approves the closure.
version: 1               # bumped on every re-freeze; the id stays SPRINT-<slice> (never reused)
frozen_at: [DATE the register versions below were closed over]
---

# SPRINT-<slice> — [Slice name, e.g. Walking skeleton]

## Slice

- **Source:** `requirements/stories/release-slices.md` — [which slice, and its intent]
- **Proves / delivers:** [the end-to-end capability this slice ships]

## Frozen register versions

<!-- [GATE] Record the version of every analysis this closure walked. Each edge resolves to a
     dedicated REGISTER where one exists, else the INLINE carrier that holds the analysis, else a
     declared N/A. FROZEN MEANS FROZEN: a later edit to any of these then reads as DRIFT against this
     snapshot, not a silent mid-sprint change. Use @vN if the artefact carries a version, else its
     provenance-header date. -->

| Analysis | Resolves to (register · else inline carrier · else declared N/A) | Version / date frozen |
|----------|-----------------------------------------------------------------|-----------------------|
| Business rules `[BR]` | `requirements/process-flows/business-rules-register.md` | @vN / date |
| Exceptions `[EXC]` | a dedicated exception register **where one exists**, else the inline *Decision nodes & exception paths* table in each `requirements/process-flows/<flow>.md` | @vN / date |
| Integrations `depends-on(INT)` | an integration register, else **`INT: none`** declared for this slice (no external edge) | @vN / date / N-A |
| Data flows `moves-data(DF)` | a data-flows register, else `requirements/ia/data-dictionary.md` (`FLD-`) + `specs/architecture/data.md` | @vN / date |
| Architecture | every `.md` under `specs/architecture/` — `INDEX.md` + stack · data · runtime · security · operations · quality, each pinned by its H1 `(vN.N)` | @vN.N each / date |
| Screen readiness `figma-readiness` | `requirements/ia/screen-inventory.md` — per-screen `figma-readiness` field (the readiness states this closure froze) | states @ date |

## Selected leaf specs

<!-- The per-screen SPEC-<area>-<n> files this sprint builds — the leaves this manifest selects. -->

| Leaf spec | Screen | Serves stories | Spec status |
|-----------|--------|----------------|-------------|
| SPEC-<area>-<n> [[SPEC-<area>-<n>]] | SCR-NNN | DS-NNN | draft / approved |

## Transitive closure

<!-- Walk each in-slice story file's foreign keys to their transitive closure, across the frozen
     registers. One row per pulled story; list the edges that pulled additional nodes in. -->

| Story | Link | Business rules `[BR]` | Exceptions `[EXC]` | Integrations `depends-on(INT)` | Data flows `moves-data(DF)` | Screens `renders-on(SCR)` | Story deps `depends-on(DS)` |
|-------|------|-----------------------|--------------------|--------------------------------|-----------------------------|---------------------------|-----------------------------|
| DS-NNN | [[DS-NNN]] | BR-NN | EXC-NN | INT-NN | DF-NN | SCR-NNN | DS-NNN |

## Build-readiness audit

<!-- [GATE] The manifest is a readiness gate, not just an inventory. A pulled story is NOT build-ready
     when either its EXC / INT / DF analysis cannot be RESOLVED — no register row, no inline exception
     table, no data-dictionary coverage, and no declared `INT: none` — OR a screen it `renders-on` is not
     `figma-readiness: ready` on its screen-inventory row. A ✓ names WHERE it resolved (reg / inline /
     dict / `none`) or that all screens are `ready`; absence must be DECLARED, not merely missing. -->

| Story | EXC resolved | INT resolved | DF resolved | Screens ready | Build-ready |
|-------|:---:|:---:|:---:|:---:|:---:|
| DS-NNN | ✓ reg\|inline · ✗ | ✓ reg\|`none` · ✗ | ✓ reg\|dict · ✗ | ✓ all `ready` · ✗ SCR-NNN | **yes / NO — reason** |

### Dependencies outside the slice

<!-- From snapshot-slice's `outside_slice_dependencies`. The human chose, per dependency, to pull it
     in (`--transitive`: it is then a row in the table above) or to keep the slice and record it
     here as an assumption. Delete this section when there are none. -->

| Story | Depends on | Decision |
|-------|-----------|----------|
| DS-NNN | DS-NNN | assumed built in Slice N · pulled in |

## Build order

<!-- [GATE] Seeded by  scripts/plan-tasks <slice> --markdown  from the frozen closure; a human
     may reorder before freezing — the frozen section is then the decision of record. It carries
     NO status (run  scripts/plan-tasks <slice> --status  for the live board and the frontier —
     evidence is derived from codebase commits and the parity ledger, never stored here). Task keys are
     stable and content-keyed: lib:<slug> · SPEC-<area>-<n>:screen · SPEC-<area>-<n>:AC-NN.
     AC text stays in the leaf spec — referenced by key, never copied. -->

[paste the plan-tasks --markdown output here, adjust, then freeze with the manifest]

## Revision log

<!-- One row per freeze. The row records the DECISION (what drove the revision, who approved);
     the change set is never stored — derive it:  scripts/plan-tasks <slice> --delta . -->

| Version | Date | Driver (what changed upstream) | Approved by |
|---------|------|--------------------------------|-------------|
| v1 | [DATE] | initial freeze | [name] |

## Excluded (left out on purpose)

<!-- Pull architecture patches BY SLICE. A fix gated to a LATER slice is left out — e.g. an
     auto-mode idempotency patch that only DS-014/Slice-1 needs is absent from a Slice-0 snapshot.
     Name what was excluded so the exclusion is auditable, not accidental. -->

| Excluded item | Belongs to slice | Why left out |
|---------------|------------------|--------------|
| [patch / story / register row] | [later slice] | [gated to a later slice — not in this closure] |

<!--
  ── AFTER WRITING ────────────────────────────────────────────────────────────
  • The closure is cut from a release slice by WALKING story FKs to their transitive closure —
    not hand-picked. If you hand-picked, you produced an inventory, not a manifest.
  • Freeze the register versions above; leave later-slice fixes out.
  • Any story flagged NOT build-ready blocks that story from the sprint until it clears: its EXC/INT/DF
    vertical is walked (a hand-off to Definition), AND every screen it renders on is
    `figma-readiness: ready` (prep it in Figma + run the design-canvas readiness handshake).
  • status: draft → frozen only on human approval. design-screen-compose consumes the frozen manifest
    as its per-sprint unit of work (one Figma file per sprint, pages per requirement area).
  • Mid-sprint requirement change → the REVISION protocol (/spec-now, step 6):
    triage (this slice or the next?), amend upstream first (amended leaf specs drop to draft and are
    re-approved; descoped specs are retired, never deleted), re-walk the closure, re-seed the build
    order, bump `version:`, add the Revision log row, human re-freezes. Then Develop works the delta:
    scripts/plan-tasks <slice> --delta names added / removed / invalidated tasks.
-->
