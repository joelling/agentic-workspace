---
description: Implement a product-context spec in the codebase, Figma-first, on a spec-named branch
argument-hint: SPEC-<area>-<n> (or SPRINT-<slice>)
allowed-tools: Read, Grep, Glob, Write, Edit, Bash(git -C:*), Bash(gh:*), Bash(npm:*), mcp__figma-console__figma_get_status, mcp__figma-console__figma_take_screenshot, mcp__figma-console__figma_capture_screenshot, mcp__figma-console__figma_get_variables, mcp__figma-console__figma_get_design_system_kit, mcp__figma-console__figma_analyze_component_set, mcp__figma-console__figma_search_components
---

Implement the spec **$ARGUMENTS** in `product-codebase/` — **Figma-first**. The spec is the
behavioural contract; it is thin on visuals **by design** (it *references* a Figma frame, it does not
transcribe layout). So the frame is the **visual source of truth** — you build to it, not to your
imagination. Building UI from the spec markdown alone is the exact mistake this loop exists to stop.

1. **Read the intent.** The spec `product-context/specs/$ARGUMENTS.md` (**read-only**), plus
   `product-codebase/CLAUDE.md` and the relevant existing code. For a `SPRINT-<slice>` manifest,
   run **`scripts/plan-tasks <slice> --status`** and work the **frontier** — the first tasks whose
   `After` entries are all evidenced: library tasks first, then screens in the manifest's frozen
   `## Build order`. A contiguous run of `∥` rows is safe to parallelise (separate worktrees).
   **Reference the driving task key** (`SPEC-<area>-<n>:AC-NN`, or `lib:<slug>` for a library
   component) in each commit body beside the spec id — status derivation reads those references; a commit without its key is invisible to the
   board. On a **revised** manifest (`version:` > 1), start from `scripts/plan-tasks <slice>
   --delta`: implement **added**, re-verify **invalidated** (the existing test proves the old
   wording), and clean up after **removed**. A manifest without a `## Build order` section
   (pre-revision vintage) falls back to walking-skeleton order as before.
2. **Branch:** `git -C product-codebase switch -c spec/$ARGUMENTS`.
3. **Build each screen with the `implement-screen` skill.** It opens the Figma frame first (no
   resolvable frame pointer → stop and switch to Design), grows the code library through
   `design-component-library` for any missing part, composes the screen from the library, and
   produces the parity diff. Never hand-write screen markup from the ACs.
4. **Implement only what the spec sanctions, test-first, with the `tdd` skill:** seams agreed
   against the ACs (`codebase-design` for the module shape), then one failing test and the
   minimal code to pass it, slice by slice. For server-mutating operations, consume the spec's
   offline-write class and idempotency guard. If the spec is wrong or incomplete, including a red
   test that shows the spec itself is wrong, stop and switch to the Design harness to amend it.
5. **Verify.** Every AC has a legibly named test (`test-author` helps) and the full suite is
   green. A failure you cannot explain, or parity drift that neither a token re-sync nor a frame
   fix accounts for, goes to the `diagnosing-bugs` skill.
6. **Commit** to the codebase repo with Conventional Commits that **reference $ARGUMENTS** in the body.
7. **PR** linking $ARGUMENTS, with the per-screen frame-vs-running-screen parity diffs attached
   (`code-reviewer` sub-agent can pre-review — two-axis: Spec ∥ Standards).
   **A human gates the merge** — never self-merge.

$ARGUMENTS
