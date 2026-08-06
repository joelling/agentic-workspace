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

# Accessibility

Write the accessibility requirements while the design is being made, and let them shape it. Do
not add them to a design that is already finished. Retrofitting costs more, and it usually
produces a worse result for the people who need it most.

**Assistive technology**, abbreviated AT, is the software or hardware someone uses to operate a
product. A screen reader, a switch device, and voice control are all examples.

> **Write-scope.** This mode writes only to `product-context/design/accessibility/`. What you
> produce here feeds two places: the accessibility section of the spec, and the component
> descriptions downstream of it. WCAG AA is a workspace non-negotiable, which means every role
> honours it and no role may trade it away.

## Dependency check

Check for three **soft inputs**. A soft input is one you warn about when it is missing, and then
carry on. A missing soft input never blocks the work.

| Soft input | Why this mode wants it |
|---|---|
| `product-context/design/foundation-library/FOUNDATION.md`, plus the Figma variables | it holds the colour roles to audit for contrast |
| `product-context/design/interaction/interaction-model.md` | every interaction needs a keyboard equivalent |
| `requirements/ia/navigation-model.md`, which is read-only to this role | navigation needs a keyboard plan |

## Step 0 — ground the work and check staleness

1. **Traceability check.** Every accessibility requirement traces back to two things: the WCAG
   target, and the interaction or visual that it covers. Where that trace does not exist, flag
   the gap. Never invent a pattern to fill it.
2. **Staleness sweep.** Run `scripts/sync-status`. If an upstream artefact has changed, report
   the delta and ask whether to re-process or to proceed. Process the delta incrementally.

## Workflow

### Step 1 — define the requirements

Copy `templates/a11y-requirements.tpl.md` to
`product-context/design/accessibility/accessibility-requirements.md`, if that file does not
already exist.

The template arrives pre-seeded with six things: the WCAG 2.1 AA target, the AT support matrix,
keyboard requirements, focus-management standards, contrast minimums, and motion rules. The
**AT support matrix** is the table that records which assistive technologies the product
supports, on which platform and browser, and at what level.

Fill in the PROJECT-SPECIFIC section with any domain or regulatory additions. EN 301 549 and
Section 508 are two examples of what belongs there.

### Step 2 — audit colour contrast

Audit every colour combination in the visual spec against these minimums.

| Combination | Minimum contrast ratio |
|---|---|
| Normal text on background | 4.5:1 |
| Large text on background | 3:1 |
| UI elements on background | 3:1 |

Flag every failure, and suggest a fix alongside it.

Then verify the **colour-independence** rule. Colour independence means that no information is
carried by colour alone. Always pair a colour with text, an icon, or a pattern.

Write the result to `product-context/design/accessibility/color-contrast-audit.md`.

> Where the audit finds failures, hand them back to `design-visual` for colour adjustment before
> the spec proceeds. Never quietly accept a combination that falls below AA.

### Step 3 — define the ARIA patterns

Copy `templates/aria-reference.tpl.md` to
`product-context/design/accessibility/aria-reference.md`, if that file does not already exist.
This one is a static reference. Leave it exactly as it arrives, because it needs no
customization.

Then create `product-context/design/accessibility/aria-application.md`. Map every component in
the project's component set to six things:

- its role
- its states
- its properties
- its keyboard behaviour
- its focus management
- its screen-reader announcement

### Step 4 — plan keyboard navigation

Create `product-context/design/accessibility/keyboard-nav-plan.md`. It covers three things:

- the global shortcuts
- the tab order, per screen
- the focus-management rules

The focus-management rules cover five events: a modal opening or closing, an inline error
appearing on submit, new content loading, page navigation, and a toast.

### Step 5 — write the screen-reader specs

For each screen, document exactly what AT users hear. That means four things:

- the navigation order, giving the role and the announcement at each stop
- the landmarks
- the dynamic announcements, giving the `aria-live` setting and the timing
- the touch-target sizes, which are 44×44px at minimum

Write each one to
`product-context/design/accessibility/screen-reader-specs/<screen-name>-sr-spec.md`.

These specs feed two consumers. `figma-component` uses them in its component descriptions, and
the accessibility section of the spec draws on them directly.

## Create — paths and provenance

Stamp a **provenance header** on the first write of any artefact. A provenance header is the
comment line that records what the artefact is, which mode produced it, when it was last
updated, and which upstream evidence it derives from. Bump the delta on every re-processing.

```
<!-- artifact: product-context/design/accessibility/color-contrast-audit.md | mode: design-accessibility | updated: <DATE> | evidence: color-rationale.md@vN -->
```

Create parent directories on the first write. Never write outside `product-context/design/**`.

## Bridge to the spec and to Figma

In the table below, a11y is the usual abbreviation for accessibility.

| A11y artefact | Consumed by | How |
|---|---|---|
| Contrast audit | Develop token build | may require adjusting primitive colour values |
| ARIA patterns | `figma-component`, spec §Accessibility | component descriptions include ARIA roles |
| Focus management | `figma-component` | focus-state variant required for interactive components |
| Keyboard nav plan | spec §Accessibility | tab order per screen |
| SR specs | spec §Accessibility | announcements per screen |

## Output checklist

Each item carries a type tag. `[pure template]` means the file is copied from a template rather
than composed, and only its project-specific section is filled in. `[synthesis]` means you
compose the content yourself from the inputs.

- [ ] `product-context/design/accessibility/accessibility-requirements.md` — WCAG target, AT matrix `[pure template]`
- [ ] `product-context/design/accessibility/color-contrast-audit.md` — all combos tested, failures flagged `[synthesis]`
- [ ] `product-context/design/accessibility/aria-reference.md` — static ARIA role reference `[pure template]`
- [ ] `product-context/design/accessibility/aria-application.md` — per-component ARIA mapping `[synthesis]`
- [ ] `product-context/design/accessibility/keyboard-nav-plan.md` — tab order, focus, shortcuts `[synthesis]`
- [ ] `product-context/design/accessibility/screen-reader-specs/` — per-screen SR specs `[synthesis]`

## Rules

- WCAG AA is the minimum. Never lower the target without explicit user approval.
- Colour is never the only indicator of meaning. Always pair it with text, an icon, or a pattern.
- Every interactive element is keyboard-operable. There are no mouse-only interactions.
- Focus is visible at all times. Never hide the focus indicator.
- Modal dialogs trap focus. Tab cycles within the dialog, and never reaches what sits behind it.
- Dynamic-content announcements use `aria-live="polite"` by default. Use `assertive` only for errors or time-sensitive alerts.
- Contrast failures go back to `design-visual` for adjustment before the spec proceeds.
