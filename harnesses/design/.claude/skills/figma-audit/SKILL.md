---
name: figma-audit
description: >
  Figma-mechanical audit. Checks a Figma file for design-system violations: hardcoded values,
  missing variable bindings, non-auto-layout frames, detached components, inventory/lifecycle drift,
  and publishing issues. Also runs a completeness audit (spec → screen verification). Use before
  library migrations or for in-file QA. Triggers on: "figma audit", "design QA", "check file", "find
  hardcoded values", "check for non-components", "check auto-layout", "design system check", "before
  library mode", "validate tokens", "clean up", "screen completeness", "check screens against specs",
  or any time a component is acting unexpectedly. Run before every library migration. Sub-skill of
  design-foundation-library (Phase B health check across the DLS files).
---

# Figma Audit — File Health Check

> **Required reading:** before any `figma_execute` call, follow `_figma-api-rules.md`.
> **Write-scope:** status corrections land in
> `product-context/design/foundation-library/inventory.md`; drift entries in
> `product-context/design/prototype/drift-log.md`.

Run this before library migrations, periodically during active design, or whenever something looks
off. The goal is zero violations in a healthy Figma file.

> **Scope note — audit-skill split.** This skill covers Figma-**mechanical** checks (tokens,
> auto-layout, components, inventory). Nielsen-10 heuristic evaluation lives in `design-validation`.
> Cross-role semantic health (orphans, staleness, principle violations, traceability) lives in
> `design-lint`. All three are complementary, not overlapping.

---

## Audit tools

- `figma_audit_design_system` — primary audit tool
- `figma_lint_design` — secondary linter for specific rule violations
- `figma_get_variables` — verify token coverage
- `figma_take_screenshot` — visual verification at start and end

---

## Audit checklist

### Check 1 — Hardcoded colours
**What**: any fill or stroke not bound to a `color_{context}/{role}` variable (02_Colour Tokens) or a
`Colour Styles/...` style (01_Colour Styles). **Fix**: rebind to the correct semantic token.
**Rule**: primitives are never applied directly — go through semantic or component tokens.

### Check 2 — Hardcoded spacing
**What**: padding/gap not referencing a `spacing_size_{N}` variable (03_Spacing). **Fix**: rebind to
the closest spacing token. **Note**: `0` is acceptable if intentionally zero.

### Check 3 — Hardcoded border radius
**What**: corner radius not referencing `radius-tokens/radius_{component}` or `radius-semantic/{role}`
(09_Radius). **Fix**: map to the correct radius token and rebind.

### Check 4 — Non-auto-layout frames
**What**: frames using absolute positioning. **Fix**: convert to auto-layout, then bind padding/gap
to tokens. **Exceptions**: intentional absolute overlays (tooltips, floating badges, fixed nav) —
document with an annotation.

### Check 5 — Detached components
**What**: instances detached from their master. **Fix**: re-link (delete and re-instantiate) or, if
detachment was intentional, convert back into a proper new component. **No exceptions** — detachment
breaks single-source-of-truth.

### Check 6 — Missing component properties
**What**: components with no properties (no boolean/text/instance-swap/variant). **Fix**: add
appropriate properties — at minimum interactive states as variants, toggleable elements as booleans.
**Note**: very simple static components (dividers, spacers) may legitimately have none.

### Check 7 — Hidden component publishing
**What**: `.`/`_`-prefixed components unintentionally showing as published. **Fix**: ensure hidden
names start with `.` — Figma excludes them from publishing automatically.

### Check 8 — Orphan inventory entries
**What**: components in inventory that no longer exist in the file. **How**: cross-reference
`product-context/design/foundation-library/inventory.md` against actual components. **Fix**: mark
orphaned entries `removed` with date and reason.

### Check 9 — Ghost components
**What**: components in the file not in inventory. **Fix**: add missing entries with status based on
location (working page = `draft`, Parking Lot = `staged`, library = `published`).

### Check 10 — Lifecycle consistency
**What**: inventory status not matching actual location. **Fix**: update status to match, or flag for
investigation if a component moved without the proper workflow.

### Check 10a — Composition log sync
**What**: audit Figma screens against the composition log at
`product-context/design/figma/composition-logs/{ScreenID}_composition-log.md` and against the spec's
acceptance criteria. **How**: for each screen, read its composition log and diff against current
Figma nodes. **Fix**: flag any instance not in the composition log (untracked composition) and any
log entry with no corresponding current node (stale log).

### Check 11 — Completeness Audit
**What**: per-screen verification that the built Figma screen covers everything the spec specifies.
**How**: for each screen, locate its spec in `product-context/specs/`. Verify each category:

| Category | What to check |
|---|---|
| Information hierarchy | Primary content visually dominant; secondary within one interaction; tertiary deliberate |
| Interaction completeness | All states from the state inventory built (empty, loading, populated, error min); all behavioural actions have visible affordances |
| Visual consistency | Zero hardcoded values; all component instances used (no detached/re-created); naming matches convention |
| Content accuracy | Labels match the terminology guide; error messages follow content strategy; empty-state copy present and correct |
| Accessibility | Contrast passes WCAG AA; focus indicators visible; no colour-only state signals; non-text content has accessible labels |
| Story coverage | Every `DS-NNN` in the spec's traceability block is addressed by ≥1 element or interaction; no features without a story trace |

**Fix**: document each gap as a completeness finding. Spec → Figma gaps must be reconciled before
specs are marked final. **Skip condition**: if no spec exists for the current page, skip Check 11 and
note that the completeness audit cannot run. **Heuristic note**: Nielsen-10 / UX heuristic evaluation
is **not** part of this skill — route to `design-validation`.

---

## Audit output format

```
## Audit Results — [Page/File Name] — [Date]

### ✅ Passed
- [checks that passed]

### ⚠️ Issues Found
#### Hardcoded Colours (N found)
- [Layer name] → [current value] → [correct token]
#### Hardcoded Spacing (N found)
- [Layer name] → [current value] → [correct token]
#### Non-Auto-Layout Frames (N found)
- [Frame name] → [action taken]
#### Detached Components (N found)
- [Layer name] → [action taken]

### Fixes Applied
- [summary]

### Remaining Issues (requires manual attention)
- [anything not fixed automatically]

### Completeness Gaps (N found)
- [Category — Screen name] → [gap description] → [story reference if applicable]
```

---

## Fix priority order

1. **Detached components** — highest risk, breaks update propagation
2. **Hardcoded colours** — most visible in theming/dark mode
3. **Non-auto-layout frames** — breaks responsive resizing
4. **Hardcoded spacing/radius** — affects consistency
5. **Completeness gaps** — reconcile with specs before marking screens final
6. **Missing component properties** — affects usability

---

## Pre-library-migration audit (stricter, zero-tolerance)

- All 11 checks must pass before migration starts.
- No hardcoded values — every value has a token.
- No detached components — relinked or recreated.
- All completeness gaps reconciled with specs.
- Document intentional exceptions with an annotation component.
- Run `design-validation` separately for Nielsen heuristic evaluation before migration — resolve or
  explicitly accept violations there too.

---

## Develop-loop drift check

When auditing, also check drift between Figma screens and their specs / prototype:

1. **Spec → Figma alignment** — for each screen with a spec, verify components, states, and content
   strings match. Flag mismatches.
2. **Figma → Prototype alignment** — if a prototype exists
   (`product-context/design/prototype/manifest.md`), check Figma and prototype screens are in sync
   per the manifest's sync hashes.
3. **Log drifts** — add any detected drifts to `product-context/design/prototype/drift-log.md` for
   resolution.
