# Canvas → Spec

> **Design role** | Mode: `design-canvas` | Method SSOT — change it through `workflow-update`.

## Why this matters

This is the critical bridge. Without a per-screen spec, someone must mentally aggregate 10+ design
artefact files while working in Figma — pulling screen purpose from IA, states from interaction
design, labels from content, ARIA patterns from accessibility, all simultaneously. The canvas mode
does that aggregation once, into a self-contained **spec** per screen.

## The canvas brief *is* the spec

In this workspace the per-screen canvas brief is authored as a **spec** at
`product-context/specs/SPEC-<area>-<n>.md`, following the shipped scaffold
`design-canvas/templates/spec.tpl.md`, carrying a stable `SPEC-`
id, and citing its upstream requirement(s). The source toolchain's rule — "the canvas brief is the
single source of truth for intent" — maps exactly onto the workspace rule: **the spec is the source
of truth, not the code.** The brief's frame inventory, traceability block, and section body are
preserved *inside* the spec. **A human approves the spec before it becomes a contract.**

## The mental model

You are a project manager assembling a construction package. The architect (IA) designed the floor
plan, the interior designer (visual) chose the finishes, the engineer (interaction) specified the
electrical and plumbing, the accessibility consultant wrote the compliance requirements. Your job is
to compile a single document the construction crew (Figma) can follow without reading any upstream document.

## Hard dependencies — this mode BLOCKS if missing

| Required | Provides | Path (read-only) |
|---|---|---|
| Screen inventory | screen list, story-to-screen mapping | `requirements/ia/screen-inventory.md` |
| Interaction model | states, behaviours, patterns | `product-context/design/interaction/interaction-model.md` |
| Visual spec | tokens, hierarchy, density | `product-context/design/visual/visual-language.md` |
| Content terminology | labels, microcopy | `product-context/design/content/terminology.md` |

Soft deps enrich the spec (personas, archetypes, story map, business rules, process flows, state
inventory, behavioural spec, error strategy, microcopy, ARIA application, keyboard-nav plan, contrast
audit, review checklist). Missing ones are noted.

## Process

**0. Upstream sync + traceability.** The spec must cite its upstream **requirement(s)**. If the screen
can't be traced to a requirement, **flag the gap — do not invent one.** Run `scripts/sync-status` —
a spec aggregates all upstream, so any change can affect it; report the delta and re-process affected
sections. Run the backward-propagation check (below).

**1. Assign the spec id + select screens.** From `screen-inventory.md`, pick screen(s); assign a
stable `SPEC-<area>-<n>` id (area = functional area). Copy the co-located scaffold
`design-canvas/templates/spec.tpl.md` → `product-context/specs/SPEC-<area>-<n>.md`. One spec per screen.

**2. Compose the spec**, pulling from all upstream artefacts. The body keeps the brief's structure
inside the template:

- **Upstream** — requirement(s) + research it derives from (required).
- **Context** — what the screen does / the user outcome; primary persona / serving archetype; entry/exit.
- **Frame inventory** — numbered list of all frames (states) to visualize (1.1, 1.2 …), Figma node if known.
- **Traceability** — stories served (validated against the story map), process-flow coverage,
  interaction specs referenced (matched via `Host:`).
- **Behaviour** — layout & content hierarchy; components needed; states; content specification;
  visual specification; accessibility specification; behavioural specs (given/when/then).
- **Out of scope** — what this spec deliberately omits.
- **Acceptance criteria** — objectively checkable, aggregated from stories + validation checklist.
  Story-origin bullets stay untagged; bullets added or enriched here append an origin tag —
  `[BR-NN]`/`[NOTIF-NNN]` from Definition, `[STATE]`/`[BEHAVIOR]`/`[A11Y]`/`[SPEC]`/`[CANVAS]` from
  Design (one shared vocabulary; tags are in-line references, not copies of the owning file's text).
- **Notes for implementation** — breakpoints; `product-codebase/` pointers; edge cases.

**3. Cross-reference check.** Every story id exists in the story map; every assigned story appears (no
orphans); every cited business rule is listed; every interaction spec whose `Host:` names this screen
is listed; every component is existing or flagged "needs creation"; every content string comes from
`design/content/`; every state matches the inventory. Then run `scripts/sync-traceability` to validate
the `research → requirement → spec → code` chain bidirectionally.

## Canvas-first backward propagation

Canvas-first is a **first-class workflow**, not an exception. When sketching with a client in real
time — exploring before the full chain exists — move fast on canvas and back-propagate after: the spec
captures the decisions; backward propagation retroactively grounds them. The goal isn't to block the
sketch but to keep it from becoming invisible.

When the traceability block can't be filled without fabricating story ids, classify with the
**depth-of-reach matrix** and land the change at the right plane:

| Gap type | Depth of reach | Action — lands at |
|---|---|---|
| AC gap only — behaviour in story map | spec only | **Auto** — add the acceptance criterion to the spec; no new story id |
| Missing story — not story-mapped | requirements + spec | **Flag to Definition** — propose `DS-NNN`; Definition writes; designer approves |
| Missing journey stage | requirements (journey) + spec | **Flag to Definition** — propose a stage; designer approves |
| New persona behaviour / entry path | research + requirements + spec | **Flag to Discovery + Definition** — modifies validated findings; designer approves |
| New persona entirely | **HARD BLOCK** | Discovery must run first |

Only the AC-gap case is an in-scope write (lands in the spec). Everything deeper is a hand-off across
the role boundary — propose it; the owning role writes it. Propagation stops when every spec story id
exists in the story map and `scripts/sync-traceability` returns 0 errors / 0 warnings.

## Develop-loop sync

The spec is one of three nodes in the Develop loop (Spec ↔ Figma ↔ Prototype) and is authoritative for
**intent**. The loop is bidirectional but **asymmetric** — Spec→Figma auto-syncs trivial changes;
Figma→Spec always requires designer approval:

| Incoming change | Behaviour |
|---|---|
| Content/label | **Auto-sync** — update content specification |
| State add/remove | **Auto-sync** — update states section |
| Visual tweak | note the delta in the visual section |
| Structural (new component, reorder) | **Flag drift** — designer approves, spec updated first, then propagate |
| Interaction discovery | **Flag drift** — logged, designer approves, spec updated |

Composition logs at `product-context/design/figma/composition-logs/` are the canonical evidence of
Figma execution against a spec; proposals from composition are written as **commented-out blocks at
the end of the spec** — never auto-applied. Each spec carries a `<!-- sync-hash: … -->`, updated after
every resolution.

## The sprint snapshot — two spec granularities, reconciled

A per-screen spec is the leaf. A **sprint spec is a frozen transitive closure** over the requirement
foreign-key graph, cut from a **release slice**. The two are not rivals — the sprint spec is a
**manifest** that *selects and freezes*; the per-screen specs are its **leaves**. `design-screen-compose`
already treats the **sprint** (not the screen) as its unit of work — one Figma file per sprint, pages
per requirement area — so the manifest is the spec-plane object that unit needs.

**How the closure is produced.** From a release slice (`requirements/stories/release-slices.md`), walk
the story files' foreign keys — `[BR-NN]`/`[EXC-NN]` on acceptance criteria, `depends-on(INT-NN)`,
`moves-data(DF-NN)`, `renders-on(SCR-NNN)`, `depends-on(DS-NNN)` — to their transitive closure across
the business-rules / exception / integration / data-flow registers, then **freeze** that set. The
walk is tooled by `scripts/snapshot-slice` (**forthcoming** — promoted separately; until it lands,
assemble the closure by hand from the story files' edges). A fix gated to a *later* slice is left out:
the closure pulls architecture patches **by slice**, so a Slice-0 snapshot never drags in a Slice-1
fix (e.g. an `auto`-mode idempotency patch that only DS-014 needs).

**The closure also audits coverage.** A story pulled into the slice whose file lacks EXC / INT / DF
analysis is flagged **not build-ready** — the manifest is a readiness gate, not just an inventory.
Frozen means frozen: the manifest records the register versions it closed over, so a later register
edit shows as drift against the snapshot rather than silently changing a sprint mid-flight.

## Offline-write policy — a spec principle Design carries

Every **mutating operation** a spec sanctions is classified for offline behaviour, and the choice is
recorded in the spec (and, where it needs a schema/RPC, flagged as an architecture patch for approval —
Design owns `specs/`, so `ARCHITECTURE.md` edits are in-scope but gated):

| Class | Test | Offline behaviour |
|---|---|---|
| **Unconditional** | No server state can *newly refuse* it (a report always counts, at most a no-op) | **Queue** locally; replay on reconnect; celebrate optimistically |
| **Refusable** | A balance / token / availability flag can decline it, and that state can change offline | **Block** — require connectivity; deferring the check risks a stale decision surfacing later as a confusing reversal |

**Idempotency of any side-effecting write is required regardless of block vs queue** — an online
timeout-then-retry can double-apply either class. Prefer a **natural status-gate** where the state
machine already has one (`if status = 'confirmed' then return`); else a **client-supplied idempotency
key**. Naming the class is a spec decision; the mechanics (retry, key, lock) live in the exception
register / architecture patch, not in the story AC.

## Outputs

| File | Contains |
|---|---|
| `product-context/specs/SPEC-<area>-<n>.md` | one complete spec per screen, following `design-canvas/templates/spec.tpl.md`; states/frames as sections — the **leaf** |
| `product-context/specs/SPRINT-<slice>.md` | the **frozen transitive closure** over the requirement FK graph for a slice — from `design-canvas/templates/sprint-manifest.tpl.md`; selects the leaf specs, records the register versions closed over, and flags stories lacking EXC/INT/DF analysis as not build-ready (walked by hand until `scripts/snapshot-slice` lands) |

## ClawVault overlay

Specs are the densest stable-ID aggregation site — `DS-NNN`, `BR-NN`, `PER-NNN`, screens,
`NOTIF-NNN`, `RF-NNN`, component ids. Each keeps its plain form (foreign key for
`scripts/sync-traceability`) plus an adjacent `[[wikilink]]` (edge for `scripts/clawvault-index`):
traceability tables get a `Link` column; narrative + AC bullets carry `[BR-14] [[BR-14]]`,
`PER-03 [[PER-03]]`; optional frontmatter `see_also:` uses wikilinks only. A spec is a first-class
graph node — "where does PER-03 appear?" returns every spec that cites it.

## Rules

- **Hard dependencies are non-negotiable** — no spec without screen inventory, interaction, visual, content.
- The spec is the **single source of truth** for Figma execution.
- **One spec per screen.** Frame inventory and traceability are mandatory.
- **Cite upstream — never invent it.** Untraceable screen → flag the gap, classify with the matrix.
- Specs are self-contained — pull information in, don't link out.
- Conflicting upstream artefacts → flag and resolve before Figma.
- **A human approves the spec.** Drafts stay `status: draft`.
- **A sprint spec is a frozen closure, not a hand-picked list** — cut it from a release slice by
  walking story FKs to their transitive closure; freeze the register versions; leave later-slice
  fixes out. Flag any pulled story lacking EXC/INT/DF analysis as not build-ready.
- **Classify every mutating operation for offline** (unconditional → queue / refusable → block) and
  record it in the spec; idempotency of side-effecting writes is required regardless (status-gate
  else client key). Name the class; keep the mechanics in the register/patch, not the story AC.

## Feeds into

- **[Wireframe](14-wireframe.md)** — specs are the source for wireframe generation; feedback returns to the spec
- **Figma Page Setup / Components / Tokens** — page structure, what to build, which tokens
- **Figma Audit** — acceptance criteria become verification checks
- **Coded Prototype (Develop)** — the per-screen contract for interactive build
