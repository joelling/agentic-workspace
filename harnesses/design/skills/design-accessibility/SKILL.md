---
name: design-accessibility
description: >
  Defines accessibility requirements and patterns — WCAG compliance target, ARIA patterns per
  component, keyboard navigation plans, colour-contrast audits, screen-reader specs — so
  accessibility is built in from the start, not retrofitted. Creates artefacts into
  product-context/design/accessibility/. Triggers on: "accessibility", "a11y", "WCAG", "screen
  reader", "keyboard navigation", "contrast", "ARIA", "assistive technology", "tab order", "focus
  management", "alt text", "colour blind", or when ensuring the design meets accessibility
  standards. Reads visual/interaction/IA; feeds the spec's accessibility section.
---

# Accessibility — built in, not bolted on

> **Write-scope.** Writes only to `product-context/design/accessibility/`. The patterns here feed
> the **spec's** accessibility section and downstream component descriptions. WCAG AA is a
> workspace non-negotiable — every role honours it.

## Dependency check

Soft inputs (warn if missing, don't block):

- `product-context/design/foundation-library/FOUNDATION.md` (+ Figma variables) — colour roles to audit for contrast
- `product-context/design/interaction/interaction-model.md` — interactions need keyboard equivalents
- `requirements/ia/navigation-model.md` — navigation needs a keyboard plan (read-only)

## Step 0 — ground & check staleness

1. **Traceability check.** Accessibility requirements trace to the WCAG target and to the
   interactions/visuals they cover. Flag any gap rather than inventing a pattern.
2. **Staleness sweep.** Run `scripts/sync-status`. If upstream changed, report the delta and ask:
   re-process or proceed? Process the delta incrementally.

## Workflow

### Step 1 — requirements definition

Copy `templates/a11y-requirements.tpl.md` →
`product-context/design/accessibility/accessibility-requirements.md` if it does not exist. The
template pre-seeds the WCAG 2.1 AA target, AT support matrix, keyboard requirements, focus-management
standards, contrast minimums, and motion rules. Fill the PROJECT-SPECIFIC section with domain or
regulatory additions (e.g. EN 301 549, Section 508).

### Step 2 — colour-contrast audit

Audit every colour combination from the visual spec: text on background (4.5:1 normal, 3:1 large),
UI elements on background (3:1). Flag failures with suggested fixes. Verify the
**colour-independence** rule — no information conveyed by colour alone; always pair with text, icon,
or pattern. Create `product-context/design/accessibility/color-contrast-audit.md`.

> If the audit reveals failures, **hand them back to `design-visual`** for colour adjustment before
> the spec proceeds — don't quietly accept a sub-AA combination.

### Step 3 — ARIA patterns

Copy `templates/aria-reference.tpl.md` →
`product-context/design/accessibility/aria-reference.md` if it does not exist — a static reference,
no customization. Then create `product-context/design/accessibility/aria-application.md` mapping
each component in the project's set to its: role, states, properties, keyboard behaviour, focus
management, and screen-reader announcement.

### Step 4 — keyboard navigation plan

Define global shortcuts; per-screen tab order; focus-management rules (modal open/close, inline
error on submit, new content loaded, page navigation, toast). Create
`product-context/design/accessibility/keyboard-nav-plan.md`.

### Step 5 — screen-reader specs

For each screen, document exactly what AT users hear: navigation order (role + announcement),
landmarks, dynamic announcements (`aria-live` + timing), and touch-target sizes (44×44px min). Create
`product-context/design/accessibility/screen-reader-specs/<screen-name>-sr-spec.md`. These feed
`figma-component` (component descriptions) and the spec's accessibility section.

## Create — paths & provenance

Stamp a provenance header on first write; bump the delta on re-processing:

```
<!-- artifact: product-context/design/accessibility/color-contrast-audit.md | mode: design-accessibility | updated: <DATE> | evidence: color-rationale.md@vN -->
```

Create parent dirs on first write. Never write outside `product-context/design/**`.

## Bridge to the spec & to Figma

| A11y artefact | Consumed by | How |
|---|---|---|
| Contrast audit | Develop token build | may require adjusting primitive colour values |
| ARIA patterns | `figma-component`, spec §Accessibility | component descriptions include ARIA roles |
| Focus management | `figma-component` | focus-state variant required for interactive components |
| Keyboard nav / SR specs | spec §Accessibility | tab order + announcements per screen |

## Output checklist

- [ ] `product-context/design/accessibility/accessibility-requirements.md` — WCAG target, AT matrix `[pure template]`
- [ ] `product-context/design/accessibility/color-contrast-audit.md` — all combos tested, failures flagged `[synthesis]`
- [ ] `product-context/design/accessibility/aria-reference.md` — static ARIA role reference `[pure template]`
- [ ] `product-context/design/accessibility/aria-application.md` — per-component ARIA mapping `[synthesis]`
- [ ] `product-context/design/accessibility/keyboard-nav-plan.md` — tab order, focus, shortcuts `[synthesis]`
- [ ] `product-context/design/accessibility/screen-reader-specs/` — per-screen SR specs `[synthesis]`

## Rules

- WCAG AA is the minimum. Never lower the target without explicit user approval.
- Colour is never the only indicator of meaning — always pair with text, icon, or pattern.
- Every interactive element is keyboard-operable. No mouse-only interactions.
- Focus is visible at all times — never hide the focus indicator.
- Modal dialogs trap focus (Tab cycles within, not behind).
- Dynamic-content announcements use `aria-live="polite"` by default, `assertive` only for errors or time-sensitive alerts.
- Contrast failures go back to `design-visual` for adjustment before the spec proceeds.
