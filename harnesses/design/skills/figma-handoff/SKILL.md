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
> written as commented blocks at the end of the spec. They are never auto-applied.

When a human designer creates or edits elements in Figma outside the AI-assisted workflow, those
changes must be detected, analyzed, and integrated. A **designer handoff** is that arrival of human
edits the workflow has not yet seen. **Harmonization** is the work of bringing those edits into line
with the design system afterwards. This skill bridges freeform design exploration and systematic
design-system management.

---

## When to run

- At every session start, once `figma-connect` has run. This is a quick scan for changes since the
  last session.
- On demand, when the designer says they have been working in Figma.
- After `figma-connect` detects changes, meaning the connection check revealed modified pages.

---

## Detection process

### Step 1 — Capture current state

1. Run `figma_get_design_changes` to detect modifications since the last session.
2. Run `figma_take_screenshot` on each modified page.
3. Run `figma_get_file_data` for structural analysis of the changed pages.
4. Compare against the last known state. That state is held in the composition-log sync hashes and
   the inventory records.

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

Routing an override on a logged composition works differently from the other classifications. First
cross-reference `product-context/design/figma/composition-logs/{ScreenID}_composition-log.md`. Then
decide between three routes:

| Route | What it means |
|---|---|
| Promote to spec edit | Propose it as a commented-out block at the end of the spec MD, which the designer then reviews. |
| Promote to composition rule | Surface it to `design-governance`, if the override repeats across screens. |
| Accept as one-off | Record it in the composition log, so that future re-runs do not undo it. |

### Step 3 — Analyze intent

For each change, determine the designer's likely intent:

1. Is it a component candidate? Ask whether it is reused or reusable, and whether it follows a
   pattern that should be componentized.
2. Does it carry hardcoded values, meaning raw colours, spacing, or radius instead of variables?
3. Does it follow the naming conventions? Check the page, layer, and component names.
4. Does it affect the token system? Look for new colours, spacing, or type styles that are not in
   the current token set.
5. Does it conflict with an existing component? It may be similar to one but different enough to be
   intentional.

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
2. Follow the alias-chain rule, which is that a token points at another token rather than holding a
   raw value. Add the primitive first, then the semantic token if one is needed.
3. Rebind the designer's elements to the new tokens.

### For naming issues
1. Rename elements via `figma_rename_node`.
2. Update page names if needed.

### For structural changes
1. Check alignment with the spec or brief. Does the change match the spec, or contradict it?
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

- Never overwrite designer work without approval. Present the findings, get confirmation, then act.
- Preserve the designer's intent. The goal is harmonization rather than enforcement. If a designer
  intentionally broke a convention, understand why before correcting it.
- Hardcoded values are always flagged. The designer then decides whether to tokenize them.
- New components from designer work follow the same lifecycle as any other: draft → staged →
  audited → published.
- Document everything. Every harmonization action is logged in the inventory Notes field.
