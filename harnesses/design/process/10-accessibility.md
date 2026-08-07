# Accessibility

> **Design role** | Mode: `design-accessibility` | Method SSOT — change it through `workflow-update`.

## Why this matters

Accessibility is not a layer you add at the end. It is a set of requirements that shape component
design, colour choices, keyboard behaviour, and content structure from the start. Retrofitting it is
expensive and often results in poor experiences for assistive-technology users.
**WCAG AA is a workspace non-negotiable** — every role honours it.

## The mental model

For every design decision, ask: "Can someone use this if they can't see it? Can't hear it? Can't use
a mouse? Can't process information quickly?" Accessibility means ensuring the answer is yes — through
semantic structure, keyboard operability, screen-reader announcements, and contrast.

## Inputs

- `product-context/design/foundation-library/FOUNDATION.md` (+ Figma variables) — colour roles to audit for contrast
- `product-context/design/interaction/interaction-model.md` — interactions need keyboard equivalents
- `requirements/ia/navigation-model.md` — navigation needs a keyboard plan (read-only)

## Upstream sync

**On entry:** run `scripts/sync-status`; report and classify changes; re-process the delta.
**On completion:** bump provenance; report stale downstream (canvas, token build, figma-component).

## Process

**0. Check upstream + grounding.** Each requirement traces to the WCAG target and the
interactions/visuals it covers.

**1. Define requirements.** Copy the `a11y-requirements` template to
`product-context/design/accessibility/accessibility-requirements.md` if absent. It pre-seeds the WCAG
2.1 AA target, AT support matrix, keyboard requirements, focus-management standards, contrast
minimums, and motion rules. Fill domain/regulatory additions (e.g. EN 301 549, Section 508).

**2. Audit colour contrast.** Test every combination: text on background (4.5:1 normal, 3:1 large), UI
on background (3:1). Flag failures with fixes. Verify the colour-independence rule — no information by
colour alone. If the audit reveals failures, **hand them back to `design-visual`** before the spec proceeds.

**3. Define ARIA patterns.** Copy the `aria-reference` template (static, no customization) to
`product-context/design/accessibility/aria-reference.md`. Then create `aria-application.md` mapping
each component to role, states, properties, keyboard, focus management, and SR announcement.

**4. Plan keyboard navigation.** Global shortcuts; per-screen tab order; focus-management rules (modal
open/close, inline error on submit, new content loaded, page navigation, toast).

**5. Screen-reader specs.** Per screen: navigation order, landmarks, dynamic announcements (`aria-live`
+ timing), touch-target sizes (44×44px min) → `screen-reader-specs/<screen>-sr-spec.md`.

## Outputs

| File | Type | Contains |
|---|---|---|
| `product-context/design/accessibility/accessibility-requirements.md` | pure template | WCAG target, AT matrix, focus standards; domain additions filled |
| `product-context/design/accessibility/color-contrast-audit.md` | synthesis | all combos tested, failures flagged |
| `product-context/design/accessibility/aria-reference.md` | pure template | static ARIA role reference |
| `product-context/design/accessibility/aria-application.md` | synthesis | per-component ARIA mapping |
| `product-context/design/accessibility/keyboard-nav-plan.md` | synthesis | tab order, focus, shortcuts |
| `product-context/design/accessibility/screen-reader-specs/` | synthesis | per-screen SR specs |

## Rules

- WCAG AA is the minimum. Never lower without explicit approval.
- Colour is never the only indicator of meaning.
- Every interactive element is keyboard-operable.
- Focus is visible at all times.
- Modal dialogs trap focus.
- Dynamic-content announcements use `aria-live="polite"` by default, `assertive` only for errors or time-sensitive alerts.
- Contrast failures go back to visual design before the spec proceeds.

## Feeds into

- **Token build (Develop)** — may require adjusting colour values
- **Figma Components** — ARIA roles, focus states, keyboard behaviour
- **[Canvas → Spec](13-canvas.md)** — tab order and ARIA landmarks per screen
