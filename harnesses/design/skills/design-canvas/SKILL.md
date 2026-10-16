---
name: design-canvas
description: >
  The synthesis mode that turns requirements + realised design into a thin, Figma-referencing
  per-screen SPEC: the contract that drives the Develop loop (behaviour, states, accessibility,
  offline-write, acceptance criteria; the visual points to a Figma frame, never transcribed). Also
  maintains the figma-readiness index (verify a screen in Figma via the bridge, set figma-readiness
  on its screen-inventory row) and owns the per-slice sprint manifest, a frozen transitive closure
  over the requirement FK graph. Figma-first (a human designs the frame) and AI-compose
  (design-screen-compose) are peer paths; this mode never blocks on which was used. Creates specs
  into product-context/specs/; carries the offline-write policy (unconditional→queue /
  refusable→block). Triggers on: "canvas brief", "screen brief", "screen spec", "spec this screen",
  "prepare for figma", "sprint spec", "sprint manifest", "snapshot the slice", "freeze the slice",
  "release slice closure", "build-ready", "screen readiness", "mark screen ready", "figma-readiness",
  "offline write", "queue or block offline", or when turning design decisions into an executable
  contract. Dependencies are soft; only the upstream requirement citation is required.
---

# Design-to-spec synthesis

> **A canvas brief is a spec.** It is the per-screen contract this mode produces, and it covers the
> contract rather than the pixels. The spec is authored at
> `product-context/specs/SPEC-<area>-<n>.md` from the shipped scaffold `templates/spec.tpl.md`. It
> carries a stable `SPEC-` id, and it cites its upstream requirement(s).
>
> The spec is the source of truth for intent: behaviour, acceptance criteria, accessibility, and the
> offline class. It is not the source of truth for how the screen looks. Figma is, referenced by a
> canonical frame name plus file id and resolved live via the figma-console MCP. The traceability
> block and the behavioural body live inside the spec; the visual is a pointer.

> **Write-scope.** This mode writes only to `product-context/specs/`. `requirements/` and
> `research/` are read-only. A human approves a new or changed spec before it becomes a contract.
> This mode drafts and critiques; it does not ratify.

## Quick reference

- **Purpose.** Two jobs. First, index screen readiness by setting `figma-readiness` on
  `screen-inventory.md`. Second, author the thin, Figma-referencing per-screen spec.
- **Inputs.** One is hard: the upstream requirement(s) the spec serves. The rest are
  **noted-if-thin**, meaning they enrich the spec and their thinness is recorded rather than
  blocking. Those are the interaction model, content terminology, Foundation guidance and Figma for
  visual truth, personas, stories, business rules, states, accessibility, and validation.
- **Output.** `product-context/specs/SPEC-<area>-<n>.md`, one spec per screen, with the visual
  referenced to Figma. Also the `figma-readiness` field, and the `SPRINT-<slice>` manifest.
- **Hard rules.** Cite upstream; never invent it. The visual is a Figma pointer, never transcribed
  prose. The contract is self-contained. One spec per screen. A human approves.
- **Common mistake.** Transcribing layout or visual prose into the spec. Figma owns the pixels; the
  spec points to the frame and keeps only what Figma cannot hold.

## Position in the Develop loop

```
Spec (canvas brief) ◄──sync──► Figma Screens ◄──sync──► Prototype
        ▲                                                    │
        └────────────────── sync ─────────────────────────────┘
```

The spec is authoritative for intent. Figma and the prototype align to it. The loop is bidirectional:
improvements found during execution flow back into the spec, with approval.

## Two paths to a ready screen

A screen becomes real in Figma by either path, and neither displaces the other. The designer
chooses per screen and may switch mid-flow. The principle is **workflow flexibility**: automate,
or pause and hand-craft, per screen.

| Path | Who builds the Figma frame | This mode's job |
|---|---|---|
| **Figma-first** (human designs) | a designer, directly in Figma | index readiness (handshake below); reverse-derive the contract from the realised design |
| **AI-compose** (`design-screen-compose`) | the system, placing published components per the spec | author the spec first, then compose |

Both feed the same spec and the same readiness index. This mode does not block on which path you took.

## The readiness handshake (job 1)

A designer may say a screen is ready, or you may need to confirm one for a snapshot. Either way,
verify and record it without transcribing the Figma content.

1. **Connect.** Bring up the figma-console bridge with `figma-connect`. If it is down, prompt the
   designer to open the Desktop Bridge rather than guessing.
2. **Verify.** Resolve the screen's canonical frame name, which `screen-inventory.md` owns, to a live
   node through the bridge, and confirm that node exists. Persist the frame name and the file id,
   never a raw node id. Node ids are session-scoped and go stale.
3. **Record.** Set the screen's `figma-readiness` field on its `screen-inventory.md` row, with the
   date. The values run `not-started` → `placeholder` → `partial` → `ready`.

`figma-readiness` is the single readiness SSOT. It retires the old *Figma realisation* table, and it
is what `/spec-now` gates on: only `ready` passes.

That field and the Figma pointer beside it are **shared-write**, which means this mode may set them
even though the row otherwise belongs to Definition. The catalogue, `Stories served`, and prototype
status stay Definition's. Composition logs are evidence, never a readiness source.

## Soft dependencies

The one non-negotiable input is the requirement(s) a spec serves. Cite upstream; never invent it.
Everything else enriches the spec and is noted-if-thin.

| Input | Provides | Path |
|---|---|---|
| Screen inventory | screen list, story mapping, canonical names, `figma-readiness` (shared-write) | `requirements/ia/screen-inventory.md` |
| Interaction model | states, behaviours | `product-context/design/interaction/interaction-model.md` (read-only) |
| Content terminology | labels, microcopy | `product-context/design/content/terminology.md` (read-only) |

The visual is Figma's, never a dependency. The spec's pointer resolves to the frame, and token values
live in code.

Soft dependencies are used if available and warned about if missing:

- personas and archetypes, in `research/`
- story map, business-rules register and process flows, in `requirements/`
- state inventory, behavioural spec and error strategy, in `design/interaction/`
- microcopy, in `design/content/`
- ARIA, keyboard navigation and contrast, in `design/accessibility/`
- review checklist, in `design/research/`

Figma-first is the common case, and it calls for reverse-deriving rather than blocking. When built
Figma frames already realise the screens (`figma-readiness: ready`), the interaction, content and
accessibility contract is **reverse-derived** from the realised design. Reverse-deriving means
synthesising the contract out of the design that already stands, so it is an output of this pass
rather than a precondition for it.

Honour the screen inventory's **variance log**, which records where the realised design varies from
the original intent. Inherit the corrected intent rather than the raw mistakes. A real gap is only a screen
that is genuinely un-realised *and* un-prototyped and has a thin input. Flag that one; do not
fabricate it.

## Step 0: ground, traceability & staleness

0. **Traceability.** The spec must cite its upstream requirement(s) in the
   `## Upstream` block. If you cannot trace the screen to a requirement, flag the gap rather than
   inventing one. An ungrounded spec is **epistemic debt**: a decision the whole team relies on that
   nobody can trace back to a reason.
1. **Staleness sweep.** Run `scripts/sync-status`. A spec draws on upstream, so a change in
   interaction, content, accessibility, stories or flows can affect it. The visual lives in Figma,
   not here. Report the delta, classified as additive, corrective or structural, then ask whether to
   re-process the affected sections or to proceed.
2. **Backward-propagation check.** For any spec being created or updated, verify that every story id
   in the traceability block exists in the story map with a matching definition. Where one does not,
   classify the gap with the depth-of-reach matrix below, and present options before proceeding.

## Workflow

### Step 1: assign the spec id & select screen(s)

From `screen-inventory.md`, pick the screen or screens to spec. Assign a stable `SPEC-<area>-<n>` id,
where the area is the functional area, for example `MNP`. Copy the co-located scaffold
`templates/spec.tpl.md` to `product-context/specs/SPEC-<area>-<n>.md` as the starting shape. One spec
per screen: states and frames are sections within the file.

### Step 2: compose the spec

Fill the template. Pull the contract content in, and point at Figma for the visual. The body:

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

## Upstream (traceability, required)
- **Requirement(s):** `requirements/<area>/<file>.md` — <what it asks for>
- **Research:** `research/<topic>/<file>.md` — <the evidence>

## Context
- **What this screen does / the user outcome it serves** — from screen-inventory purpose
- **Primary persona / serving archetype** — from IA + user models
- **Entry / exit points** — from IA

## Figma reference
- **Frame:** `<SCR-NNN · descriptor>` — file `<figma_file>` · readiness: `<figma-readiness>`
- Resolve by name via the figma-console MCP; open the Desktop Bridge if not connected. Visual SSOT —
  do not re-describe layout/visual here. Frame name follows `SCR-NNN · <descriptor>` (+ trailing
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

Write to `product-context/specs/SPEC-<area>-<n>.md`. The spec is self-contained for the contract. A
reader builds behaviour, acceptance criteria and accessibility from it alone, then opens the
referenced Figma frame for the pixels. Pull the contract in; point at Figma for the visual.

The scaffold carries every hard gate as a fillable slot: traceability, Figma reference, offline-write
classification, AC-tag vocabulary, and `status: draft`. An empty `[GATE]` slot means the spec is not
build-ready.

### Step 3: cross-reference check

After writing, verify each of the following.

- Every story id in the traceability block exists in the story map.
- Every story assigned to this screen in `screen-inventory.md` appears, so there are no orphans.
- Every business rule those stories cite is listed.
- Every interaction spec whose `Host:` header names this screen is listed.
- Every component either exists already or is flagged "needs creation".
- Every content string comes from `design/content/`.
- Every state matches `design/interaction/state-inventory.md`.
- The `## Figma reference` resolves to a live frame through the figma-console bridge, and its frame
  name matches the screen-inventory row.

Warn if a story has no interaction-spec coverage. That is acceptable for simple browse screens. Then
run `scripts/sync-traceability` to validate the `research → requirement → spec → code` chain
bidirectionally.

## Create: provenance & sync hash

Stamp a provenance header, plus a sync hash for the Develop loop:

```
<!-- artifact: product-context/specs/SPEC-<area>-<n>.md | mode: design-canvas | updated: <DATE> | evidence: screen-inventory.md@vN (canonical frame + figma-readiness), interaction-model.md@vN, terminology.md@vN -->
<!-- sync-hash: <hash> -->
```

Create parent directories on first write. Never write outside `product-context/specs/**`. A human
gates approval, so leave `status: draft` until then.

## Canvas-first backward propagation

Canvas-first is a first-class workflow rather than an exception. **Canvas-first** means a designer
sketches with a client in real time, exploring a concept before the full upstream chain exists. Move
fast on canvas and back-propagate afterwards. The spec captures the decisions, and backward
propagation retroactively grounds them, keeping the sketch visible to the chain without blocking it.

The trigger is a traceability block that cannot be filled without fabricating story ids. Classify the
gap with the **depth-of-reach matrix** below, which sets out how far back through the chain each kind
of gap reaches, and land the change at the right plane.

| Gap type | Depth of reach | Action (lands at) |
|---|---|---|
| Realised design exists, craft docs don't | design (craft) + spec | **Reverse-derive**: synthesise interaction/content/accessibility from the realised design (`figma-readiness: ready` + the variance log), then the spec. In-scope; not a block. |
| AC gap only (behaviour exists in story map) | spec only | **Auto**: add the acceptance criterion to the spec; no new story id |
| Missing story (behaviour not story-mapped) | requirements + spec | **Flag to Definition**: propose a new `DS-NNN`; Definition owns the write; designer approves |
| Missing journey stage (behaviour not in journey) | requirements (journey) + spec | **Flag to Definition**: propose a stage addition; designer approves |
| New persona behaviour / entry path | research (user models) + requirements + spec | **Flag to Discovery + Definition**: modifies validated user-model findings; designer approves |
| New persona entirely | **HARD BLOCK** | Discovery must run first; designer unblocks after discovery |

The AC-gap and reverse-derive cases are in-scope writes: the spec itself, and the craft artefacts
under `design/`. Both sit in Design's write-scope. Everything deeper is a hand-off across the role
boundary, so propose it and let the owning role write it. Propagation stops when every spec story id
exists in the story map and `scripts/sync-traceability` returns 0 errors and 0 warnings.

## Cross-role handoffs

A "flag to Definition" in the matrix is an `action` handoff, filed with `scripts/handoff file`.
File one whenever the spec, or the canvas behind it, needs a requirement entry the registers lack: a
field (`FLD-`), an exception (`EXC-`), a business rule (`BR-`), a screen (`SCR-`), a notification
(`NOTIF-`), or a state a register must name, such as a lifecycle state in `data-flows.md`. An
interaction state is Design's own, so it goes to `design-interaction` instead.

1. **File at the moment of finding,** before you continue the spec. A gap noted for later is a gap
   the session ends without filing.
2. **Cite the ID the gap hangs off** with `--ref`: the `SCR-NNN` or `DS-NNN` it surfaced on, or the
   register entry that is incomplete. That ID routes the ticket to Definition.
3. **Include the interim design choice** in `--what`: what the spec assumes until Definition
   answers. Write the same assumption into the spec as an open note with the handoff id, so
   Definition confirms or overturns one stated choice instead of reconstructing the context.
4. **Replace the note when the ticket closes.** The close record names the new ID; cite it as a
   foreign key in place of the note.

The test is the base deciding rule in `harnesses/base/process/01-handoff.md`: file when the other
role's existing work is now wrong or lacks something it must add. Do not file when the graph would
surface the change anyway, such as a dangling reference `scripts/graph-gate` already reports.

## Develop-loop sync

When re-entering a spec after Figma or prototype work, detect incoming changes. Those arrive as Figma
divergence, or through the prototype's drift log. Then apply the asymmetric rule: Spec→Figma
auto-syncs trivial changes, and Figma→Spec always requires designer approval.

| Incoming change | Behaviour |
|---|---|
| Content/label | **Auto-sync**: update the content specification |
| State add/remove | **Auto-sync**: update the states section |
| Visual tweak | no spec change: the visual lives in Figma; the pointer is unchanged |
| Structural (new component, reordered layout) | **Flag drift**: designer approves, spec updated first, then propagate |
| Interaction discovery (new flow / confirmation step) | **Flag drift**: logged, designer approves, spec updated |
| AC gap found during synthesis | add the acceptance criterion to the spec; note the expanded coverage |

Composition logs at `product-context/design/figma/composition-logs/`, written by
`figma-screen-compose`, are the canonical evidence of AI-compose execution. They are not a readiness
source; readiness is the `figma-readiness` field. When composition surfaces a spec contradiction, the
proposal is written as a commented-out block at the end of the spec, never auto-applied. Update the
sync hash after every resolution.

## The sprint snapshot

There are two spec granularities and they reconcile cleanly.

- A **per-screen spec** is the **leaf**, the lower of the two granularities. It is this mode's
  default output.
- A **sprint spec** is a **frozen transitive closure** over the requirement foreign-key graph, cut
  from a release slice. Transitive closure means following every foreign key outward until the
  set is complete. Freezing means recording that set, so a later edit reads as drift against it. The
  sprint spec is therefore a **manifest** that selects and freezes the leaf specs.
  `design-screen-compose` already works one sprint at a time, with one Figma file per sprint and
  pages per requirement area, so the manifest is the spec-plane object that unit consumes.

**Producing the closure.** `/spec-now` produces this snapshot. Start from the co-located scaffold
`templates/sprint-manifest.tpl.md` and write to `product-context/specs/SPRINT-<slice>.md`.
`scripts/snapshot-slice` walks the closure deterministically; fill the scaffold by hand only when
the tool is unavailable, using these steps.

1. Start from the release slice, at `requirements/stories/release-slices.md`.
2. Walk each story file's foreign keys out to their transitive closure. The keys are `[BR-NN]` and
   `[EXC-NN]` on acceptance criteria, plus `depends-on(INT-NN)`, `moves-data(DF-NN)`,
   `renders-on(SCR-NNN)` and `depends-on(DS-NNN)`.

   Each foreign key resolves to its owning analysis, in this order of preference. First, a dedicated
   register where one exists. Second, the **inline carrier**, meaning the artefact that holds the same
   analysis without being a register of its own. `[EXC]` resolves to the process-flow *Decision nodes
   & exception paths* table. `moves-data(DF)` resolves to data-dictionary `FLD-` rows plus
   `architecture/data.md`. Third, an explicit `INT: none` where there is no external edge. The gate is
   on the analysis rather than on a file of a given name.
3. **Freeze** the set, and record the register versions it closed over. A later register edit then
   reads as drift against the snapshot rather than as a silent mid-sprint change.
4. **Pull architecture patches by slice.** A fix gated to a *later* slice is left out. For example, an
   `auto`-mode idempotency patch that only DS-014 in Slice-1 needs is absent from a Slice-0 snapshot.
5. **Audit coverage.** Flag a pulled story as not build-ready when either of two things holds.
   Its EXC, INT or DF analysis cannot be resolved, where resolving it means finding a register row, an
   inline exception table, data-dictionary coverage, or a declared `INT: none`. Or a screen it renders
   on is not `figma-readiness: ready`. Absence must be declared rather than merely missing. The
   manifest is a readiness gate.
6. **Seed the build order.** Run `scripts/plan-tasks <slice> --markdown` and paste the output into
   the manifest's `## Build order` section: library tasks first, then screens in walking-skeleton
   order, with parallel-safe rows marked. The human may reorder before freezing; the frozen section
   is then the decision of record. It stores no status; `plan-tasks --status` derives the live
   board from codebase evidence. Add the Revision log row for this freeze.

**Revising a frozen sprint.** A frozen manifest is never edited in place and never hand-extended.
A mid-sprint change is triaged first (this slice, or the next?), landed upstream in role (amended
leaf specs drop to `status: draft` and are re-approved; descoped specs are retired), then the
closure is re-walked and re-gated exactly as at the first freeze. Bump `version:`, keep the
`SPRINT-<slice>` id, add the Revision log row, and let a human re-freeze. The change set is never
stored: `plan-tasks --delta` derives it, naming added, removed and invalidated tasks. The method
SSOT is `process/13-canvas.md`, under *Revising a frozen sprint*.

## Offline-write policy

Classify every mutating operation a spec sanctions, and record the class in the spec:

| Class | Test | Offline behaviour |
|---|---|---|
| **Unconditional** | No server state can *newly refuse* it (a report always counts, at most a no-op) | **Queue** locally; replay on reconnect; celebrate optimistically |
| **Refusable** | A balance / token / availability flag can decline it, and that state can change offline | **Block**: require connectivity; a deferred check risks a stale decision surfacing later as a confusing reversal |

Idempotency of any side-effecting write is required whether the operation blocks or queues. An online
timeout followed by a retry can double-apply either class. Prefer a **natural status-gate**, meaning
one the state machine already has, such as `if status = 'confirmed' then return`. Where the state
machine has none, use a **client-supplied idempotency key**.

Name the class in the spec. Keep the mechanics, which are retry, key and lock, in the exception
register or the architecture patch rather than in the story acceptance criteria. Where the class needs
a schema or RPC change, write it as a patch to the owning concern file: `architecture/data.md` for the
schema, and `architecture/runtime.md` for the operation's contract. Submit that patch for approval.
Design owns `specs/`, so the edit is in-scope but gated.

## ClawVault overlay

Specs are the densest site of stable-ID aggregation. They cite `DS-NNN`, `BR-NN`, `PER-NNN`, screens,
`NOTIF-NNN`, `RF-NNN` and component ids. Per the ClawVault convention, every id keeps its plain form,
which is the foreign key for `scripts/sync-traceability`, and gains an adjacent `[[wikilink]]`, which
is the edge `scripts/clawvault-index` walks.

In practice, traceability tables get a `Link` column. Narrative and acceptance-criteria bullets carry
`[BR-14] [[BR-14]]` and `served by PER-03 [[PER-03]]`. Optional frontmatter `see_also:` uses wikilinks
only. A spec is a first-class graph node, so "where does PER-03 appear?" returns every spec that cites
it.

## Output checklist

- [ ] `product-context/specs/SPEC-<area>-<n>.md`: one spec per screen, following `templates/spec.tpl.md`
- [ ] Upstream block cites the requirement(s) and research the spec derives from
- [ ] `## Figma reference` present: canonical frame name + file id; resolves to a live frame via the bridge
- [ ] Frame inventory lists the states (pointer table, no visual prose)
- [ ] Traceability block maps stories, business rules, flow steps, interaction specs
- [ ] Acceptance criteria are objectively checkable
- [ ] All cross-references verified; `scripts/sync-traceability` returns clean
- [ ] Spec is self-contained for the contract (visual referenced to Figma); `status: draft` pending human approval
- [ ] Every mutating operation classified unconditional (queue) / refusable (block); idempotency mechanism named (status-gate or client key)
- [ ] Every missing register entry found while writing the spec has an `action` handoff to Definition, and an open note in the spec carrying its id and the interim design choice
- [ ] (Sprint manifest only) closure frozen from a release slice, register/artefact versions + `figma-readiness` states recorded, later-slice fixes excluded, and any story whose EXC/INT/DF cannot be resolved or whose screens aren't `figma-readiness: ready` flagged not build-ready
- [ ] (Sprint manifest only) `## Build order` seeded by `plan-tasks --markdown` and approved with the freeze (no status stored); `version:` + Revision log row present; a revision re-walks, never an in-place edit

## Rules

- **Cite upstream; never invent it.** The requirement(s) a spec serves is the one non-negotiable
  input. Where a screen cannot be traced, flag the gap and classify it with the depth-of-reach matrix.
- **Figma owns the UI, and the spec references it.** Visual and layout are a Figma pointer, never
  transcribed prose. The pointer is a canonical frame name plus a file id, resolved through the
  bridge. Content strings cite `design/content/`, and Figma renders them.
- **Dependencies are soft rather than blocking.** Interaction, content and accessibility inputs
  enrich the spec and are noted-if-thin. When the screen is realised in Figma, they are
  reverse-derived rather than required first.
- **Figma-first and AI-compose are peer paths.** The designer chooses per screen, this mode never
  displaces `design-screen-compose`, and neither path is privileged.
- **`figma-readiness` is the single readiness SSOT.** The handshake sets it: verify via the bridge,
  and store the frame name plus file id, never a stale node id. It is shared-write on the
  `screen-inventory.md` row. Composition logs are evidence, never a readiness source.
- **The spec is self-contained for the contract.** It is not self-contained for the pixels; those
  live in Figma.
- **One spec per screen.** States and frames are sections, in a file named `SPEC-<area>-<n>.md`.
- **Frame inventory and traceability are mandatory.** There is no spec without them.
- When upstream artefacts conflict, flag and resolve before building.
- **A missing register entry is an `action` handoff to Definition, filed at the moment of finding.**
  Cite the `SCR`, `DS` or register ID it hangs off, and state the interim design choice.
- Components flagged "needs creation" are built via `figma-component` before the screen is assembled.
- **A human approves the spec.** Drafts stay `status: draft`, and the agent never self-ratifies a
  contract.
- **A sprint spec is a frozen closure.** It is not a hand-picked list. Cut it from a release slice by
  walking story FKs to their transitive closure, freeze the register and artefact versions, and leave
  later-slice fixes out. Flag as not build-ready any pulled story whose EXC, INT or DF analysis
  cannot be resolved against a register row, an inline exception table, the data dictionary, or a
  declared `INT: none`. Absence is declared rather than merely missing.
- **Classify every mutating operation for offline.** Unconditional → queue, refusable → block, and
  record the class in the spec. Idempotency of side-effecting writes is required either way, via a
  status-gate or else a client key. Name the class, and keep the mechanics in the register or patch
  rather than in the story AC.
