# Canvas → Spec

> **Design role** | Mode: `design-canvas` | Method SSOT — change it through `workflow-update`.

## Why this matters

Two jobs live here, both serving one house rule:
**`product-context` must not re-maintain a source of truth a richer tool already owns.** Figma owns
the UI; the spec owns the contract; the markdown *points*
at Figma and keeps only what Figma can't hold.

1. **Screen readiness** — record *which* screens are ready in Figma as a lightweight index, so the sprint
   snapshot (`/spec-now`) can gate on it. A pointer + a status, **not** a copy of the Figma content.
2. **The per-screen spec** — the contract that drives code: traceability, states, behaviour, accessibility,
   offline-write policy, acceptance criteria. Without it, someone must mentally aggregate the behavioural
   and traceability artefacts while building; the canvas does that aggregation once — for the **contract**,
   not the pixels. Visual truth is **referenced** (a Figma frame), never transcribed.

## The canvas brief *is* the spec

The per-screen spec is authored at `product-context/specs/SPEC-<area>-<n>.md` from the shipped scaffold
`design-canvas/templates/spec.tpl.md`, carries a stable `SPEC-` id, and cites its upstream requirement(s).
**The spec is the source of truth for intent** — behaviour, acceptance criteria, accessibility, the offline
class. It is **not** the source of truth for how the screen looks: that is **Figma**, referenced by a
canonical frame name + file id and resolved live via the figma-console MCP.
**A human approves the spec before it becomes a contract.**

## The mental model

You are not compiling a construction package a blind crew builds from — the building already stands in Figma
(by a designer's hand, or by `design-screen-compose`). You are writing its **contract and inspection sheet**:
what the screen must *do*, which stories it serves, how it behaves offline, what "done" means — plus a
**pointer** to the frame itself. The reader opens Figma for the pixels and reads the spec for everything
Figma cannot say.

## Two paths to a ready screen — neither displaces the other

A screen becomes real in Figma by either path; the designer chooses per screen and may switch mid-flow. The
principle is **workflow flexibility** — automate, or pause and hand-craft, as the work wants:

| Path | Who builds the Figma frame | This mode's job |
|---|---|---|
| **Figma-first** (human designs) | a designer, directly in Figma | index readiness (the handshake below); reverse-derive the contract from the realised design |
| **AI-compose** (`design-screen-compose`) | the system, placing published components per the spec | author the spec first, then compose |

Both feed the **same** spec and the **same** readiness index. This mode does **not** block on which path
you took, and neither path is the "real" one.

## The readiness handshake — job 1

When a designer says a screen is ready — or you need to confirm one for a snapshot — verify and record it
*without transcribing the Figma content*:

1. **Connect.** Confirm the figma-console bridge is live (`figma-connect`). If it isn't,
   **prompt the designer to open the Desktop Bridge** rather than guessing at readiness.
2. **Verify.** Resolve the screen's **canonical frame name** (owned by `screen-inventory.md`) to a live node
   through the bridge — confirm the frame exists. Persist the **name + file id**, never a raw node id (node
   ids are session-scoped and go stale).
3. **Record.** Set the screen's **`figma-readiness`** field on its `screen-inventory.md` row
   (`not-started` → `placeholder` → `partial` → `ready`) with the date. This field is the
   **single source of truth for screen readiness**: it retires the old hand-maintained *Figma
   realisation*
   table, and it is what `/spec-now` gates on (only `ready` passes).

`figma-readiness` and the Figma pointer are **shared-write** — the readiness handshake may set them even
though the row otherwise belongs to Definition; the catalogue, `Stories served`, and prototype status stay
Definition's. The AI-compose path writes composition logs (`design/figma/composition-logs/`); those are
**evidence and history, never a readiness source** — readiness is the `figma-readiness` field, whichever
path set it.

## Dependencies — soft, not a block

To write a spec's **contract** you need the requirement(s) it serves — that is the one non-negotiable (cite
upstream; never invent it). Everything else *enriches* the spec and is noted-if-thin, never a hard block:

| Input | Provides | Path |
|---|---|---|
| Screen inventory | screen list, story mapping, canonical names, `figma-readiness` (shared-write) | `requirements/ia/screen-inventory.md` |
| Interaction model | states, behaviours | `product-context/design/interaction/interaction-model.md` (read-only) |
| Content terminology | labels, microcopy | `product-context/design/content/terminology.md` (read-only) |

**Visual is Figma's, never a dependency.** The spec's visual pointer resolves to the frame; token values
live in code. If the frame or Foundation guidance is thin, note the gap and proceed.

**Figma-first is the common case — reverse-derive, don't block.** When built Figma frames already realise
the screens (`figma-readiness: ready`), the interaction / content / accessibility contract may be
**reverse-derived from the realised design** — a synthesis *output* of this pass, not a precondition. Honour
the screen inventory's **variance log** (inherit the *corrected* intent, e.g. V1–V10, never the raw
mistakes). Only when a screen is genuinely un-realised *and* un-prototyped does a thin interaction/content
input become a real gap — then flag it, don't fabricate it.

## Process

**0. Upstream sync + traceability.** The spec must cite its upstream **requirement(s)**. If the screen can't
be traced to a requirement, **flag the gap — do not invent one.** Run `scripts/sync-status` — a spec draws
on upstream, so any change can affect it; report the delta and re-process affected sections. Run the
backward-propagation check (below).

**1. Assign the spec id + select screens.** From `screen-inventory.md`, pick screen(s); assign a stable
`SPEC-<area>-<n>` id (area = functional area). Copy the co-located scaffold
`design-canvas/templates/spec.tpl.md` → `product-context/specs/SPEC-<area>-<n>.md`. One spec per screen.

**2. Compose the spec** — the **contract** content, pulled in; the **visual**, pointed at:

- **Upstream** — requirement(s) + research it derives from (required).
- **Context** — what the screen does / the user outcome; primary persona / serving archetype; entry/exit.
- **Figma reference** — the screen's canonical frame name + file id (from `screen-inventory.md`), resolved
  live via the figma-console MCP. This is the visual source of truth; the spec does not re-describe it.
- **Frame inventory** — numbered list of the states/frames to reason about (1.1, 1.2 …): each names the
  state and its condition and points to its Figma frame. It does **not** re-describe the pixels.
- **Traceability** — stories served (validated against the story map), process-flow coverage, interaction
  specs referenced (matched via `Host:`).
- **Behaviour** — the contract Figma can't hold: **states**, **accessibility**,
  **behavioural specs (given/when/then)**. Content strings **cite `design/content/`** (Figma renders
  them; content/ is their
  SSOT). Layout and visual are the Figma reference, not prose here.
- **Out of scope** — what this spec deliberately omits.
- **Acceptance criteria** — objectively checkable, aggregated from stories + validation checklist.
  Story-origin bullets stay untagged; bullets added or enriched here append an origin tag —
  `[BR-NN]`/`[NOTIF-NNN]` from Definition, `[STATE]`/`[BEHAVIOR]`/`[A11Y]`/`[SPEC]`/`[CANVAS]` from Design
  (one shared vocabulary; tags are in-line references, not copies of the owning file's text).
- **Notes for implementation** — breakpoints; `product-codebase/` pointers; edge cases.

**3. Cross-reference check.** Every story id exists in the story map; every assigned story appears (no
orphans); every cited business rule is listed; every interaction spec whose `Host:` names this screen is
listed; every content string comes from `design/content/`; every state matches the inventory; the
**Figma reference resolves to a live frame** through the bridge. Then run
`scripts/sync-traceability` to validate the
`research → requirement → spec → code` chain bidirectionally.

## Canvas-first backward propagation

Canvas-first is a **first-class workflow**, not an exception. When sketching with a client in real time —
exploring before the full chain exists — move fast on canvas and back-propagate after: the spec captures the
decisions; backward propagation retroactively grounds them. The goal isn't to block the sketch but to keep
it from becoming invisible.

When the traceability block can't be filled without fabricating story ids, classify with the
**depth-of-reach matrix** and land the change at the right plane:

| Gap type | Depth of reach | Action — lands at |
|---|---|---|
| Realised design exists, craft docs don't | design (craft) + spec | **Reverse-derive** — synthesise interaction/content/accessibility from the realised design (`figma-readiness: ready` + the variance log), then the spec. In-scope; not a block. |
| AC gap only — behaviour in story map | spec only | **Auto** — add the acceptance criterion to the spec; no new story id |
| Missing story — not story-mapped | requirements + spec | **Flag to Definition** — propose `DS-NNN`; Definition writes; designer approves |
| Missing journey stage | requirements (journey) + spec | **Flag to Definition** — propose a stage; designer approves |
| New persona behaviour / entry path | research + requirements + spec | **Flag to Discovery + Definition** — modifies validated findings; designer approves |
| New persona entirely | **HARD BLOCK** | Discovery must run first |

The AC-gap and reverse-derive cases are in-scope writes (the spec; and the craft artefacts under `design/` —
both Design's write-scope). Everything deeper is a hand-off across the role boundary — propose it; the owning
role writes it. Propagation stops when every spec story id exists in the story map and
`scripts/sync-traceability` returns 0 errors / 0 warnings.

## Cross-role handoffs

A flag in the matrix above is an `action` handoff, filed with `scripts/handoff file`. The test for
whether to file is the base deciding rule
([`base/process/01-handoff.md`](../../base/process/01-handoff.md)): file when the other role's
existing work is now wrong or lacks something it must add, and stay quiet when the graph would surface
the change anyway.

**Design → Definition (`action`).** File when a spec, or the canvas behind it, needs a requirement
entry the registers lack. That means a field (`FLD-`), an exception (`EXC-`), a business rule
(`BR-`), a screen (`SCR-`), a notification (`NOTIF-`), or a state a register must name, such as a
lifecycle state in `data-flows.md`. An interaction state is Design's own and goes to
`design-interaction` instead.

- **File at the moment of finding,** before you continue the spec. A gap noted for later is a gap the
  session ends without filing.
- **Cite the ID the gap hangs off** with `--ref`: the `SCR-NNN` or `DS-NNN` it surfaced on, or the
  register entry that is incomplete. That ID is what routes the ticket to Definition.
- **Include the interim design choice** in `--what`: what the spec assumes until Definition answers.
  The spec carries the same assumption as an open note, so Definition can confirm or overturn one
  stated choice instead of reconstructing the context.

Record the handoff id beside the open note in the spec. When Definition closes the ticket, replace the
note with the real foreign key.

## Develop-loop sync

The spec is one of three nodes in the Develop loop (Spec ↔ Figma ↔ Prototype) and is authoritative for
**intent**. The loop is bidirectional but **asymmetric** — Spec→Figma auto-syncs trivial changes;
Figma→Spec always requires designer approval:

| Incoming change | Behaviour |
|---|---|
| Content/label | **Auto-sync** — update the content reference (strings live in `design/content/`) |
| State add/remove | **Auto-sync** — update states section |
| Visual tweak | no spec change — the visual lives in Figma; the pointer is unchanged |
| Structural (new component, reorder) | **Flag drift** — designer approves, spec updated first, then propagate |
| Interaction discovery | **Flag drift** — logged, designer approves, spec updated |

Composition logs at `product-context/design/figma/composition-logs/` are the canonical **evidence** of
AI-compose execution against a spec — **not a readiness source** (readiness is the `figma-readiness` field).
Proposals from composition are written as **commented-out blocks at the end of the spec** — never
auto-applied. Each spec carries a `<!-- sync-hash: … -->`, updated after every resolution.

## The sprint snapshot — two spec granularities, reconciled

A per-screen spec is the leaf. A **sprint spec is a frozen transitive closure** over the requirement
foreign-key graph, cut from a **release slice**. The two are not rivals — the sprint spec is a **manifest**
that *selects and freezes*; the per-screen specs are its **leaves**. `design-screen-compose` already treats
the **sprint** (not the screen) as its unit of work — one Figma file per sprint, pages per requirement area —
so the manifest is the spec-plane object that unit needs. **`/spec-now` produces this snapshot.**

**How the closure is produced.** From a release slice (`requirements/stories/release-slices.md`), walk the
story files' foreign keys — `[BR-NN]`/`[EXC-NN]` on acceptance criteria, `depends-on(INT-NN)`,
`moves-data(DF-NN)`, `renders-on(SCR-NNN)`, `depends-on(DS-NNN)` — to their transitive closure across the
analysis that carries each edge (see *Resolving a register FK* below), then **freeze** that set. The walk is
tooled by `scripts/snapshot-slice` (run `scripts/snapshot-slice <slice> --json` — deterministic; assemble by
hand only if the tool is unavailable). A fix gated to a *later* slice is left out: the closure pulls
architecture patches **by slice**, so a Slice-0 snapshot never drags in a Slice-1 fix (e.g. an `auto`-mode
idempotency patch that only DS-014 needs).

**Resolving a register FK.** The gate is on the **analysis**, not on a file of a particular name. Each edge
resolves to its owning analysis in priority order: a **dedicated register where one exists**, else the
**inline carrier** that holds the same analysis, else an **explicit `N/A` declaration**. Concretely:

| Edge | Resolves to (in priority order) |
|---|---|
| `[BR-NN]` business rule | the business-rules register (canonical for this method) |
| `[EXC-NN]` exception | a dedicated exception register **where one exists**, else the inline *Decision nodes & exception paths* table in each `requirements/process-flows/<flow>.md` (exceptions are often **flow-local** — co-located with the decision node they guard is at least as traceable as a decontextualised register) |
| `moves-data(DF-NN)` data flow | a data-flows register, else `requirements/ia/data-dictionary.md` (`FLD-` rows) + `specs/architecture/data.md` |
| `depends-on(INT-NN)` integration | an integration register, else an explicit **`INT: none`** where the product has no external edge for this slice |

`INT: none` is a **first-class recorded resolution**, not a missing file — a local-first product with a
single backend legitimately has near-zero integration edges. The point is that the absence is *declared*,
not silently omitted.

**The closure also audits coverage.** A story pulled into the slice is **not build-ready** when either its
EXC / INT / DF analysis **cannot be resolved** — no register row, no inline exception table, no
data-dictionary coverage, and no explicit `INT: none` — **or** a screen it `renders-on` is not
`figma-readiness: ready`. The manifest is a readiness gate as well as an inventory. Absence must be
**declared**, as exactly one line of the form `N/A — <reason>`, never merely *missing*: a silent gap
reads as "covered" when it is not, and a declaration longer than a line is ceremony. The line names its
dimension (`INT: none`, `EXC: N/A — <reason>`, `DF: N/A — <reason>`) and stands alone in the story file;
`graph-compile` captures it as the story's `declared_na` attribute and `snapshot-slice` counts it as
resolving that dimension, so the tool and this gate agree. Frozen means
frozen: the manifest records the
register/artefact versions **and the `figma-readiness` states** it closed over, so a later edit shows as
drift against the snapshot rather than silently changing a sprint mid-flight.

**Reference integrity gates the freeze.** Before any manifest is cut, run `scripts/graph-gate` — the staged
strictness switch over `graph-compile --check`. **Stage 1 armed** (≥ 100 notes, or `AW_GRAPH_STRICT=1`):
error-severity findings in `requirements/` / `specs/` — dangling references, FK↔wikilink drift, retired
artefacts still cited — **refuse the freeze**; a slice must not be ratified over a broken chain. List each
finding with its file and route it to the owning role. **Stage 0** (below the threshold): the same findings
are recorded in the manifest's build-readiness audit as advisory blockers — visible, not blocking. This is
the growth ladder's first ratchet ([`ARCHITECTURE.md`](../../../ARCHITECTURE.md) §6) arriving exactly where
the ladder said it would: at the freeze gate, where artefacts become canonical.

## The build order

The manifest freezes *what* a sprint builds. The **build order** is the manifest's other half: the
sequence the sprint builds it in. It lives in the manifest's `## Build order` section.

`scripts/plan-tasks <slice> --markdown` compiles it from the frozen closure: library tasks first
(every component a leaf spec flags "needs creation"), then screens in walking-skeleton order,
derived from the story `depends-on` edges projected onto screens through `renders-on`. A `∥` mark
on a screen row means it depends on no screen above it, so a contiguous `∥` run may be built in
parallel. The human may reorder the seeded table before freezing. The frozen section is then the
decision of record, which is why it is committed at all: the *default* order is derivable, but the
*approved* order is a decision.

A **task key** is the stable name of one unit of build work: `lib:<slug>` for a library component,
`SPEC-<area>-<n>:screen` for a screen build, `SPEC-<area>-<n>:AC-NN` for one acceptance
criterion's red→green slice. Keys are content-keyed, never sequential, so a re-walk cannot
renumber them. AC text stays in the leaf spec; the build order references keys and never copies
the wording.

**The build order stores no status.** Progress is derived, never recorded in the manifest:
`plan-tasks <slice> --status` reads codebase evidence — commits referencing a task key, and the
parity ledger — and prints the live board. The verdict is advisory; the gate remains the test
suite and human PR review. Storing checkboxes in the manifest would create a second copy of a
truth git already owns, and Develop cannot write `product-context` anyway. Deriving status is what
keeps the plan inside Design's write-scope without ever needing Develop to touch it.

## Revising a frozen sprint

Mid-sprint change is normal; editing a frozen manifest in place is not. An in-place edit erases
the drift baseline, and a hand-appended story set is a hand-picked inventory, which the closure
rule already forbids. The revision protocol keeps "frozen means frozen" true across change:

1. **Triage first: this slice, or the next?** Work that can wait is recorded in
   `release-slices.md` under the next slice, and no revision happens. Only work the current
   sprint genuinely needs earns one.
2. **Land the change upstream, in role.** Definition amends requirements. Design amends or
   authors the affected leaf specs: an amended spec drops back to `status: draft` and is
   re-approved by a human before the re-freeze pins it; a descoped spec is retired, never
   deleted.
3. **Re-walk, re-gate.** The revision runs the same closure walk, readiness gate and
   `graph-gate` check as the original freeze. It earns ratification the same way.
4. **Bump `version:`, keep the ID.** The manifest stays `SPRINT-<slice>`, because IDs are never
   reused; the version field and a Revision log row (date, driver, approver) record the
   decision. The *change set* is never stored — `plan-tasks <slice> --delta` derives it from git
   history on demand.
5. **A human re-freezes**, exactly as at v1.

The delta names three kinds of work. **Added** tasks are new. **Removed** tasks are descope, and
carry a cleanup obligation in code. **Invalidated** tasks were built, but their acceptance
criterion's wording has changed since, so the existing test now proves the old contract; they are
re-verified, not trusted. Invalidated work is the class the delta exists to surface: without it, a
mid-sprint change silently leaves green tests testing yesterday's spec.

## Offline-write policy — a spec principle Design carries

Every **mutating operation** a spec sanctions is classified for offline behaviour, and the choice is
recorded in the spec (and, where it needs a schema/RPC, flagged as an architecture patch for approval —
Design owns `specs/`, so `specs/architecture/<concern>.md` edits are in-scope but gated):

| Class | Test | Offline behaviour |
|---|---|---|
| **Unconditional** | No server state can *newly refuse* it (a report always counts, at most a no-op) | **Queue** locally; replay on reconnect; celebrate optimistically |
| **Refusable** | A balance / token / availability flag can decline it, and that state can change offline | **Block** — require connectivity; deferring the check risks a stale decision surfacing later as a confusing reversal |

**Idempotency of any side-effecting write is required regardless of block vs queue** — an online
timeout-then-retry can double-apply either class. Prefer a **natural status-gate** where the state machine
already has one (`if status = 'confirmed' then return`); else a **client-supplied idempotency key**. Naming
the class is a spec decision; the mechanics (retry, key, lock) live in the exception register / architecture
patch, not in the story AC.

## Outputs

| File | Contains |
|---|---|
| `product-context/specs/SPEC-<area>-<n>.md` | one complete spec per screen, following `design-canvas/templates/spec.tpl.md`; states/frames as sections; visual referenced to Figma — the **leaf** |
| `product-context/specs/SPRINT-<slice>.md` | the **frozen transitive closure** over the requirement FK graph for a slice — from `design-canvas/templates/sprint-manifest.tpl.md`; selects the leaf specs, records the register/artefact versions + `figma-readiness` states closed over, carries the human-approved `## Build order` (seeded by `scripts/plan-tasks --markdown`; no status stored) + the `version:`/Revision-log freeze history, and flags stories whose EXC/INT/DF analysis cannot be resolved, or whose screens are not `figma-readiness: ready`, as not build-ready (produced by `/spec-now`, walked by `scripts/snapshot-slice`, reference-integrity-gated by `scripts/graph-gate`) |
| `figma-readiness` field on `screen-inventory.md` rows | the live readiness index (shared-write) — set by the handshake, gated on by `/spec-now` |

## ClawVault overlay

Specs are the densest stable-ID aggregation site — `DS-NNN`, `BR-NN`, `PER-NNN`, screens, `NOTIF-NNN`,
`RF-NNN`, component ids. Each keeps its plain form (foreign key for `scripts/sync-traceability`) plus an
adjacent `[[wikilink]]` (edge for `scripts/graph-compile`): traceability tables get a `Link` column;
narrative + AC bullets carry `[BR-14] [[BR-14]]`, `PER-03 [[PER-03]]`; optional frontmatter `see_also:` uses
wikilinks only. A spec is a first-class graph node — "where does PER-03 appear?" returns every spec that
cites it.

## Rules

- **Cite upstream — never invent it.** The requirement(s) a spec serves is the one non-negotiable input;
  untraceable screen → flag the gap, classify with the depth-of-reach matrix.
- **Figma owns the UI; the spec references it.** Visual/layout is a Figma pointer (canonical frame name +
  file id, bridge-resolved), never transcribed prose. Content strings cite `design/content/`.
- **Dependencies are soft, not a block.** Interaction / content / accessibility inputs enrich the spec and
  are noted-if-thin; when the screen is realised in Figma, they are reverse-derived, not required first.
- **Figma-first and AI-compose are peer paths** — the designer chooses per screen; this mode never displaces
  `design-screen-compose`, and neither path is privileged.
- **`figma-readiness` is the single readiness SSOT** — set by the handshake (verify via the bridge; store
  name + file id, never a stale node id), shared-write on the `screen-inventory.md` row. Composition logs are
  evidence, never a readiness source.
- **The spec is self-contained for the contract**, not the pixels — a reader builds behaviour/AC/a11y from
  the document and opens the referenced Figma frame for the visual.
- **One spec per screen.** Frame inventory and traceability are mandatory.
- Conflicting upstream artefacts → flag and resolve before building.
- **A human approves the spec.** Drafts stay `status: draft`.
- **A sprint spec is a frozen closure, not a hand-picked list** — cut it from a release slice by walking
  story FKs to their transitive closure; freeze the register/artefact versions and `figma-readiness` states;
  leave later-slice fixes out. Flag any pulled story whose EXC/INT/DF analysis cannot be resolved (register
  row, inline process-flow exception table, data-dictionary coverage, or a declared `INT: none`), or whose
  screens are not `figma-readiness: ready`, as not build-ready — absence must be declared, not merely missing.
- **Classify every mutating operation for offline** (unconditional → queue / refusable → block) and record it
  in the spec; idempotency of side-effecting writes is required regardless (status-gate else client key).
  Name the class; keep the mechanics in the register/patch, not the story AC.
- **The build order is frozen with the manifest and stores no status.** Seed it with `plan-tasks
  --markdown`, let the human adjust, freeze; status is derived from codebase evidence
  (`plan-tasks --status`), never written into the manifest. AC keys (`AC-NN`) are never renumbered —
  retire a criterion by striking it, keep its number.
- **A missing register entry is an `action` handoff to Definition, filed at the moment of finding.**
  Cite the `SCR`/`DS`/register ID it hangs off and state the interim design choice; see
  [Cross-role handoffs](#cross-role-handoffs).
- **A frozen sprint is revised, never edited or hand-extended.** Triage (this slice or next?), amend
  upstream in role, re-walk, re-gate, bump `version:`, log the revision, human re-freezes. The change
  set is derived on demand (`plan-tasks --delta`: added / removed / invalidated), never stored.

## Feeds into

- **[`/spec-now`](../commands/spec-now.md)** — the slice snapshot: gates the next slice on
  `figma-readiness` + EXC/INT/DF resolution, then freezes `SPRINT-<slice>.md`
- **[Wireframe](14-wireframe.md)** — specs are the source for wireframe generation; feedback returns to the spec
- **[Screen compose](15-screen-compose.md)** — the AI-compose peer path; consumes the spec, writes evidence logs
- **Figma Audit** — acceptance criteria become verification checks
- **Coded Prototype (Develop)** — the per-screen contract for interactive build
