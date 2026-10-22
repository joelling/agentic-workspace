---
name: design-canvas
description: >
  Writes the per-screen spec (SPEC-<area>-<n>), the thin contract that drives code: traceability,
  states, behaviour, accessibility, the offline-write class and acceptance criteria, pointing at
  the Figma frame for visuals. Also marks screens ready (figma-readiness) and runs the sprint
  snapshot. Triggers on: "canvas brief", "spec this screen", "mark the screen ready", "is this
  slice ready to build", "snapshot the slice", "revise the frozen sprint", "queue or block
  offline". Not for assembling the screen in Figma (design-screen-compose).
---

# Canvas — the per-screen spec, screen readiness and the sprint snapshot

> **Design role.** Writes `specs/`, plus the `figma-readiness` field and Figma pointer on
> `requirements/ia/screen-inventory.md` rows (the role's one shared-write exception). Run
> **Before you write** and **Close out** in the Design role rules (always loaded). Why the spec is
> shaped this way: chapter [`13-canvas.md`](../../process/13-canvas.md).

Three jobs: write a screen's spec, record that a screen is ready in Figma, and snapshot a release
slice into a frozen sprint. The spec owns **intent** (what the screen must do, which stories it
serves, how it behaves offline, what "done" means); Figma owns **how it looks**, and the spec only
points at the frame.

## Hard rules

- **Cite upstream; never invent it.** The requirement a spec serves is its one hard input. A screen
  you cannot trace is a gap: classify it with the depth-of-reach matrix below.
- **The scaffold is the spec's only format.** Copy [`templates/spec.tpl.md`](templates/spec.tpl.md)
  and fill every slot. An empty `[GATE]` slot means the spec is not build-ready.
- **Point at Figma; never transcribe it.** Record the canonical frame name and the file key, never
  a node ID (node IDs are session-scoped and go stale). No layout or visual prose.
- **One spec per screen.** States and frames are sections of it.
- **Every acceptance criterion leads with a stable key, `AC-01`.** Never renumber; retire a
  criterion by striking it through and keep its number. `scripts/plan-tasks` keys build tasks,
  commits and tests on these; an unkeyed criterion is numbered by position, so inserting one
  renumbers the rest and orphans their evidence.
- **Classify every mutating operation** in the scaffold's offline-write table: unconditional
  queues, refusable blocks, and side-effecting writes are idempotent either way. A read-only
  screen says so.
- **Content strings cite `design/content/`**; never restate them as canon.
- **A human approves the spec.** It stays `status: draft` until then; never self-ratify.
- **A missing register entry is an `action` handoff to Definition**, filed the moment you find it
  (a field, exception, rule, screen, notification, or a state a register must name). Cite the ID
  it hangs off, state your interim choice in the ticket and as an open note in the spec with the
  ticket ID, and replace the note with the real ID when the ticket closes. An interaction state is
  Design's own and goes to `design-interaction`.

## Inputs

The requirement the spec serves is the only one that blocks. Everything else enriches the spec and
is noted when thin: the screen inventory (screens, stories served, canonical frame names,
readiness), the interaction model and state inventory, behavioural specs and error strategy,
terminology and microcopy, the accessibility plan, personas, the story map, the business-rules
register, process flows and the review checklist.

When the screen is already built in Figma (`figma-readiness: ready`), **reverse-derive** the
interaction, content and accessibility contract from the realised design rather than waiting for
the craft documents. Follow the screen inventory's variance log: inherit the corrected intent, not
the raw mistakes. Only a screen that is neither built nor prototyped, with a thin input, is a real
gap; flag it.

## Job 1 — write the spec

1. **Pick the screen** from `screen-inventory.md`, assign a stable `SPEC-<area>-<n>` (the area is the
   functional area, such as `MNP`), and copy the scaffold to `specs/SPEC-<area>-<n>.md`.
2. **Fill it.** Each section's comment says what goes there and where it comes from. Pull the
   contract in; point at Figma for the visual.
3. **Cross-check.** Every story ID exists in the story map; every story the inventory maps to this
   screen appears; every business rule those stories cite is listed; every interaction spec whose
   `Host:` names this screen is listed; every component exists or is flagged "needs creation" (built
   with `figma-component` before the screen is assembled); every content string comes from
   `design/content/`; every state matches the state inventory; and the Figma reference resolves to
   a live frame through the bridge. Warn when a story has no interaction spec; that is acceptable
   for a simple browse screen.
4. **Run** `scripts/sync-traceability`; it must not list this spec.

*Done when* every `[GATE]` slot is filled, the cross-check passes, and the spec is `draft` awaiting
approval.

## Canvas-first: grounding a sketch afterwards

A designer sketching live with a client moves first and grounds the decisions afterwards. When the
traceability block cannot be filled without inventing story IDs, classify each gap:

| Gap | Reaches | What happens |
|---|---|---|
| Built design exists, craft documents do not | design and spec | reverse-derive the craft documents from the design, then the spec; in scope |
| A missing acceptance criterion; the behaviour is story-mapped | spec | add the criterion, tagged `[CANVAS]` |
| Behaviour no story covers | requirements and spec | `action` handoff to Definition proposing a `DS-NNN`; the designer approves |
| A missing journey stage | requirements and spec | `action` handoff to Definition proposing the stage |
| A new behaviour or entry path for a known persona | research, requirements and spec | handoffs to Discovery and Definition |
| A new persona | **hard block** | Discovery runs first |

Grounding is finished when every story ID in the spec exists in the story map.

## Job 2 — the readiness handshake

When a designer says a screen is ready, or a snapshot needs to know:

1. **Connect** with `figma-connect`. If the bridge is down, ask the designer to open the Desktop
   Bridge; never guess readiness.
2. **Verify** that the screen's canonical frame name (the inventory owns it) resolves to a live
   frame.
3. **Record** `figma-readiness` on the screen's inventory row with the date: `not-started`,
   `placeholder`, `partial` or `ready`. Store the frame name and file key beside it.

That field is the only readiness record; `/spec-now` passes only `ready`. Composition logs are
evidence of how a screen was built, never a readiness source. The rest of the row stays Definition's.

## Returning to a spec after Figma or prototype work

Changes arrive from the Figma frame or the prototype's drift log. The spec stays the authority on
intent:

| Change | What happens |
|---|---|
| Content or label | update the content specification |
| A state added or removed | update the states |
| A visual tweak | nothing; the visual lives in Figma |
| Structural (a new component, a reordered layout) or a new interaction | the designer approves, the spec changes first, then the change propagates |

A proposal from composition is appended to the end of the spec as a commented-out block, never
applied automatically. Figma composition records the spec commit it built against, so a later commit
to the spec shows up as staleness; there is nothing to stamp in the spec.

## Job 3 — the sprint snapshot

For "is this slice ready", "snapshot or freeze the slice" or "change a frozen sprint", follow
`/spec-now`, whose steps are in `harnesses/design/commands/spec-now.md`. It is the only copy of the
procedure: walk the slice's closure with `scripts/snapshot-slice`, gate it, and only when it is
ready write `specs/SPRINT-<slice>.md` for a human to freeze. Never assemble or edit a sprint
manifest outside it.
