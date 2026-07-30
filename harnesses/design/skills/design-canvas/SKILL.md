---
name: design-canvas
description: >
  The synthesis mode that turns requirements + realised design into a thin, Figma-REFERENCING
  per-screen SPEC — the contract that drives the Develop loop (behaviour, states, accessibility,
  offline-write, acceptance criteria; the visual points to a Figma frame, never transcribed). Also
  maintains the figma-readiness index (verify a screen in Figma via the bridge, set figma-readiness
  on its screen-inventory row) and owns the per-slice sprint manifest — a frozen transitive closure
  over the requirement FK graph. Figma-first (a human designs the frame) and AI-compose
  (design-screen-compose) are peer paths; this mode never blocks on which was used. Creates specs
  into product-context/specs/; carries the offline-write policy (unconditional→queue /
  refusable→block). Triggers on: "canvas brief", "screen brief", "screen spec", "spec this screen",
  "prepare for figma", "sprint spec", "sprint manifest", "snapshot the slice", "freeze the slice",
  "release slice closure", "build-ready", "screen readiness", "mark screen ready", "figma-readiness",
  "offline write", "queue or block offline", or when turning design decisions into an executable
  contract. Dependencies are soft — only the upstream requirement citation is required.
---

# Design-to-Spec Synthesis — the bridge to Develop

> **The canvas brief *is* the spec — for the contract, not the pixels.** The per-screen spec is
> authored at `product-context/specs/SPEC-<area>-<n>.md` from the shipped scaffold
> `templates/spec.tpl.md`, carries a stable `SPEC-` id, and cites its upstream requirement(s). **The
> spec is the source of truth for intent** — behaviour, acceptance criteria, accessibility, the
> offline class. It is **not** the source of truth for how the screen looks: that is **Figma**,
> referenced by a canonical frame name + file id and resolved live via the figma-console MCP. The
> traceability block and behavioural body live *inside* the spec; the visual is a pointer.

> **Write-scope.** Writes only to `product-context/specs/`. `requirements/` and `research/` are
> read-only. **A human approves a new/changed spec before it becomes a contract** — this mode drafts
> and critiques; it does not ratify.

## Quick reference

- **Purpose:** two jobs — (1) index screen readiness (`figma-readiness` on `screen-inventory.md`); (2) author the thin, Figma-referencing per-screen spec.
- **Inputs (one hard):** the upstream **requirement(s)** it serves. **(soft / noted-if-thin):** interaction model, content terminology, Foundation guidance + Figma (visual truth), personas, stories, business rules, states, a11y, validation.
- **Output:** `product-context/specs/SPEC-<area>-<n>.md` — one spec per screen (visual referenced to Figma); the `figma-readiness` field; the `SPRINT-<slice>` manifest.
- **Hard rules:** cite upstream — never invent it; visual is a Figma pointer, never transcribed prose; contract self-contained; one spec per screen; a human approves.
- **Common mistake:** transcribing layout/visual prose into the spec — Figma owns the pixels; the spec points to the frame and keeps only what Figma can't hold.

## Position in the Develop loop

```
Spec (canvas brief) ◄──sync──► Figma Screens ◄──sync──► Prototype
        ▲                                                    │
        └────────────────── sync ─────────────────────────────┘
```

The spec is authoritative for **intent**. Figma and the prototype align to it. The loop is
bidirectional — improvements found during execution flow back into the spec (with approval).

## Two paths to a ready screen — neither displaces the other

A screen becomes real in Figma by either path; the designer chooses per screen and may switch mid-flow
(the principle is **workflow flexibility**):

| Path | Who builds the Figma frame | This mode's job |
|---|---|---|
| **Figma-first** (human designs) | a designer, directly in Figma | index readiness (handshake below); reverse-derive the contract from the realised design |
| **AI-compose** (`design-screen-compose`) | the system, placing published components per the spec | author the spec first, then compose |

Both feed the same spec and the same readiness index. This mode does **not** block on which path you took.

## The readiness handshake — job 1

When a designer says a screen is ready — or you need to confirm one for a snapshot — verify and record
it *without transcribing the Figma content*:

1. **Connect** the figma-console bridge (`figma-connect`). If it's down, **prompt the designer to open
   the Desktop Bridge** rather than guessing.
2. **Verify** — resolve the screen's canonical frame name (owned by `screen-inventory.md`) to a live
   node through the bridge; confirm it exists. Persist the **name + file id**, never a raw node id
   (node ids are session-scoped and go stale).
3. **Record** — set the screen's **`figma-readiness`** field on its `screen-inventory.md` row
   (`not-started` → `placeholder` → `partial` → `ready`) with the date. This is the **single readiness
   SSOT**; it retires the old *Figma realisation* table and is what `/spec-now` gates on (only `ready`
   passes). `figma-readiness` (+ the
   Figma pointer) is **shared-write** — the handshake may set it though the row is otherwise Definition's;
   the catalogue, `Stories served`, and prototype status stay Definition's. Composition logs are
   evidence, never a readiness source.

## Dependencies — soft, not a block

The one non-negotiable input is the **requirement(s)** a spec serves (cite upstream; never invent it).
Everything else enriches the spec and is noted-if-thin:

| Input | Provides | Path |
|---|---|---|
| Screen inventory | screen list, story mapping, canonical names, `figma-readiness` (shared-write) | `requirements/ia/screen-inventory.md` |
| Interaction model | states, behaviours | `product-context/design/interaction/interaction-model.md` (read-only) |
| Content terminology | labels, microcopy | `product-context/design/content/terminology.md` (read-only) |

**Visual is Figma's, never a dependency** — the spec's pointer resolves to the frame; token values live
in code. Soft dependencies (used if available, warned if missing): personas + archetypes (`research/`);
story map + business-rules register + process flows (`requirements/`); state inventory, behavioural spec,
error strategy (`design/interaction/`); microcopy (`design/content/`); ARIA, keyboard-nav, contrast
(`design/accessibility/`); review checklist (`design/research/`).

**Figma-first is the common case — reverse-derive, don't block.** When built Figma frames already
realise the screens (`figma-readiness: ready`), the interaction / content / accessibility contract is
**reverse-derived from the realised design** — a synthesis *output*, not a precondition. Honour the
screen inventory's **variance log** (inherit the corrected intent, not the raw mistakes). Only a
genuinely un-realised *and* un-prototyped screen with a thin input is a real gap — flag it, don't fabricate.

## Step 0 — ground, traceability & staleness

0. **Traceability is the law here.** The spec must cite its upstream **requirement(s)** in the
   `## Upstream` block. If you cannot trace the screen to a requirement, **flag the gap — do not
   invent one.** Ungrounded specs are epistemic debt.
1. **Staleness sweep.** Run `scripts/sync-status`. A spec draws on upstream — a change in interaction,
   content, a11y, stories, or flows can affect it (the visual lives in Figma, not here). Report the
   delta (additive / corrective / structural) and ask: re-process the affected sections, or proceed?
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

Fill the template: pull the **contract** content in; **point** at Figma for the visual. The body:

```markdown
---
spec_id: SPEC-<area>-<n>
title: <Screen Name>
status: draft
owner: <name/role>
figma_frame: <canonical frame name — matches the screen-inventory row>
figma_file: <Figma file id>
---

# SPEC-<area>-<n> — <Screen Name>

## Upstream (traceability — required)
- **Requirement(s):** `requirements/<area>/<file>.md` — <what it asks for>
- **Research:** `research/<topic>/<file>.md` — <the evidence>

## Context
- **What this screen does / the user outcome it serves** — from screen-inventory purpose
- **Primary persona / serving archetype** — from IA + user models
- **Entry / exit points** — from IA

## Figma reference
- **Frame:** `<SCR-NNN · descriptor>` — file `<figma_file>` · readiness: `<figma-readiness>`
- Resolve by name via the figma-console MCP; open the Desktop Bridge if not connected. Visual SSOT —
  do NOT re-describe layout/visual here. Frame name follows `SCR-NNN · <descriptor>` (+ trailing
  ` · <Breakpoint>` only when >1 breakpoint) — `process/15-screen-compose.md` › *Frame naming*.

## Frame inventory
| # | State | Condition (when shown) | Figma frame |
|---|-------|------------------------|-------------|
| 1.1 | <Default> | <entry / happy path> | <frame name> |
| 1.2 | <empty / loading / error> | <condition> | <frame name> |

## Traceability
### Stories served  (validated against the story map)
| Story | Description | Business rules | Interaction spec |
|-------|-------------|---------------|-----------------|
| DS-NNN | <from story map> | BR-NN | <interaction spec file> |
### Process-flow coverage
| Flow step | Business rule | What this screen implements |
### Interaction specs referenced  (matched via the `Host:` header)
| Spec file | Component | Stories |

## Behaviour & accessibility (the contract — what Figma can't hold)
- **States** (frame, condition, what changes, user action) — from state inventory
- **Components needed** (category, exists?, variants; flag "needs creation") — build-gate list
- **Content specification** (element → label/text → **`design/content/` source**) — cite, don't restate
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

Write to `product-context/specs/SPEC-<area>-<n>.md`. The spec is **self-contained for the contract** —
a reader builds behaviour/AC/a11y from it alone and opens the referenced Figma frame for the pixels.
Pull the contract in; point at Figma for the visual. The scaffold carries every hard gate as a fillable
slot (traceability, Figma reference, offline-write classification, AC-tag vocabulary, `status: draft`) —
an empty `[GATE]` slot means not build-ready.

### Step 3 — cross-reference check

After writing, verify: every story id in traceability exists in the story map; every story assigned
to this screen in `screen-inventory.md` appears (no orphans); every business rule those stories cite
is listed; every interaction spec whose `Host:` header names this screen is listed; every component
is existing or flagged "needs creation"; every content string comes from `design/content/`; every
state matches `design/interaction/state-inventory.md`; the `## Figma reference` resolves to a live
frame through the figma-console bridge (frame name matches the screen-inventory row). Warn if a story
has no interaction-spec coverage (acceptable for simple browse screens). Then run
`scripts/sync-traceability` to validate the
`research → requirement → spec → code` chain bidirectionally.

## Create — provenance & sync hash

Stamp a provenance header (and a sync hash for the Develop loop):

```
<!-- artifact: product-context/specs/SPEC-<area>-<n>.md | mode: design-canvas | updated: <DATE> | evidence: screen-inventory.md@vN (canonical frame + figma-readiness), interaction-model.md@vN, terminology.md@vN -->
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
| Realised design exists, craft docs don't | design (craft) + spec | **Reverse-derive** — synthesise interaction/content/accessibility from the realised design (`figma-readiness: ready` + the variance log), then the spec. In-scope; not a block. |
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
| Visual tweak | no spec change — the visual lives in Figma; the pointer is unchanged |
| Structural (new component, reordered layout) | **Flag drift** — designer approves, spec updated first, then propagate |
| Interaction discovery (new flow / confirmation step) | **Flag drift** — logged, designer approves, spec updated |
| AC gap found during synthesis | add the acceptance criterion to the spec; note the expanded coverage |

Composition logs at `product-context/design/figma/composition-logs/` (from `figma-screen-compose`)
are the canonical **evidence** of AI-compose execution — **not a readiness source** (readiness is the
`figma-readiness` field). When composition surfaces a spec contradiction, the proposal is written as a
**commented-out block at the end of the spec** — never auto-applied. Update the sync hash after every
resolution.

## The sprint snapshot — manifest selects, per-screen specs are leaves

There are two spec granularities and they reconcile cleanly:

- a **per-screen spec** is the **leaf** (this mode's default output);
- a **sprint spec is a frozen transitive closure** over the requirement foreign-key graph, cut from a
  **release slice** — a **manifest** that *selects and freezes* the leaf specs. `design-screen-compose`
  already works one **sprint** at a time (one Figma file per sprint, pages per requirement area), so
  the manifest is the spec-plane object that unit consumes.

**Producing the closure.** `/spec-now` produces this snapshot. Start from the co-located scaffold `templates/sprint-manifest.tpl.md` →
`product-context/specs/SPRINT-<slice>.md`. `scripts/snapshot-slice` (forthcoming) will walk the
closure automatically; until it lands, fill the scaffold **by hand** via these steps:

1. Start from the **release slice** (`requirements/stories/release-slices.md`).
2. Walk each story file's foreign keys to their transitive closure — `[BR-NN]`/`[EXC-NN]` on
   acceptance criteria, `depends-on(INT-NN)`, `moves-data(DF-NN)`, `renders-on(SCR-NNN)`,
   `depends-on(DS-NNN)`. Each FK resolves to its owning analysis — a **dedicated register where one
   exists**, else the **inline carrier** (`[EXC]` → the process-flow *Decision nodes & exception paths*
   table; `moves-data(DF)` → data-dictionary `FLD-` rows + `architecture/data.md`), else an explicit
   **`INT: none`** where there is no external edge. The gate is on the analysis, not a file of a given name.
3. **Freeze** the set and record the **register versions** it closed over (a later register edit then
   reads as drift against the snapshot, not a silent mid-sprint change).
4. **Pull architecture patches by slice** — a fix gated to a *later* slice is left out (e.g. an
   `auto`-mode idempotency patch only DS-014/Slice-1 needs is absent from a Slice-0 snapshot).
5. **Audit coverage:** a pulled story is flagged **not build-ready** when either its EXC / INT / DF
   analysis cannot be **resolved** — register row, inline exception table, data-dictionary coverage,
   or a declared `INT: none` — **or** a screen it renders on is not `figma-readiness: ready`. Absence
   must be declared, not merely missing. The manifest is a readiness gate, not just an inventory.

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
patch to the owning concern file — `architecture/data.md` for the schema, `architecture/runtime.md`
for the operation's contract — for approval (Design owns `specs/`, so this is in-scope but gated).

## ClawVault overlay

Specs are the densest stable-ID aggregation site — they cite `DS-NNN`, `BR-NN`, `PER-NNN`, screens,
`NOTIF-NNN`, `RF-NNN`, component ids. Per the ClawVault convention, every id keeps its plain form
(the foreign key for `scripts/sync-traceability`) and gains an adjacent `[[wikilink]]` (the edge
`scripts/clawvault-index` walks): traceability tables get a `Link` column; narrative + AC bullets
carry `[BR-14] [[BR-14]]`, `served by PER-03 [[PER-03]]`; optional frontmatter `see_also:` uses
wikilinks only. A spec is a first-class graph node — "where does PER-03 appear?" returns every spec
that cites it.

## Output checklist

- [ ] `product-context/specs/SPEC-<area>-<n>.md` — one spec per screen, following `templates/spec.tpl.md`
- [ ] Upstream block cites the requirement(s) and research the spec derives from
- [ ] `## Figma reference` present — canonical frame name + file id; resolves to a live frame via the bridge
- [ ] Frame inventory lists the states (pointer table, not visual prose)
- [ ] Traceability block maps stories, business rules, flow steps, interaction specs
- [ ] Acceptance criteria are objectively checkable
- [ ] All cross-references verified; `scripts/sync-traceability` returns clean
- [ ] Spec is self-contained **for the contract** (visual referenced to Figma); `status: draft` pending human approval
- [ ] Every mutating operation classified unconditional (queue) / refusable (block); idempotency mechanism named (status-gate or client key)
- [ ] (Sprint manifest only) closure frozen from a release slice, register/artefact versions + `figma-readiness` states recorded, later-slice fixes excluded, and any story whose EXC/INT/DF cannot be resolved or whose screens aren't `figma-readiness: ready` flagged not build-ready

## Rules

- **Cite upstream — never invent it.** The requirement(s) a spec serves is the one non-negotiable input; untraceable screen → flag the gap, classify with the depth-of-reach matrix.
- **Figma owns the UI; the spec references it.** Visual/layout is a Figma pointer (canonical frame name + file id, bridge-resolved), never transcribed prose. Content strings cite `design/content/` (Figma renders them).
- **Dependencies are soft, not a block.** Interaction / content / accessibility inputs enrich the spec and are noted-if-thin; when the screen is realised in Figma, they are reverse-derived, not required first.
- **Figma-first and AI-compose are peer paths** — the designer chooses per screen; this mode never displaces `design-screen-compose`, and neither path is privileged.
- **`figma-readiness` is the single readiness SSOT** — set by the handshake (verify via the bridge; store name + file id, never a stale node id), shared-write on the `screen-inventory.md` row. Composition logs are evidence, never a readiness source.
- **The spec is self-contained for the contract**, not the pixels.
- **One spec per screen.** States/frames are sections, named `SPEC-<area>-<n>.md`.
- **Frame inventory and traceability are mandatory.** No spec without them.
- When upstream artefacts conflict, flag and resolve before building.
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
