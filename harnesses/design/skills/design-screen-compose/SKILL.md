---
name: design-screen-compose
description: >
  Runs a sprint's Figma work: connects, picks up the designer's edits, sets up the sprint's working
  file, then drafts each screen of the slice in walking-skeleton order through figma-screen-compose.
  Triggers on: "start a figma sprint", "compose the sprint's screens", "set up the working file and
  draft the slice", "screen composition for slice". Not for one screen (figma-screen-compose) or the
  library (design-foundation-library).
---

# Sprint composition — the Figma side of a sprint

> **Design role.** Writes `design/figma/` (composition logs, `file-references.md`) through the skills
> it runs. Run **Before you write** and **Close out** in the Design role rules. Why: chapter
> [`15-screen-compose.md`](../../process/15-screen-compose.md).

The unit of work is a **sprint**, not a screen: one working file per sprint, one page per screen,
screens drafted in walking-skeleton order from the frozen `SPRINT-<slice>` manifest. Each screen is
drafted by `figma-screen-compose`, which owns the generation brief, the plan, the build and the log.
This skill owns the order around it and the rules that span screens.

A screen also reaches Figma when a designer draws it; both paths are equal, and either way a screen is
ready only when the `design-canvas` readiness handshake sets `figma-readiness`. Composition logs are
evidence of how a screen was built, never a readiness source.

## Order, every session

1. **`figma-connect`** first. No Figma work until the bridge is healthy and the active file confirmed.
2. **`figma-handoff`**: pick up what the designer changed since the last session. Edits to drafted
   screens become proposed spec edits (commented blocks) or one-off overrides recorded in the log; new
   components and tokens go to `design-foundation-library`'s intake.
3. **`figma-file-setup`**, if the sprint has no working file yet: `<Project> — Sprint NN`, with Cover,
   Sitemap, a page per screen, and the Parking Lot last. Record it in `design/figma/file-references.md`.
4. **`figma-screen-compose`** for each screen in the slice, in walking-skeleton order. Check the
   composition principles once at the start: if FOUNDATION.md lacks them, settle them with the
   designer through `design-visual` before the first screen, not screen by screen.

## Rules that span screens

- **Missing parts never block.** A missing component becomes a placeholder and a `draft` inventory
  row; `design-foundation-library` Phase B resolves the queue in batch. A missing requirement becomes
  an `action` handoff to Definition, filed when found, with the interim choice.
- **Recurring compositions are template candidates.** When several screens share a section structure,
  report it to the designer; an accepted one goes to `design-foundation-library` as a template and to
  `design-governance` as a pattern.
- **Intent and evidence stay apart.** The spec is intent; the composition log is evidence:

  | Direction | Content, label or state | Structural |
  |---|---|---|
  | Spec → Figma → prototype | syncs automatically | flagged; the designer approves |
  | Figma → spec | always a proposal for the designer, as a commented block | always a proposal |

- **One working file per sprint.** Working files are clients of the three DLS libraries, never
  authorities; reusable components never live in them.

## After the sprint's screens

Run `scripts/sync-composition` and report: screens drafted, components requested, requirement
handoffs filed, spec edits proposed, and which screens are ready for the designer's review. Remind the
designer that `design-canvas`'s readiness handshake marks a screen ready once they accept it.
