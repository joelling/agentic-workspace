# Screen Composition

> **Design harness — per-sprint Figma pipeline** | Umbrella mode: `design-screen-compose`
>
> Sub-skills: `figma-connect`, `figma-handoff`, `figma-file-setup`, `figma-page-setup`, `figma-screen-compose`
>
> The per-sprint Figma workflow. Reads specs (intent), composes screens by placing instances of
> components published by `design-foundation-library`, and writes append-only composition logs as
> evidence into `product-context/design/figma/`. Does not create components or tokens — those are
> owned by `design-foundation-library`.

## Mental model

Screen composition is *assembly*, not *fabrication*. The Figma library (owned by
`design-foundation-library`) supplies the parts. The **spec** (`product-context/specs/SPEC-<area>-<n>.md`,
authored by `design-canvas`) supplies the assembly instructions. This mode places the parts into
per-sprint working files and records what got built.

**This is one of two peer paths to a ready screen — not the only one.** A screen can equally be
designed **by a human directly in Figma** (Figma-first), which `design-canvas` then indexes via its
readiness handshake (13-canvas *Two paths to a ready screen*). The designer chooses per screen and may
switch mid-flow; neither path is privileged. This mode is the **automate-it** option — reach for it to
have the system assemble from the spec, not when a designer is hand-crafting the frames.

The unit of work is a **sprint**, not a screen. One Figma working file per sprint. Pages within the
file map to the **requirement areas** the sprint covers (the `requirements/` folder, by area).
Screens within pages are composed from their specs in walking-skeleton order.

When composition discovers a component the library does not yet have, the workflow does not block —
it drops a `[MISSING]` placeholder, files an intake entry to `design-foundation-library`, and
continues. Resolution is `design-foundation-library`'s responsibility, not this mode's.

## The parent/child layout model

Every screen is a strict **parent → child → grandchild** auto-layout tree in which
**all spacing binds to a variable — including zero**. This is the house layout contract: it makes
global rhythm
tunable from a handful of tokens and leaves no raw spacing number anywhere in the frame tree. Three
standardised nesting levels, tightest gap innermost.

**Structure.** The artboard/device frame holds:

- **Chrome** — status bar, home indicator, nav bar: untouched published components, siblings of
  `parent`, never wrapped by it.
- **`parent`** (L1) — the single content region between the chrome (the frame formerly called
  `body` / `Content`). Named literally `parent`.
- **`child`** (L2) — semantic content blocks inside `parent` (header · form · actions · footnote …).
  `parent` contains **only** `child` frames; every leaf element lives inside some `child`.
- **`grandchild`** (L3) — a tight cluster of **≥2 loose atoms** inside a `child` — text *or* placed
  instances (a title+subtitle header, a hero copy group, a two-button action row, a chip row). The
  tightest tier, and the only **axis-agnostic** one: a title+subtitle stack and a two-button row are
  the *same* tier on different axes, both at `spacing/grandchild gap` with no inset. Component
  internals are out of scope (a Card / Input owns its own spacing) — L3 governs only what the
  *screen* composes loosely. Applied where a cluster exists, **not** forced on every `child`.

**Not a tier.** Two shapes are routinely mistaken for containers and must not be named or bound —
in the Lumo census they were 113 of 380 frames, i.e. most of the apparent "drift":

- a frame carrying **its own padding** is a **component** (chip · sheet · card · list row), not a
  tier — componentise it, and its internals leave L3's scope by the rule above;
- a frame with **≤1 child and no gap/padding** is a **crop frame** (clipping a glow or bleed that
  overflows its box), not a container — leave it unnamed and unbound.

Both rules are corollaries of "L3 governs only what the screen composes loosely". They are written
out because the omission is what let a third of the frame tree drift onto raw primitives: with no
tier that fits, a composer reaches for a raw number rather than asking whether the thing is a tier
at all.

**Frame naming.** Every screen artboard frame — whether on its own per-screen working page or grouped
on a themed page (e.g. `🚧 States & Errors`) — carries **one** name, so the frame reads back to its
`SCR-NNN` and its `screen-inventory` row at a glance:

```
SCR-NNN · <descriptor>[ · <state>][ · <Breakpoint>]
```

- **`SCR-NNN`** — the stable screen ID from the `screen-inventory` row (the canonical screen SSOT).
- **` · `** — space · middot · space joins every segment. Never an em-dash, never a hyphen.
- **`<descriptor>`** — the canonical screen name from that same row
(`SCR-001 · Welcome & privacy intro`). A non-default state extends the chain with its role · surface
· state
  (`SCR-049 · Kid · Redeem · offline, can't redeem yet`) — a state is a *section of that screen's
  spec*, never a new `SCR-NNN`.
- **`· <Breakpoint>`** — the **trailing** segment (`Mobile` / `Tablet` / `Desktop` / `Wide`), appended
  **only when the screen is realised at more than one breakpoint**. It appears the moment a second
  breakpoint frame exists, and not before — so a single-breakpoint product (e.g. a mobile-only app)
  never carries it. Breakpoint count is decided per screen at `figma-page-setup` Step 2; there is no
  product-level breakpoint setting to maintain.

`figma-page-setup` names the artboard to this convention; `figma-screen-compose` reuses it (and applies
it to any state frame it clones). Neither invents a name the `screen-inventory` row doesn't back. The
spec's `## Figma reference` pointer and `figma_frame` field MUST match the name **verbatim** — that is
how the figma-console bridge resolves the frame by name.

**Six semantic spacing tokens** (aliases onto the primitive scale, tuned per project):

| Token | Governs |
|---|---|
| `spacing/parent gap` | gap between `child` blocks inside `parent` |
| `spacing/parent padding` | `parent` padding (all sides) **and** every content `child`'s vertical (T/B) padding |
| `spacing/child gap` | gap between items inside a `child` |
| `spacing/child padding` | a content `child`'s horizontal (L/R) padding |
| `spacing/grandchild gap` | gap between atoms inside a `grandchild` cluster (tightest tier) |
| `spacing/grandchild padding` | a `grandchild`'s padding — aliases `spacing/0` (clusters add no inset) |

**Role → token binding:**

- **screen root** → gap + all four paddings = `spacing/0` (a *declared* zero, never an unset default).
- **`parent`** → gap = `parent gap`; padding ×4 = `parent padding`.
- **content `child`** → gap = `child gap`; L/R = `child padding`; **T/B = `parent padding`** — vertical
  rhythm stays governed by one token; horizontal inset is the child's own.
- **`grandchild`** (tight cluster, either axis) → gap = `grandchild gap`; padding = `grandchild padding` (0).

This makes the geometry a function of a few base values: horizontal content inset =
`parent padding + child padding`; vertical margins/between-block = `2 × parent padding`; and a
**three-tier gap ladder** — `grandchild gap` (intra-cluster, tightest) < `child gap` (items in a
block) < `2 × parent padding` (between blocks). Set the base primitives so those match the design's
intended gutters; every screen re-breathes at once when they change.

**Distribution is grow + align, never spacer frames.** Never insert empty frames to push content
around. To centre or pin, give the content `child` `layoutGrow = 1` and set its
`primaryAxisAlignItems`: `CENTER` for a centred hero, `MIN` to hold content at the top so a trailing
`child` pins to the bottom. (Where a screen centred content via the old `body`'s own
`primaryAxisAlignItems`, preserve that — don't override an alignment the source already carried.)

> **Retrofitting an old `body` screen:** rename `body` → `parent`; segment its children into `child`
> blocks at the designer's own region boundaries (where grow-spacers sat); delete every spacer;
> reproduce their distribution with grow + align; wrap every run of ≥2 loose atoms in a `child` —
> text or instances, on either axis — into a `grandchild`, leaving padded frames (components) and
> single-child wrappers (crop frames) alone. Content, components and composition are preserved —
> only the spacing conforms to the tokens.

## Position in the pipeline

```
                            ┌──────────────────────────┐
                            │ design-foundation-library │  ← upstream publisher (continuous)
                            │ (3 Figma DLS libraries)   │
                            └────────┬──────────────────┘
                                     │ instances consumed
                                     ▼
   Spec ──► ASCII wireframe ──► Figma screens ◄──sync──► Prototype
   (intent) (validation gate)   (this mode)              (interaction fidelity)
        ▲                                                        │
        └──────────────── sync loop (per sprint) ─────────────────┘
```

`design-screen-compose` is the **Figma Screens** node. It consumes from `design-foundation-library`
(library instances) and `design-canvas` (spec intent). Sync with `design-prototype` within the
per-sprint loop is bidirectional per [Develop-loop sync rules](#develop-loop-sync-rules).

## Mandatory order (per-sprint session)

1. **`figma-connect`** — always first, every session. Establishes the plugin bridge, validates the
   open file, captures session metadata. **Hard gate.**
2. **`figma-handoff`** — detect designer changes since last session. Classify into two streams:
   - changes *within working files* (overrides, content edits) → propose spec edits as commented
     blocks; designer approves;
   - changes *introducing new components* (a node not in the library) → push to
     `design-foundation-library` parking-lot intake.
3. **`figma-file-setup`** — if a new sprint and no working file exists, create one.
**One file per sprint.** Standard pages: Cover, Sitemap, one page per requirement area, Parking Lot
last.
4. **`figma-page-setup`** — for each new screen page, scaffold artboards with auto-layout
   Header / Content / Footer / STAGING frames bound to tokens.
5. **`figma-screen-compose`** — two-phase per screen (Phase A plan → designer review → Phase B execute).

## File architecture (per project)

| File | Purpose | Owner |
|---|---|---|
| `<Project> — Sprint NN` | Active sprint workspace (1 file per sprint, pages per requirement area) | `design-screen-compose` |
| `Foundation – <Project> DLS` | Variables, styles, documentation pages | `design-foundation-library` |
| `Icons & Illustrations – <Project> DLS` | Icon sets, illustration assets | `design-foundation-library` |
| `Components – <Project> DLS` | Published component library | `design-foundation-library` |

The 3 DLS files are durable, owned by `design-foundation-library`. Sprint files are the per-sprint
working surface owned by this mode — clients of the libraries, not authorities. `<Project>` is a
generic placeholder.

## Two-phase screen composition (Plan / Execute)

Composition mirrors the Phase A/B pattern used across the design modes — designer review of intent
reconciliation must happen before shared Figma state is touched.

### Phase A — Plan (read-only)

Read the spec. Build a composition plan section by section: section identity (which Header/Content
sub-section), component matrix (which library components, with property override values from the
spec), gap report (components referenced but not in the library → queued for intake; token gaps;
ambiguous content), story annotations (story IDs from the spec's traceability block for the optional
`[ANNOTATION] Stories` frame). Designer reviews and approves before Phase B mutates Figma — approval
can edit the spec MD, accept a deviation, or abort.

### Phase B — Execute (mutates Figma)

Wrapper-frame-first to prevent silent reparenting failures across `figma_execute` boundaries. For
each section: create the wrapper frame inside Content with auto-layout; instantiate library
components in order; apply property overrides via `setProperties` only — never raw `node.characters`;
capture a per-section screenshot; designer accepts / nudges / re-plans / aborts. Append to
`product-context/design/figma/composition-logs/{ScreenID}_composition-log.md` after each successful
section. The log is append-only and versioned with a sync-hash.

## Missing-component handling (no block)

When a spec-referenced component is not in the published library:

1. Drop a labelled `[MISSING] {ID}` placeholder frame in the slot.
2. Hand off to `design-foundation-library` intake: append a `draft` entry to
   `product-context/design/foundation-library/inventory.md` with `triggering_screen` and
   `requested_by: design-screen-compose`.
3. Continue composing the rest of the screen.

`design-foundation-library` Phase B triages and resolves these via parking-lot → component creation
→ publication. This mode never creates components.

## Missing requirements go to Definition

A missing component stays inside Design. A missing requirement does not. Composition is where many
of them first show: a form needs a field the data dictionary lacks, an error frame has no exception
behind it, or a frame implies a screen the inventory does not list.

When a screen needs a field (`FLD-`), an exception (`EXC-`), a business rule (`BR-`), a screen
(`SCR-`), a notification (`NOTIF-`), or a state a register must name, and the registers lack it,
file an `action` handoff to Definition with `scripts/handoff file`. An interaction state is Design's
own and goes to `design-interaction`, not a handoff.

1. **File at the moment of finding,** in Phase A's gap report or mid-section in Phase B. Do not batch
   these to the end of the session. A gap noted for later is a gap the session ends without filing.
2. **Cite the ID the gap hangs off** with `--ref`: the `SCR-NNN` being composed, or the register
   entry that is incomplete.
3. **Include the interim design choice** in `--what`: what the frame shows until Definition answers,
   such as "free-text task name, required, no length limit". Definition then confirms or overturns a
   stated choice instead of reconstructing the context.
4. **Keep composing.** Record the handoff id in the composition log next to the section it affects.

The test is the base deciding rule ([`base/process/01-handoff.md`](../../base/process/01-handoff.md)):
file when Definition's registers lack something they must add. Do not file for a gap the graph already
reports, such as a story citing an `EXC-NN` with no register row, which `scripts/graph-gate` reports
as a dangling reference.

## Develop-loop sync rules

Composition introduces an asymmetry between intent (spec) and evidence (composition log) that the
rest of the per-sprint loop must honour:

| Direction | Trivial change (content/label/state) | Structural change |
|---|---|---|
| **Spec → Figma → Prototype** | Auto-sync | Flag drift, designer approves |
| **Figma → Spec (via composition log)** | **Always require approval** — proposed edit written as a commented block at the end of the spec MD | **Always require approval** |

Rationale: the composition log is *evidence*; the spec is *intent*. Auto-merging trivial Figma drift
back into the spec erodes its role as the single source of truth.

The composition log is **evidence and history, never a readiness source.** Screen readiness is the
`figma-readiness` field on the `screen-inventory.md` row — set by the `design-canvas` readiness
handshake whichever path built the screen — and that field, not the log, is what `/spec-now` gates on.

## Wireframe review gate

Before Phase A for a screen, check whether wireframe review has completed for it (the
`design-wireframe` mode owns `product-context/design/wireframes/`). If a wireframe is absent or its
review is pending, **warn** that structural validation hasn't happened — soft gate, the designer may
proceed with a conscious decision.

## Upstream sync

**On session start (via `figma-connect`):** check whether upstream artefacts changed since the last
session. Compare spec sync hashes against composition-log sync hashes; compare
`design-foundation-library` library-publication timestamps against the last consumed version. If
upstream updated, report what's stale and ask whether to re-compose affected screens.

**On completion:** report which downstream modes are now potentially stale (`design-prototype`).

## Hard rules

- **Library instances only** — published `Components – <Project> DLS`. No local or parking-lot draft components.
- **Zero hardcoded values** — inherited from variables on published components.
- **Parent/child layout model** — every screen is a `parent → child → grandchild` auto-layout tree;
  **gap and all four paddings bind to a variable on every frame, including zero**; tight clusters
  (≥2 loose atoms, text or instances, either axis) wrap in a `grandchild`; a padded frame is a
  component and a single-child frame is a crop frame — neither is a tier; distribution is grow +
  align, never spacer frames. See
  [The parent/child layout model](#the-parentchild-layout-model).
- **Every reusable element is a component, not a frame.**
- **One file per sprint.** Pages map to requirement areas.
- **Linked-library token discovery** — never rely on local-only variable queries.
- **Wrapper frame first** — prevents silent reparenting failures.
- **Property overrides via `setProperties`** — never raw `node.characters`.
- **Per-section screenshots** — full-page screenshots hide truncation and overlap.
- **No new components in this mode** — delegate to `design-foundation-library` via intake.
- **A missing register entry is an `action` handoff to Definition, filed when found.** Cite the
  `SCR`/register ID and state the interim design choice. See
  [Missing requirements](#missing-requirements-go-to-definition).
- **No spec auto-edit** — proposed changes written as commented blocks for designer approval.
- **Composition logs are append-only.**
- **3-iteration cap per section.**

## Outputs

- Mutated sprint Figma file (component instances placed in wrapper frames within Content sub-frames)
- Optional `[ANNOTATION] Stories` frame per artboard listing story IDs from the spec's traceability block
- `product-context/design/figma/composition-logs/{ScreenID}_composition-log.md` — append-only, versioned
- `product-context/design/foundation-library/inventory.md` `draft` entries for missing components
  (with `triggering_screen` + `requested_by: design-screen-compose`)
- Commented-block proposed spec edits at the bottom of `product-context/specs/SPEC-<area>-<n>.md` (never auto-applied)

## Sync workflow

```bash
scripts/sync-status          # provenance/version staleness sweep over product-context
scripts/sync-traceability    # research → requirement → spec → code chain integrity
scripts/sync-composition     # validate composition ↔ spec ↔ inventory
```

`scripts/sync-composition` validates: every composition log references a real spec; every `[MISSING]`
placeholder has a matching inventory `draft` entry routed to `design-foundation-library`; every spec
edit proposal is still commented (not yet accepted); the spec sync-hash at composition time matches a
real spec revision.

> `scripts/sync-composition` is the re-pathed successor to the source's `sync-composition.js`; the
> central scripts pass must create it. Until then, perform the four checks by hand.

## Traceability

A composed screen traces back to its **spec** (`SPEC-<area>-<n>`), and through the spec to a
requirement and to research — the workspace chain **research → requirement → spec → Figma** stays
walkable. Stable IDs (`CMP-`, screen IDs) are method scaffolding under that chain. Per the ClawVault
convention, every stable-ID reference in a composition log also appears as an Obsidian `[[wikilink]]`
on the same line.

## Designer review checkpoints

| Where | What the designer does |
|---|---|
| End of Phase A (per screen) | Approve plan / edit spec MD / accept deviation / abort |
| Per section in Phase B | Accept screenshot / nudge / re-plan section / abort |
| 3-iteration cap | Forced designer review |
| End of Phase B (per screen) | Decide which downstream skills to invoke from the back-pressure summary |
| Spec edit proposals | Edit the spec MD directly to accept proposals |
| Inventory `draft` queue | `design-foundation-library` Phase B picks up via intake routing |

## Relationship to neighbouring modes

| Mode | Relationship |
|---|---|
| `design-canvas` (spec authoring) | Hard upstream — provides spec intent; composition proposes edits (commented blocks) |
| `design-wireframe` | Soft gate at Phase A entry — warn if a wireframe is absent |
| `design-foundation-library` | Hard upstream publisher — supplies library instances; receives missing-component intake |
| `design-prototype` | Per-sprint sync-loop peer — reads the composition log for "why this layout" disambiguation |
| `design-governance` | Consumes pattern reports + intake-queue clusters for Template promotion + design-system roadmap |
| `design-lint` | New checks: spec↔composition-log sync, orphan compositions, deviation-backlog age, missing-component queue age |
| `design-query` | Composition logs join the queryable corpus |

> The code-side library mirror (`design-component-library`, Develop harness) is indirect downstream:
> the code prototype consumes a code library that mirrors the Figma library; composition does not
> write to the code library.

## Triggers

- New sprint starting → `figma-file-setup` (creates the sprint file, area pages)
- Spec exists, page is set up, screen is empty → `figma-screen-compose` Phase A
- Phase A approved → Phase B
- Spec revised and re-saved → re-run Phase A on affected screens (sync-hash diff)
- Batch UI workload starting (multiple screens) → Phase A in batch mode for a pattern report
- Designer fine-tuned in Figma between sessions → next `figma-handoff` classifies overrides; routes
  new components to `design-foundation-library` intake
- Mid-stream missing component → no block; placeholder + intake routing
- Mid-stream missing field, exception, rule, screen, notification or register state → `action`
  handoff to Definition, filed at once, with the interim design choice

## Figma MCP options

This mode uses the **figma-console plugin MCP** (full Plugin API, write access) for all composition
work. The harness `.mcp.json` currently wires the read-only official Figma MCP (`figma-developer-mcp`,
REST-based, code-extraction) — sufficient for reads, not for the composition writes here. The
figma-console plugin MCP is added at the MCP-host level (see `figma-connect` Step 0). The official
Figma MCP's role is in `design-component-library` Code Connect workflows (Develop harness) — see
chapter 17.

## Shared Figma API constraints

All `figma-*` sub-skills reference `skills/_figma-api-rules.md` — a shared document of Figma
Plugin API limitations, safe patterns, and known workarounds. Designers do not read this file — it
informs agent behaviour when executing Figma code.
