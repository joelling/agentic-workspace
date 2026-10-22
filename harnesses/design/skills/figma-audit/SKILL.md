---
name: figma-audit
description: >
  Checks a Figma file for design-system violations: hardcoded values, unbound variables, frames
  without auto-layout, detached components, and inventory drift. Run before every library
  migration. Triggers on: "figma audit", "find hardcoded values", "check auto-layout", "design
  system check", "before library mode". Not for checking a screen against its spec
  (design-validation).
---

# Figma Audit — File Health Check

> **Before the first `figma_execute`:** load the `figma-plugin-api` skill
> (`harnesses/design/skills/figma-plugin-api/SKILL.md`) and follow it.
>
> **Write-scope.** Status corrections land in
> `product-context/design/foundation-library/inventory.md`.

Run this before library migrations, periodically during active design, or whenever something looks
off. The goal is zero violations in a healthy Figma file.

> **The audit-skill split.** Three skills share the audit work, and each one covers a different
> layer. This skill covers the Figma-mechanical checks: tokens, auto-layout, components and
> inventory. The 10-heuristic UX evaluation lives in `design-validation`. Cross-role semantic health
> lives in `design-lint`, which means orphans, staleness, principle violations and traceability. The
> three complement each other, and their scopes do not overlap. Whether a built screen covers its
> spec is `design-validation`'s post-build review; drift between Figma and the prototype is
> `design-prototype`'s sync check.

---

## Audit tools

- `figma_audit_design_system` — primary audit tool
- `figma_lint_design` — secondary linter for specific rule violations
- `figma_get_variables` — verify token coverage
- `figma_take_screenshot` — visual verification at start and end

---

## Audit checklist

### Check 1 — Hardcoded colours

A fill or stroke is a violation when it is not bound to a `semantic/color/…` or `component/…`
variable (the `figma-tokens` schema). A raw hex, a `primitive/…` variable or a paint style counts as
hardcoded. Fix one by rebinding it to the correct semantic token: primitives are reached only
through a semantic or component token. The exception is an `Illustration/…` component, whose
`colorMode` variants use primitives or their paint styles (`figma-file-setup`).

### Check 2 — Hardcoded spacing

A padding or gap value is a violation when it is not bound to a `semantic/spacing/…` or
`component/…` variable. Fix one by rebinding it to the closest spacing token; on a screen frame, to
the layout token its role names. An unbound `0` is a violation too: a declared zero binds to
`semantic/spacing/none`.

### Check 3 — Hardcoded border radius

A corner radius is a violation when it is not bound to `component/{component}/radius` or a
`semantic/radius/…` variable. Fix one by mapping the value to the correct radius token and rebinding
it.

### Check 4 — Non-auto-layout frames

Look for frames that use absolute positioning. Fix one by converting it to auto-layout, then binding
its padding and gap to tokens. Intentional absolute overlays are the exception, such as tooltips,
floating badges and fixed nav. Document each of those with an annotation.

### Check 5 — Detached components

Look for instances that have been detached from their master. Fix one by re-linking it, which means
deleting it and re-instantiating it. Where the detachment was intentional, convert the result back
into a proper new component instead. This check has no exceptions, because detachment breaks
single-source-of-truth.

### Check 5a — Nesting

Check components against the nesting doctrine in `figma-component`'s
[`nesting.md`](../figma-component/nesting.md). Flag four things:

- a level built from raw frames or local copies where a published lower-level component exists;
- an instance on a screen with overrides on nested layers that no component property, slot or exposed
  nested instance covers (fix it in the component, then reset the override);
- a `.`-hidden component nested inside another hidden component;
- a variant set that grows one variant per content shape where a slot would do.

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
screens against that log. For each screen, read its
composition log and diff it against the current Figma nodes. Flag two kinds of mismatch. An instance
that is absent from the composition log is untracked composition. A log entry with no corresponding
current node is a stale log.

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
```

---

## Fix priority order

| Priority | Violation | Why it ranks here |
|---|---|---|
| 1 | Detached components | Highest risk, because they break update propagation |
| 1 | Nesting violations (Check 5a) | Same risk: a copy or a hidden-in-hidden chain stops updates |
| 2 | Hardcoded colours | Most visible in theming and dark mode |
| 3 | Non-auto-layout frames | Breaks responsive resizing |
| 4 | Hardcoded spacing and radius | Affects consistency |
| 5 | Missing component properties | Affects usability |

---

## Pre-library-migration audit (stricter, zero-tolerance)

Before a library migration, the audit runs to a stricter standard. Every item below must hold.

- Every check above passes before migration starts.
- No hardcoded values remain. Every value has a token.
- No detached components remain. Each one is relinked or recreated.
- Intentional exceptions are documented with an annotation component.
- Run `design-validation` separately, for the heuristic evaluation and the post-build review of the
  screens in scope. Resolve what it reports, or explicitly accept it.
