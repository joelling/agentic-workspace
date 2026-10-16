---
name: design-screen-compose
description: >
  Umbrella orchestrator for the per-sprint Figma composition pipeline. Assembles screens in
  Figma by placing instances of components published by design-foundation-library, per the
  spec/canvas brief — assembly, not fabrication. Sequences the figma-* sub-skills in their
  mandatory order and writes append-only composition logs as evidence into
  product-context/design/figma/. Triggers on: "compose screens", "build the screens in figma",
  "render the spec in figma", "start a figma sprint", "assemble the UI", "set up the working
  file", "fill the artboards", "screen composition", or whenever approved specs/canvas briefs
  are ready to become Figma screens. Invoke this rather than reaching for raw figma_execute or a
  single sub-skill — it owns the ordering, the staleness gates, and the back-pressure routing.
---

# Screen Composition — Spec / Canvas brief → Figma screens (umbrella)

> **Write-scope.** This mode and its sub-skills write only to `product-context/design/figma/`,
> meaning composition logs plus Figma file and page references. On the missing-component path they
> also append `draft` intake rows to the foundation-library inventory under
> `product-context/design/foundation-library/`. Specs (`product-context/specs/`) are read-only
> here. Composition is downstream of the spec, and never a place to redefine it. `research/` and
> `requirements/` are read-only. If composition reveals the spec is wrong, that is a signal to
> **switch to spec authoring** (`design-canvas`), rather than to mutate intent from the canvas.

> **MCP note.** Every sub-skill under this umbrella executes Figma **writes** through the
> figma-console plugin MCP, which supplies the full Plugin API through tools from the
> `figma-console` MCP server. The harness `.mcp.json` currently wires the read-only official Figma
> MCP (`figma-developer-mcp`). That is sufficient for reading and extracting, but **not** for the
> composition writes these skills perform. If the figma-console tools are absent, run
> `figma-connect` Step 0 first. It diagnoses and fixes the wiring.

## Mental model

Composition is **assembly**, not **fabrication**. Assembly means placing parts that already exist.
Fabrication would mean making the parts here, and this mode does not do that. The published Figma
library, owned by `design-foundation-library`, supplies the parts. The spec or canvas brief,
authored by `design-canvas` into `product-context/specs/`, supplies the assembly instructions. This
mode places the parts into per-sprint working files and records what got built.

A screen reaches Figma by one of two **peer paths**. Peer paths are two routes to the same
outcome, where neither is privileged and either is a legitimate way in. A screen can equally be
designed by a human directly in Figma, which is the **Figma-first** path, and `design-canvas`
indexes it through its readiness handshake. The designer chooses per screen and may switch
mid-flow. This mode is the **automate-it** path. Either way, screen readiness is the
`figma-readiness` field on the screen-inventory row. The composition log is evidence, never a
readiness source.

The unit of work is a **sprint**, not a screen. There is one working file per sprint. Pages within
the file map to the requirement areas or story-map epics the sprint covers. Screens within pages
are composed from their specs in walking-skeleton order.

When composition discovers a component the library does not yet have, the workflow does not block.
It drops a `[MISSING]` placeholder, files an intake `draft` row to `design-foundation-library`, and
continues. Resolution is the foundation library's job.

## Position in the pipeline

```
                            ┌──────────────────────────┐
                            │ design-foundation-library │  ← upstream publisher (continuous)
                            │ (3 Figma DLS libraries)   │
                            └────────┬──────────────────┘
                                     │ instances consumed
                                     ▼
   Spec / canvas brief ──► (wireframe gate) ──► Figma screens ◄──sync──► design-prototype
   (intent, in specs/)                          (this mode)              (interaction fidelity)
        ▲                                                                       │
        └──────────────────── per-sprint sync loop ─────────────────────────────┘
```

## Mandatory order (per-sprint session)

Sequence the sub-skills exactly. Each is its own skill. This umbrella owns the ordering and the
gates between them.

1. **`figma-connect`** runs first in every session. It establishes the plugin bridge, validates
   the open file, and captures session metadata. **Hard gate:** no composition until the connection
   is confirmed healthy.
2. **`figma-handoff`** detects designer changes since the last session, and classifies them into
   two streams:
   - changes *within working files*, such as overrides and content edits, become proposed
     spec/brief edits written as commented-out blocks, which the designer approves;
   - changes *introducing new components*, meaning a node not in the library, route to the
     `design-foundation-library` parking-lot intake queue.
3. **`figma-file-setup`** creates a working file when the sprint is new and none exists yet. There
   is **one file per sprint**. Standard pages are Cover, Sitemap, one page per requirement area or
   epic, and Parking Lot last.
4. **`figma-page-setup`** scaffolds artboards for each new screen page, with auto-layout
   Header / Content / Footer / STAGING frames bound to tokens.
5. **`figma-screen-compose`** runs two phases per screen. Phase A plans the composition and
   surfaces gaps without touching Figma. Phase B mutates Figma wrapper-frame-first,
   section-by-section, with per-section screenshot review, and writes the composition log.

## File architecture (per project)

| File | Purpose | Owner |
|---|---|---|
| `<Project> — Sprint NN` (working file) | Active sprint workspace (1 file per sprint, pages per area/epic) | this umbrella |
| `Foundation – <Project> DLS` | Variables, styles, documentation pages | `design-foundation-library` |
| `Icons & Illustrations – <Project> DLS` | Icon sets, illustration assets | `design-foundation-library` |
| `Components – <Project> DLS` | Published component library | `design-foundation-library` |

The 3 DLS files are durable, and owned by `design-foundation-library`. Working and sprint files are
the per-sprint surface owned by this mode. They are clients of the libraries, never authorities.
`<Project>` is a generic placeholder; substitute the engagement name.

## Wireframe review gate (soft)

Before Phase A for a screen, check whether wireframe review has completed for it. The
`design-wireframe` craft mode owns `product-context/design/wireframes/`. If no wireframe exists
or its review is pending, **warn** that structural validation hasn't happened. This is a soft gate,
so the designer may proceed with a conscious decision.

## Missing-component handling (no block)

When a spec-referenced component is not present in the published library:

1. Drop a labelled `[MISSING] {ID}` placeholder frame in the slot.
2. Append a `draft` intake row to the foundation-library inventory
   (`product-context/design/foundation-library/inventory.md`) with `triggering_screen` and
   `requested_by: design-screen-compose`.
3. Continue composing the rest of the screen.

`design-foundation-library` Phase B triages and resolves these via parking-lot → component
creation → publication. This mode never creates components.

## Missing requirements go to Definition

A missing component stays inside Design; a missing requirement does not. Composition is often where
one first shows: a form needs a field the data dictionary lacks, an error frame has no exception
behind it, or a frame implies a screen the inventory does not list.

When a screen needs a field (`FLD-`), an exception (`EXC-`), a business rule (`BR-`), a screen
(`SCR-`), a notification (`NOTIF-`), or a state a register must name, and the registers lack it,
file an `action` handoff to Definition with `scripts/handoff file`. An interaction state is Design's
own and goes to `design-interaction`.

1. **File at the moment of finding,** in Phase A's gap report or mid-section in Phase B. A gap noted
   for the end of the session is a gap the session ends without filing.
2. **Cite the ID the gap hangs off** with `--ref`: the `SCR-NNN` being composed, or the register
   entry that is incomplete.
3. **Include the interim design choice** in `--what`, for example "free-text task name, required, no
   length limit". Definition then confirms or overturns a stated choice.
4. **Keep composing,** and record the handoff id in the composition log beside the section it
   affects.

Do not file for a gap the graph already reports, such as a dangling `EXC-NN` reference that
`scripts/graph-gate` flags. That is the base deciding rule in `harnesses/base/process/01-handoff.md`.

## Develop-loop sync rules (asymmetric)

Composition introduces an asymmetry between intent, which is the spec or brief, and evidence,
which is the composition log. The rest of the per-sprint loop honours that asymmetry:

| Direction | Trivial change (content/label/state) | Structural change |
|---|---|---|
| **Spec → Figma → Prototype** | Auto-sync (existing rule) | Flag drift; designer approves |
| **Figma → Spec (via composition log)** | **Always require approval** — proposed edit written as a commented block at the end of the spec/brief | **Always require approval** |

Rationale: the composition log is *evidence*; the spec is *intent*. Auto-merging trivial Figma
drift back into the spec erodes its role as the single source of truth.

## Create — paths & provenance

| Sub-skill output | Create-path |
|---|---|
| Composition log (append-only) | `product-context/design/figma/composition-logs/{ScreenID}_composition-log.md` |
| Figma file/page references | `product-context/design/figma/file-references.md` |
| Missing-component intake row | `product-context/design/foundation-library/inventory.md` (append `draft`) |
| Proposed spec/brief edits | commented block at end of `product-context/specs/SPEC-<area>-<n>.md` (never auto-applied) |

Composition logs carry a provenance header on first write, and append-only entries thereafter:

```
<!-- artifact: product-context/design/figma/composition-logs/{ScreenID}_composition-log.md | mode: figma-screen-compose | updated: <DATE> | evidence: SPEC-<area>-<n>@vN -->
```

Create parent dirs on first write. **Never write outside `product-context/design/**`**. The one
exception is the read-only commented-edit append into `specs/`, which is a proposal rather than a
mutation of intent.

## Traceability & ClawVault overlay

A composed screen traces back to its **spec** (`SPEC-<area>-<n>`), and through the spec to a
requirement and to research, so the workspace chain stays walkable. Every stable-ID reference in a
composition log (`SPEC-<area>-<n>`, `CMP-NNN`, story `DS-NNN`) also appears as an Obsidian
`[[wikilink]]` on the same line. The plain ID is the foreign key for `scripts/sync-traceability`,
and the wikilink is the edge `scripts/clawvault-index` walks. Run `scripts/sync-composition` to
validate that every composition log references a real spec/brief, that every `[MISSING]`
placeholder has a matching inventory `draft` row, and that every brief-edit proposal is still
commented.

> `scripts/sync-composition` is the re-pathed successor to the source's `sync-composition.js`.
> The central scripts pass must create it (see the port ledger flag). Until it exists, perform the
> same four checks by hand.

## Designer review checkpoints

| Where | What the designer does |
|---|---|
| End of Phase A (per screen) | Approve plan / edit spec MD / accept deviation / abort |
| Per section in Phase B | Accept screenshot / nudge / re-plan section / abort |
| 3-iteration cap per section | Forced designer review (prevents agent thrash) |
| End of Phase B (per screen) | Decide which downstream skills to invoke from the back-pressure summary |
| Spec/brief edit proposals | Edit the spec MD directly to accept proposals |
| Inventory `draft` queue | `design-foundation-library` Phase B picks up via intake routing |

## Hard rules (inherited by every sub-skill)

- Place library instances only, published from `Components – <Project> DLS`. No local components,
  and no parking-lot `staged`/`audited` components.
- Use zero hardcoded values. Every fill / spacing / radius / typography value is inherited from a
  variable on the published component.
- Use parent and child auto-layout everywhere. There is no absolute x/y positioning, and hug vs
  fill is decided per breakpoint per brief.
- Every reusable element is a component, not a frame.
- One file per sprint.
- Discover tokens across linked libraries. Query linked-library variable collections, and never
  rely on `getLocalVariableCollectionsAsync()` alone.
- Create the wrapper frame first. That prevents silent reparenting failures across `figma_execute`
  boundaries.
- Apply property overrides via `setProperties`, never raw `node.characters`, because raw character
  writes leak placeholder text.
- Take per-section screenshots. Full-page screenshots hide truncation and overlap.
- Create no new components in this mode. Delegate to `design-foundation-library` via intake.
- File a missing register entry as an `action` handoff to Definition when you find it. Cite the
  `SCR` or register ID, and state the interim design choice.
- Do not auto-edit the spec. Proposed changes are written as commented blocks for designer
  approval.
- Composition logs are append-only.
- There is a 3-iteration cap per section.

## Relationship to neighbouring modes

| Mode | Relationship |
|---|---|
| `design-canvas` (spec authoring) | Hard upstream — provides spec/brief intent; composition proposes edits as commented blocks |
| `design-wireframe` | Soft gate at Phase A entry — warn if a wireframe is absent |
| `design-foundation-library` | Hard upstream publisher — supplies library instances; receives missing-component intake |
| `design-prototype` | Per-sprint sync-loop peer — reads the composition log for "why this layout" disambiguation |
| `design-lint` | Adds checks: spec↔composition-log sync, orphan compositions, deviation-backlog age, missing-component queue age |
| `design-query` | Composition logs join the queryable ClawVault corpus |
