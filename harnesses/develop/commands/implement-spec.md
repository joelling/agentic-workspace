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
   **Reference the driving task key** (`SPEC-<area>-<n>:AC-NN`) in each commit body beside the spec
   id — status derivation reads those references; a commit without its key is invisible to the
   board. On a **revised** manifest (`version:` > 1), start from `scripts/plan-tasks <slice>
   --delta`: implement **added**, re-verify **invalidated** (the existing test proves the old
   wording), and clean up after **removed**. A manifest without a `## Build order` section
   (pre-revision vintage) falls back to walking-skeleton order as before.
2. **Branch:** `git -C product-codebase switch -c spec/$ARGUMENTS`.
3. **For every screen the spec builds, run `implement-screen`** (chapter
   [`process/19-implement-screen.md`](../process/19-implement-screen.md)) — **do not** hand-write
   screen markup from the ACs:
   1. **Resolve + screenshot the Figma frame** (canonical name + `node-id` from the spec /
      `screen-inventory.md` `figma-readiness` row) via figma-console.
      **No resolvable frame pointer → STOP and switch to Design** to set it (asymmetry rule). This
      screenshot is what you build and
      diff against.
   2. **Bottom-up: confirm the code library covers the frame.** Every part the frame uses — atom/
      molecule **and illustration/custom graphic** — must exist in the code library first
      (`src/design-system/components/`, `src/design-system/assets/`). Missing one →
      **grow the library via `design-component-library`** (add the component, or
      **export the graphic from Figma as SVG**;
      never fabricate or inline-redraw), then continue.
   3. **Compose the screen** from library components + assets to match the frame — with
      **construction parity**: same tokens (every value token-bound, no raw hex/px), same
      components, the same
      `parent → child → grandchild` container model (spacing bound to the six semantic spacing tokens;
      distribution by `flex-grow` + align, never spacer elements), same exported illustrations.
   4. **Parity check (mandatory to produce, advisory verdict):** serve the screen (`/dev` or
      `/s/SCR-xxx`), screenshot it at the frame's device size, diff it
      **against the frame screenshot**, log a `src/screens/parity-ledger.md` entry, and attach both
      screenshots to the
      PR. Resolve drift consciously (fix in code; token drift → `design-component-library` re-sync;
      frame wrong → flag to Design). Never ship drift silently.
4. **Implement only what the spec sanctions — test-first.** Work the red→green loop of
   [`process/21-tdd.md`](../process/21-tdd.md): for each AC, a failing test at a pre-agreed seam
   (seams confirmed against the ACs; vocabulary from
   [`process/20-codebase-design.md`](../process/20-codebase-design.md)) → the minimal
   implementation to green, one vertical slice at a time; refactoring waits for review. For
   server-mutating ops, consume the spec's offline-write class + RPC-idempotency guard — don't
   reinvent them. If the spec is wrong or incomplete (including a missing frame pointer, or a red
   test that reveals the spec itself is wrong),
   **stop and switch to the Design harness to amend it** — do not silently diverge in code.
5. **Tests close, they don't start.** By here every AC already has its legibly-named test from
   the red→green loop (`test-author` sub-agent assists); verify the AC→test mapping is complete
   and run the full project suite. An unexplained failure — or step-3.4 parity drift the standard
   routes don't account for — runs the diagnosis loop
   ([`process/22-diagnosing-bugs.md`](../process/22-diagnosing-bugs.md)).
6. **Commit** to the codebase repo with Conventional Commits that **reference $ARGUMENTS** in the body.
7. **PR** linking $ARGUMENTS, with the per-screen frame-vs-running-screen parity diffs attached
   (`code-reviewer` sub-agent can pre-review — two-axis: Spec ∥ Standards).
   **A human gates the merge** — never self-merge.

$ARGUMENTS
