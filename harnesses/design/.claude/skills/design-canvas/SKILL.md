---
name: design-canvas
description: >
  The critical synthesis mode that turns upstream design artefacts into a per-screen SPEC — the
  contract that drives the Develop loop. Aggregates IA, stories, interaction, visual, content, and
  accessibility into one self-contained, spec-shaped document per screen. First of the four
  sequential Develop-loop modes (canvas → wireframe → screen-compose → prototype). Creates specs
  into product-context/specs/. Also owns the per-slice sprint manifest — a frozen transitive closure
  over the requirement FK graph — and carries the offline-write policy (unconditional→queue /
  refusable→block) into specs. Triggers on: "canvas brief", "screen brief", "design to canvas",
  "translate to UI", "build screen", "compose screen", "prepare for figma", "screen spec", "spec
  this screen", "aggregate design", "synthesis", "sprint spec", "sprint manifest", "snapshot the
  slice", "freeze the slice", "release slice closure", "build-ready", "offline write", "queue or
  block offline", or when ready to turn design decisions into an executable contract. Hard
  dependencies — needs IA, interaction, visual, and content artefacts.
---

# Design-to-Spec Synthesis — the bridge to Develop

> **The canvas brief *is* the spec.** In this workspace the per-screen canvas brief is authored as a
> **spec** at `product-context/specs/SPEC-<area>-<n>.md`, following the shipped scaffold
> `templates/spec.tpl.md`, carrying a stable `SPEC-` id, and citing its upstream requirement(s). The
> source toolchain's rule — "the
> canvas brief is the single source of truth for intent" — maps exactly onto the workspace rule:
> **the spec is the source of truth, not the code.** The brief's frame inventory, traceability
> block, and section body are preserved *inside* the spec (see the shape below).

> **Write-scope.** Writes only to `product-context/specs/`. `requirements/` and `research/` are
> read-only. **A human approves a new/changed spec before it becomes a contract** — this mode drafts
> and critiques; it does not ratify.

## Quick reference

- **Purpose:** aggregate all upstream artefacts into a per-screen spec.
- **Inputs (hard):** screen inventory, interaction model, content terminology. **(soft / non-blocking):** Foundation style guidance + Figma (the visual truth), personas, stories, business rules, states, a11y, validation.
- **Output:** `product-context/specs/SPEC-<area>-<n>.md` — one self-contained spec per screen, states/frames as sections.
- **Hard rules:** HARD BLOCK if a hard dependency is missing. The spec must be self-contained, cite its upstream requirement(s), and carry frame inventory + traceability + acceptance criteria. One spec per screen.
- **Common mistake:** linking to upstream artefacts instead of pulling the relevant information into the spec — the spec must stand alone.

## Position in the Develop loop

```
Spec (canvas brief) ◄──sync──► Figma Screens ◄──sync──► Prototype
        ▲                                                    │
        └────────────────── sync ─────────────────────────────┘
```

The spec is authoritative for **intent**. Figma and the prototype align to it. The loop is
bidirectional — improvements found during execution flow back into the spec (with approval).

## Dependency check — HARD REQUIREMENTS

Unlike other design modes, this one **blocks** if these are missing:

| Required artefact | Provides | Path (read-only) |
|---|---|---|
| Screen inventory | screen list, story-to-screen mapping | `requirements/ia/screen-inventory.md` |
| Interaction model | states, behaviours, patterns | `product-context/design/interaction/interaction-model.md` |
| Content terminology | labels, microcopy | `product-context/design/content/terminology.md` |

**Style is not a hard dependency** — visual truth is **Figma**, token values are **code**
(`product-codebase/src/design-system/`); the spec cites `design/foundation-library/FOUNDATION.md` +
the Figma frame + token names. Non-blocking: if thin, note the gap and proceed.

Soft dependencies (used if available, warned if missing): personas + archetypes (`research/`);
story map + business-rules register + process flows (`requirements/`); state inventory, behavioural
spec, error strategy (`design/interaction/`); microcopy (`design/content/`); ARIA application,
keyboard-nav plan, contrast audit (`design/accessibility/`); review checklist (`design/research/`).

**Reverse-derive escape hatch (design-ahead).** This hard block assumes **greenfield**. When a
validated prototype or built Figma frames already realise these screens (see the screen inventory's
*Figma realisation & reconciliation* table), the interaction / content / accessibility deps may be
**reverse-derived from the realised design** rather than blocking — the craft artefacts become a
synthesis *output* of this pass. (**Style/visual is not reverse-derived as prose** — it is
Figma-sourced and non-blocking, per *Style is not a hard dependency* above.) Honour the inventory's
**variance log** (inherit the corrected intent, not the prototype's raw mistakes). The block stays HARD
for true greenfield, where there is no realised design to derive from.

## Step 0 — ground, traceability & staleness

0. **Traceability is the law here.** The spec must cite its upstream **requirement(s)** in the
   `## Upstream` block. If you cannot trace the screen to a requirement, **flag the gap — do not
   invent one.** Ungrounded specs are epistemic debt.
1. **Staleness sweep.** Run `scripts/sync-status`. A spec aggregates *all* upstream — a change in any
   of IA, interaction, visual, content, a11y, stories, or flows can affect it. Report the delta
   (additive / corrective / structural) and ask: re-process the affected sections, or proceed?
2. **Backward-propagation check.** For any spec being created/updated, verify every story id in the
   traceability block exists in the story map with a matching definition. If not, classify the gap
   with the depth-of-reach matrix (below) and present options before proceeding.

## Workflow

### Step 1 — assign the spec id & select screen(s)

From `screen-inventory.md`, pick the screen(s) to spec. Assign a stable `SPEC-<area>-<n>` id (area =
the functional area, e.g. `MNP`). Copy the co-located scaffold `templates/spec.tpl.md` →
`product-context/specs/SPEC-<area>-<n>.md` as the starting shape. **One spec per screen** —
states/frames are sections within the file.

### Step 2 — compose the spec

Fill the template, pulling from all upstream artefacts. The spec body keeps the brief's structure:

```markdown
---
spec_id: SPEC-<area>-<n>
title: <Screen Name>
status: draft
owner: <name/role>
---

# SPEC-<area>-<n> — <Screen Name>

## Upstream (traceability — required)
- **Requirement(s):** `requirements/<area>/<file>.md` — <what it asks for>
- **Research:** `research/<topic>/<file>.md` — <the evidence>

## Context
- **What this screen does / the user outcome it serves** — from screen-inventory purpose
- **Primary persona / serving archetype** — from IA + user models
- **Entry / exit points** — from IA

## Frame inventory
| # | Frame | Figma node | Description |
|---|-------|-----------|-------------|
| 1.1 | <Screen — State A> | <node if known> | <what this frame shows> |
| 1.2 | <Screen — State B> | | |

## Traceability
### Stories served  (validated against the story map)
| Story | Description | Business rules | Interaction spec |
|-------|-------------|---------------|-----------------|
| DS-NNN | <from story map> | BR-NN | <interaction spec file> |
### Process-flow coverage
| Flow step | Business rule | What this screen implements |
### Interaction specs referenced  (matched via the `Host:` header)
| Spec file | Component | Stories |

## Behaviour
- **Layout & content hierarchy** (primary / secondary / tertiary / actions) — from IA
- **Components needed** (category, exists?, variants) — from interaction model + IA
- **States** (frame, condition, what is shown, user action) — from state inventory
- **Content specification** (element → label/text → source) — from terminology + microcopy
- **Visual specification** (density, key tokens, special treatments) — from visual language
- **Accessibility specification** (tab order, ARIA landmarks, key patterns, SR flow) — from a11y
- **Behavioural specifications** (given/when/then for key interactions) — from behavioural-spec

## Out of scope
<What this spec deliberately does not cover.>

## Acceptance criteria
> Each objectively checkable (a reviewer or test can say pass/fail).
> **AC tag vocabulary (shared with Definition).** Story-origin bullets carried from the story map
> stay **untagged**. Downstream synthesis **appends** an origin tag to each bullet it adds or
> enriches: `[BR-NN]` (business rule) and `[NOTIF-NNN]` (notification) come from Definition;
> `[STATE]`, `[BEHAVIOR]`, `[A11Y]`, `[SPEC]` (gap surfaced during spec synthesis), and `[CANVAS]`
> (decision captured during a canvas-first sketch) are appended here in Design. Tags are
> in-line references resolved by reading the owning file — never copies of its text.
- [ ] <criterion aggregated from stories + validation checklist>
- [ ] <state coverage criterion> `[STATE]`
- [ ] <accessibility criterion> `[A11Y]`

## Notes for implementation
<Breakpoint notes; pointers to product-codebase/ modules; edge cases.>
```

Write to `product-context/specs/SPEC-<area>-<n>.md`. Because it follows `templates/spec.tpl.md`, the
spec is **self-contained** — a reader builds the screen from it alone. Pull information in; don't just
link. The scaffold carries every hard gate as a fillable slot (traceability, offline-write
classification, AC-tag vocabulary, `status: draft`) — an empty `[GATE]` slot means not build-ready.

### Step 3 — cross-reference check

After writing, verify: every story id in traceability exists in the story map; every story assigned
to this screen in `screen-inventory.md` appears (no orphans); every business rule those stories cite
is listed; every interaction spec whose `Host:` header names this screen is listed; every component
is existing or flagged "needs creation"; every content string comes from `design/content/`; every
state matches `design/interaction/state-inventory.md`. Warn if a story has no interaction-spec
coverage (acceptable for simple browse screens). Then run `scripts/sync-traceability` to validate the
`research → requirement → spec → code` chain bidirectionally.

## Create — provenance & sync hash

Stamp a provenance header (and a sync hash for the Develop loop):

```
<!-- artifact: product-context/specs/SPEC-<area>-<n>.md | mode: design-canvas | updated: <DATE> | evidence: screen-inventory.md@vN, interaction-model.md@vN, visual-language.md@vN, terminology.md@vN -->
<!-- sync-hash: <hash> -->
```

Create parent dirs on first write. Never write outside `product-context/specs/**`. **A human gates
approval** — leave `status: draft` until then.

## Canvas-first backward propagation

Canvas-first is a **first-class workflow**, not an exception. When a designer sketches with a client
in real time — exploring a concept before the full upstream chain exists — move fast on canvas and
back-propagate after: the spec captures the decisions, and backward propagation retroactively grounds
them. The goal is not to block the sketch but to keep it from becoming invisible to the chain.

When the traceability block can't be filled without fabricating story ids, that is the trigger.
Classify with the **depth-of-reach matrix** and land the change at the right plane:

| Gap type | Depth of reach | Action — lands at |
|---|---|---|
| Realised design exists, craft docs don't | design (craft) + spec | **Reverse-derive** — synthesise interaction/visual/content from the realised design (screen-inventory realisation table + variance log), then the spec. In-scope; not a block. |
| AC gap only — behaviour exists in story map | spec only | **Auto** — add the acceptance criterion to the spec; no new story id |
| Missing story — behaviour not story-mapped | requirements + spec | **Flag to Definition** — propose a new `DS-NNN`; Definition owns the write; designer approves |
| Missing journey stage — behaviour not in journey | requirements (journey) + spec | **Flag to Definition** — propose a stage addition; designer approves |
| New persona behaviour / entry path | research (user models) + requirements + spec | **Flag to Discovery + Definition** — modifies validated user-model findings; designer approves |
| New persona entirely | **HARD BLOCK** | Discovery must run first; designer unblocks after discovery |

The AC-gap and reverse-derive cases are in-scope writes (the spec; and the craft artefacts under
`design/` — both Design's write-scope). Everything deeper is a hand-off across the role boundary —
propose it; the owning role writes it. Propagation stops when every spec story id exists in the story
map and `scripts/sync-traceability` returns 0 errors / 0 warnings.

## Develop-loop sync

When re-entering a spec after Figma or prototype work, detect incoming changes (Figma divergence, or
the prototype's drift log) and apply the **asymmetric** rule — Spec→Figma auto-syncs trivial changes;
Figma→Spec always requires designer approval:

| Incoming change | Behaviour |
|---|---|
| Content/label | **Auto-sync** — update the content specification |
| State add/remove | **Auto-sync** — update the states section |
| Visual tweak | note the delta in the visual section |
| Structural (new component, reordered layout) | **Flag drift** — designer approves, spec updated first, then propagate |
| Interaction discovery (new flow / confirmation step) | **Flag drift** — logged, designer approves, spec updated |
| AC gap found during synthesis | add the acceptance criterion to the spec; note the expanded coverage |

Composition logs at `product-context/design/figma/composition-logs/` (from `figma-screen-compose`)
are the canonical evidence of Figma execution against a spec. When composition surfaces a spec
contradiction, the proposal is written as a **commented-out block at the end of the spec** — never
auto-applied. Update the sync hash after every resolution.

## The sprint snapshot — manifest selects, per-screen specs are leaves

There are two spec granularities and they reconcile cleanly:

- a **per-screen spec** is the **leaf** (this mode's default output);
- a **sprint spec is a frozen transitive closure** over the requirement foreign-key graph, cut from a
  **release slice** — a **manifest** that *selects and freezes* the leaf specs. `design-screen-compose`
  already works one **sprint** at a time (one Figma file per sprint, pages per requirement area), so
  the manifest is the spec-plane object that unit consumes.

**Producing the closure.** Start from the co-located scaffold `templates/sprint-manifest.tpl.md` →
`product-context/specs/SPRINT-<slice>.md`. `scripts/snapshot-slice` (forthcoming) will walk the
closure automatically; until it lands, fill the scaffold **by hand** via these steps:

1. Start from the **release slice** (`requirements/stories/release-slices.md`).
2. Walk each story file's foreign keys to their transitive closure — `[BR-NN]`/`[EXC-NN]` on
   acceptance criteria, `depends-on(INT-NN)`, `moves-data(DF-NN)`, `renders-on(SCR-NNN)`,
   `depends-on(DS-NNN)`. Each FK resolves to its owning analysis — a **dedicated register where one
   exists**, else the **inline carrier** (`[EXC]` → the process-flow *Decision nodes & exception paths*
   table; `moves-data(DF)` → data-dictionary `FLD-` rows + `ARCHITECTURE.md`), else an explicit
   **`INT: none`** where there is no external edge. The gate is on the analysis, not a file of a given name.
3. **Freeze** the set and record the **register versions** it closed over (a later register edit then
   reads as drift against the snapshot, not a silent mid-sprint change).
4. **Pull architecture patches by slice** — a fix gated to a *later* slice is left out (e.g. an
   `auto`-mode idempotency patch only DS-014/Slice-1 needs is absent from a Slice-0 snapshot).
5. **Audit coverage:** any pulled story whose EXC / INT / DF analysis cannot be **resolved** —
   register row, inline exception table, data-dictionary coverage, or a declared `INT: none` — is
   flagged **not build-ready**. Absence must be declared, not merely missing. The manifest is a
   readiness gate, not just an inventory.

## Offline-write policy — a spec principle carried into every spec

Classify every **mutating operation** a spec sanctions, and record the class in the spec:

| Class | Test | Offline behaviour |
|---|---|---|
| **Unconditional** | No server state can *newly refuse* it (a report always counts, at most a no-op) | **Queue** locally; replay on reconnect; celebrate optimistically |
| **Refusable** | A balance / token / availability flag can decline it, and that state can change offline | **Block** — require connectivity; a deferred check risks a stale decision surfacing later as a confusing reversal |

**Idempotency of any side-effecting write is required regardless of block vs queue** — an online
timeout-then-retry can double-apply either class. Prefer a **natural status-gate** where the state
machine already has one (`if status = 'confirmed' then return`); else a **client-supplied idempotency
key**. Name the class in the spec; keep the mechanics (retry, key, lock) in the exception register /
architecture patch, not in the story AC. Where the class needs a schema/RPC change, write it as an
`ARCHITECTURE.md` patch for approval (Design owns `specs/`, so this is in-scope but gated).

## ClawVault overlay

Specs are the densest stable-ID aggregation site — they cite `DS-NNN`, `BR-NN`, `PER-NNN`, screens,
`NOTIF-NNN`, `RF-NNN`, component ids. Per the ClawVault convention, every id keeps its plain form
(the foreign key for `scripts/sync-traceability`) and gains an adjacent `[[wikilink]]` (the edge
`scripts/clawvault-index` walks): traceability tables get a `Link` column; narrative + AC bullets
carry `[BR-14] [[BR-14]]`, `served by PER-03 [[PER-03]]`; optional frontmatter `see_also:` uses
wikilinks only. A spec is a first-class graph node — "where does PER-03 appear?" returns every spec
that cites it.

## Output checklist

- [ ] `product-context/specs/SPEC-<area>-<n>.md` — one complete spec per screen, following `templates/spec.tpl.md`
- [ ] Upstream block cites the requirement(s) and research the spec derives from
- [ ] Frame inventory lists all frames to visualize
- [ ] Traceability block maps stories, business rules, flow steps, interaction specs
- [ ] Acceptance criteria are objectively checkable
- [ ] All cross-references verified; `scripts/sync-traceability` returns clean
- [ ] Spec is self-contained — buildable from the document alone; `status: draft` pending human approval
- [ ] Every mutating operation classified unconditional (queue) / refusable (block); idempotency mechanism named (status-gate or client key)
- [ ] (Sprint manifest only) closure frozen from a release slice, register/artefact versions recorded, later-slice fixes excluded, and any story whose EXC/INT/DF analysis cannot be resolved (register / inline / declared `INT: none`) flagged not build-ready

## Rules

- **Hard dependencies are non-negotiable for greenfield.** No spec without screen inventory, interaction, visual, and content artefacts — it would be guesswork. **Exception (design-ahead):** when realised design (validated prototype / built Figma frames) exists, the craft hard-deps may be reverse-derived from it — honouring the variance log — rather than blocking; the craft artefacts are then a synthesis output of the canvas pass.
- The spec is the **single source of truth** for Figma execution. If it says "Save changes", Figma uses "Save changes".
- **One spec per screen.** States/frames are sections, named `SPEC-<area>-<n>.md`.
- **Frame inventory and traceability are mandatory.** No spec without them.
- **Cite upstream — never invent it.** Untraceable screen → flag the gap, classify with the depth-of-reach matrix.
- Specs are self-contained — pull information in, don't link out.
- When upstream artefacts conflict, flag and resolve before proceeding to Figma.
- Components flagged "needs creation" are built via `figma-component` before the screen is assembled.
- **A human approves the spec.** Drafts stay `status: draft`; the agent never self-ratifies a contract.
- **A sprint spec is a frozen closure, not a hand-picked list.** Cut it from a release slice by
  walking story FKs to their transitive closure; freeze the register/artefact versions; leave
  later-slice fixes out; flag any pulled story whose EXC/INT/DF analysis cannot be resolved (register
  row, inline exception table, data-dictionary, or a declared `INT: none`) as **not build-ready** —
  absence declared, not merely missing.
- **Classify every mutating operation for offline** — unconditional → queue, refusable → block —
  and record it in the spec. Idempotency of side-effecting writes is required regardless (status-gate
  else client key). Name the class; keep mechanics in the register/patch, not the story AC.
