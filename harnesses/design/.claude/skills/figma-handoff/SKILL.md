---
name: figma-handoff
description: >
  Detects and harmonizes work created or edited by a human designer directly in Figma, outside the
  AI-assisted workflow. Analyzes intent, identifies component and variable candidates, and
  integrates the work into the design system. Use at the start of any session where a designer has
  been working independently, or when untracked elements are detected. Triggers on: "designer
  handoff", "harmonize", "what changed in figma", "designer made changes", "integrate designer
  work", "sync designer edits", "new elements in figma", "detect changes", "human edits", "review
  figma changes", or when figma-connect detects untracked modifications. Second sub-skill of the
  design-screen-compose umbrella (per-sprint working-file detection); routes new components and
  token requests to design-foundation-library's parking-lot intake queue.
---

# Designer Handoff — Detect and Harmonize

> **Write-scope.** Findings and harmonization actions land only in
> `product-context/design/figma/` (composition logs) and, on the component/token path, as `draft`
> intake rows in `product-context/design/foundation-library/inventory.md`. Proposed spec edits are
> written as commented blocks at the end of the spec — never auto-applied.

When a human designer creates or edits elements in Figma outside the AI-assisted workflow, those
changes must be detected, analyzed, and integrated. This skill bridges freeform design exploration
and systematic design-system management.

---

## When to run

- **Every session start** (after `figma-connect`): quick scan for changes since last session.
- **On demand**: when the designer says they've been working in Figma.
- **After `figma-connect` detects changes**: when the connection check reveals modified pages.

---

## Detection process

### Step 1 — Capture current state

1. `figma_get_design_changes` — detect modifications since last session.
2. `figma_take_screenshot` on each modified page.
3. `figma_get_file_data` for structural analysis of changed pages.
4. Compare against the last known state (composition-log sync hashes, inventory records).

### Step 2 — Classify changes

| Classification | Meaning | Example |
|---|---|---|
| **New element** | Didn't exist before | New frame, text block, shape |
| **Modified element** | Existing element, changed properties | Colour changed, text edited, resized |
| **New component** | Designer created a component | New component in layers panel |
| **Modified component** | Existing component edited | Variant added, property changed |
| **New page** | A new page was added | New screen page |
| **Structural change** | Layout or hierarchy changed | Frames reordered, sections added/removed |
| **Override on logged composition** | Designer modified an instance placed by `figma-screen-compose` | Cross-reference the screen's composition log; route per the rules below |

**Override on logged composition — routing:** cross-reference
`product-context/design/figma/composition-logs/{ScreenID}_composition-log.md`. Decide:
- (a) **Promote to spec edit** — propose as a commented-out block at the end of the spec MD; designer reviews;
- (b) **Promote to composition rule** — surface to `design-governance` if the override repeats across screens;
- (c) **Accept as one-off** — record in the composition log so future re-runs do not undo it.

### Step 3 — Analyze intent

For each change, determine the designer's likely intent:

1. **Component candidate?** — reused or reusable? Follows a pattern that should be componentized?
2. **Hardcoded values?** — raw colours, spacing, or radius instead of variables?
3. **Naming conventions?** — page, layer, and component names.
4. **Affects the token system?** — new colours, spacing, or type styles not in the current token set.
5. **Conflicts with existing components?** — similar to an existing component but different enough to be intentional.

### Step 4 — Report findings

```
## Handoff Analysis — [Date]

### Changes detected
- [Page]: [N] new elements, [N] modified elements

### Component candidates
- [Element name] → suggested as [Category/ComponentName]
  - Reason: [why it should be a component]
  - Hardcoded values: [list any]
  - Suggested tokens: [token bindings needed]

### Token gaps
- [New colour/spacing/value] not in current token system
  - Suggested token: [collection/path]
  - Closest existing: [nearest match]

### Naming issues
- [Element] doesn't follow convention → suggested: [corrected name]

### Conflicts
- [Element] is similar to existing [Component] — intentional variant or duplicate?

### Recommended actions
1. [Action items in priority order]
```

---

## Harmonization process

After the designer reviews findings and approves actions:

### For component candidates
1. Hand to `figma-component` for each approved element (via `design-foundation-library` intake).
2. Ensure all variables are bound (no hardcoded values).
3. Add an inventory entry via `figma-inventory`.

### For token gaps
1. Hand to `figma-tokens` to add new tokens to the appropriate collection.
2. Follow the alias-chain rule — primitive first, then semantic if needed.
3. Rebind the designer's elements to the new tokens.

### For naming issues
1. Rename elements via `figma_rename_node`.
2. Update page names if needed.

### For structural changes
1. Check spec/brief alignment — does the change match or contradict the spec?
2. If it extends the spec, flag for a spec update (proposed commented block).
3. If it contradicts the spec, discuss with the designer before proceeding.

---

## Integration with other skills

| Skill | How handoff interacts |
|---|---|
| `figma-connect` | Handoff scan runs after the connection is confirmed |
| `figma-tokens` | New token gaps are resolved via the tokens skill |
| `figma-component` | Component candidates are created via the component skill |
| `figma-inventory` | All detected assets get inventory entries |
| `figma-audit` | Post-harmonization audit confirms compliance |
| `design-canvas` (spec authoring) | Structural changes may require a spec update (proposed, not auto-applied) |

---

## Rules

- **Never overwrite designer work without approval.** Present findings, get confirmation, then act.
- **Preserve designer intent.** The goal is harmonization, not enforcement — if a designer
  intentionally broke a convention, understand why before correcting.
- **Hardcoded values are always flagged**, but the designer decides whether to tokenize them.
- **New components from designer work follow the same lifecycle** — draft → staged → audited → published.
- **Document everything.** Every harmonization action is logged in the inventory Notes field.
