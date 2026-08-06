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

> **Required reading.** Before any `figma_execute` call, follow `_figma-api-rules.md`.
>
> **Write-scope.** Status corrections land in
> `product-context/design/foundation-library/inventory.md`. Drift entries land in
> `product-context/design/prototype/drift-log.md`.

Run this before library migrations, periodically during active design, or whenever something looks
off. The goal is zero violations in a healthy Figma file.

> **The audit-skill split.** Three skills share the audit work, and each one covers a different
> layer. This skill covers the Figma-mechanical checks: tokens, auto-layout, components and
> inventory. The 10-heuristic UX evaluation lives in `design-validation`. Cross-role semantic health
> lives in `design-lint`, which means orphans, staleness, principle violations and traceability. The
> three complement each other, and their scopes do not overlap.

---

## Audit tools

- `figma_audit_design_system` — primary audit tool
- `figma_lint_design` — secondary linter for specific rule violations
- `figma_get_variables` — verify token coverage
- `figma_take_screenshot` — visual verification at start and end

---

## Audit checklist

### Check 1 — Hardcoded colours

A fill or stroke is a violation when it is bound to neither a `color_{context}/{role}` variable in
02_Colour Tokens nor a `Colour Styles/...` style in 01_Colour Styles. Fix one by rebinding it to the
correct semantic token. Primitives are never applied directly. Reach them through a semantic token
or a component token.

### Check 2 — Hardcoded spacing

A padding or gap value is a violation when it does not reference a `spacing_size_{N}` variable in
03_Spacing. Fix one by rebinding it to the closest spacing token. A value of `0` is acceptable where
the zero is intentional.

### Check 3 — Hardcoded border radius

A corner radius is a violation when it does not reference `radius-tokens/radius_{component}` or
`radius-semantic/{role}` in 09_Radius. Fix one by mapping the value to the correct radius token and
rebinding it.

### Check 4 — Non-auto-layout frames

Look for frames that use absolute positioning. Fix one by converting it to auto-layout, then binding
its padding and gap to tokens. Intentional absolute overlays are the exception, such as tooltips,
floating badges and fixed nav. Document each of those with an annotation.

### Check 5 — Detached components

Look for instances that have been detached from their master. Fix one by re-linking it, which means
deleting it and re-instantiating it. Where the detachment was intentional, convert the result back
into a proper new component instead. This check has no exceptions, because detachment breaks
single-source-of-truth.

### Check 6 — Missing component properties

Look for components that carry no properties at all: no boolean, no text, no instance-swap and no
variant property. Fix one by adding the properties it needs. At minimum, interactive states become
variants and toggleable elements become booleans. Very simple static components such as dividers and
spacers may legitimately have none.

### Check 7 — Hidden component publishing

Look for components whose name starts with `.` or `_` and which are showing as published
unintentionally. Fix this by making sure hidden names start with `.`, because Figma then excludes
them from publishing automatically.

### Check 8 — Orphan inventory entries

An orphan entry is an inventory row for a component that no longer exists in the file. Find them by
cross-referencing `product-context/design/foundation-library/inventory.md` against the components
actually present. Fix each one by marking the entry `removed`, with the date and the reason.

### Check 9 — Ghost components

A ghost component is a component that exists in the file but has no inventory entry. Fix each one by
adding the missing entry, with a status set by where the component sits. The working page means
`draft`, the Parking Lot means `staged`, and the library means `published`.

### Check 10 — Lifecycle consistency

Look for inventory statuses that do not match the component's actual location. Fix one by updating
the status to match. Where a component appears to have moved without the proper workflow, flag it
for investigation instead.

### Check 10a — Composition log sync

A composition log is an append-only record of the component instances placed on a screen. Each
screen has one, at
`product-context/design/figma/composition-logs/{ScreenID}_composition-log.md`. Audit the Figma
screens against that log, and against the spec's acceptance criteria. For each screen, read its
composition log and diff it against the current Figma nodes. Flag two kinds of mismatch. An instance
that is absent from the composition log is untracked composition. A log entry with no corresponding
current node is a stale log.

### Check 11 — Completeness Audit

This check verifies, per screen, that the built Figma screen covers everything the spec specifies.
For each screen, locate its spec in `product-context/specs/`. Then verify every row below.

| Category | What to check |
|---|---|
| Information hierarchy | Primary content is visually dominant |
| Information hierarchy | Secondary content is reachable within one interaction |
| Information hierarchy | Tertiary content is placed deliberately |
| Interaction completeness | All states from the state inventory are built, at minimum empty, loading, populated and error |
| Interaction completeness | All behavioural actions have visible affordances |
| Visual consistency | Zero hardcoded values |
| Visual consistency | All component instances are used, with none detached and none re-created |
| Visual consistency | Naming matches convention |
| Content accuracy | Labels match the terminology guide |
| Content accuracy | Error messages follow content strategy |
| Content accuracy | Empty-state copy is present and correct |
| Accessibility | Contrast passes WCAG AA |
| Accessibility | Focus indicators are visible |
| Accessibility | No state is signalled by colour alone |
| Accessibility | Non-text content has accessible labels |
| Story coverage | Every `DS-NNN` in the spec's traceability block is addressed by ≥1 element or interaction |
| Story coverage | No features without a story trace |

Document each gap as a completeness finding. Gaps between a spec and Figma must be reconciled before
specs are marked final.

Two conditions bound this check. If no spec exists for the current page, skip Check 11 and note that
the completeness audit cannot run. UX heuristic evaluation is not part of this skill, so route that
work to `design-validation`.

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

| Priority | Violation | Why it ranks here |
|---|---|---|
| 1 | Detached components | Highest risk, because they break update propagation |
| 2 | Hardcoded colours | Most visible in theming and dark mode |
| 3 | Non-auto-layout frames | Breaks responsive resizing |
| 4 | Hardcoded spacing and radius | Affects consistency |
| 5 | Completeness gaps | Reconcile with specs before marking screens final |
| 6 | Missing component properties | Affects usability |

---

## Pre-library-migration audit (stricter, zero-tolerance)

Before a library migration, the audit runs to a stricter standard. Every item below must hold.

- All 11 checks pass before migration starts.
- No hardcoded values remain. Every value has a token.
- No detached components remain. Each one is relinked or recreated.
- All completeness gaps are reconciled with specs.
- Intentional exceptions are documented with an annotation component.
- Run `design-validation` separately for the heuristic evaluation before migration. Resolve the
  violations it reports, or explicitly accept them.

---

## Develop-loop drift check

While auditing, also check for drift between the Figma screens and both their specs and the
prototype. Drift here means the two have diverged since they were last in step.

1. **Spec → Figma alignment.** For each screen that has a spec, verify that its components, states
   and content strings match. Flag any mismatch.
2. **Figma → Prototype alignment.** Where a prototype exists at
   `product-context/design/prototype/manifest.md`, check that the Figma screens and the prototype
   screens are in sync, using the manifest's sync hashes.
3. **Log drifts.** Add every drift you detect to `product-context/design/prototype/drift-log.md` for
   resolution.
