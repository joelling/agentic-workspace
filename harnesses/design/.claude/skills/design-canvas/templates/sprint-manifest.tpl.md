<!-- artifact: product-context/specs/SPRINT-<slice>.md | mode: design-canvas | updated: [DATE] | evidence: release-slices.md@vN, story files@vN, business-rules-register.md@vN, exception-register.md@vN, integration-register.md@vN, data-flows.md@vN, ARCHITECTURE.md@vN -->

<!--
  ┌─ HOW TO USE THIS TEMPLATE ────────────────────────────────────────────────┐
  │ A sprint manifest is a FROZEN transitive closure over the requirement       │
  │ foreign-key graph, cut from ONE release slice. It is NOT a hand-picked list.│
  │ It SELECTS + FREEZES the per-screen leaf specs a sprint builds, and it is a  │
  │ READINESS GATE: a pulled story lacking EXC/INT/DF analysis is flagged        │
  │ not build-ready.                                                            │
  │                                                                            │
  │ Tooling: scripts/snapshot-slice (forthcoming) walks the closure. Until it   │
  │ lands, produce it BY HAND per the procedure in design-canvas / 13-canvas.   │
  │ Copy this to  product-context/specs/SPRINT-<slice>.md .                     │
  └────────────────────────────────────────────────────────────────────────────┘
-->

---
manifest_id: SPRINT-<slice>
slice: [release slice id, e.g. 0 — the walking skeleton]
status: draft            # [GATE] draft → frozen only when a HUMAN approves the closure.
frozen_at: [DATE the register versions below were closed over]
---

# SPRINT-<slice> — [Slice name, e.g. Walking skeleton]

## Slice

- **Source:** `requirements/stories/release-slices.md` — [which slice, and its intent]
- **Proves / delivers:** [the end-to-end capability this slice ships]

## Frozen register versions

<!-- [GATE] Record the version of every register this closure walked. FROZEN MEANS FROZEN: a later
     edit to any of these then reads as DRIFT against this snapshot, not a silent mid-sprint change. -->

| Register | Path | Version frozen |
|----------|------|----------------|
| Business rules | `requirements/process-flows/business-rules-register.md` | @vN |
| Exceptions | `requirements/process-flows/exception-register.md` | @vN |
| Integrations | `requirements/ia/integration-register.md` | @vN |
| Data flows | `requirements/ia/data-flows.md` | @vN |
| Architecture | `specs/ARCHITECTURE.md` | @vN |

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

<!-- [GATE] The manifest is a readiness gate, not just an inventory. A pulled story whose file lacks
     EXC / INT / DF analysis (its per-flow vertical is not walked) is NOT build-ready. -->

| Story | EXC analysed | INT analysed | DF analysed | Build-ready |
|-------|:---:|:---:|:---:|:---:|
| DS-NNN | ✓ / ✗ | ✓ / ✗ | ✓ / ✗ | **yes / NO — reason** |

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
  • Any story flagged NOT build-ready blocks that story from the sprint until its vertical is walked
    (a hand-off to Definition to complete the EXC/INT/DF analysis).
  • status: draft → frozen only on human approval. design-screen-compose consumes the frozen manifest
    as its per-sprint unit of work (one Figma file per sprint, pages per requirement area).
-->
