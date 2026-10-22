---
name: design-accessibility
description: >
  Builds accessibility in from the start: the WCAG AA target, a colour-contrast audit, ARIA
  patterns per component, the keyboard and focus plan, and per-screen screen-reader specs. Feeds
  the spec's accessibility section. Triggers on: "accessibility", "WCAG", "contrast audit",
  "keyboard navigation", "focus order", "screen reader", "ARIA".
---

# Accessibility — designed in, never retrofitted

> **Design role.** Writes `design/accessibility/`. Run **Before you write** and **Close out** in the
> Design role rules (always loaded). Why: chapter
> [`10-accessibility.md`](../../process/10-accessibility.md).

Ask of every decision: can someone use this without seeing it, without hearing it, without a mouse,
or without processing it quickly? **Assistive technology** (AT) is what they use instead: a screen
reader, a switch device, voice control.

## Hard rules

- **WCAG AA is the floor** for every role. Never lower it without explicit human approval.
- **Colour never carries meaning alone**; pair it with text, an icon or a pattern.
- **Everything interactive works by keyboard.** No mouse-only interaction.
- **Focus is always visible**, and a modal traps it: Tab cycles inside the dialog.
- **Announcements are `aria-live="polite"`**; `assertive` only for errors and time-critical alerts.
- **A contrast failure goes back to `design-visual`** before the spec proceeds; never accept a
  combination below AA.
- **Touch targets are at least 44×44 px.**

## Inputs

`design/foundation-library/FOUNDATION.md` and the Figma variables (the colour roles),
`design/interaction/interaction-model.md` (each interaction needs a keyboard equivalent) and
`requirements/ia/navigation-model.md` (read-only; navigation needs a keyboard plan).

## Workflow

1. **Requirements.** Copy [`templates/a11y-requirements.tpl.md`](templates/a11y-requirements.tpl.md)
   to `accessibility-requirements.md` if absent. It seeds the WCAG 2.1 AA target, the AT support
   matrix (which AT, on which platform and browser, at what level), keyboard, focus, contrast and
   motion rules. Add domain or regulatory requirements, such as EN 301 549 or Section 508.
2. **Contrast audit** in `color-contrast-audit.md`. Test every combination: normal text at 4.5:1,
   large text at 3:1, UI elements at 3:1. Flag each failure with a fix, and check that no
   information depends on colour alone.
3. **ARIA.** Copy [`templates/aria-reference.tpl.md`](templates/aria-reference.tpl.md) to
   `aria-reference.md` unchanged. Then write `aria-application.md`: for every component, its role,
   states, properties, keyboard behaviour, focus management and announcement.
4. **Keyboard plan** in `keyboard-nav-plan.md`: global shortcuts, tab order per screen, and focus
   rules for a modal opening and closing, an inline error on submit, new content loading, page
   navigation and a toast.
5. **Screen-reader specs** in `screen-reader-specs/<screen>-sr-spec.md`: the reading order with the
   role and announcement at each stop, the landmarks, dynamic announcements with their `aria-live`
   setting and timing, and touch-target sizes.

*Done when* every colour combination is audited, every component has its ARIA mapping, and every
screen in scope has a tab order and a screen-reader spec.

## What uses it

| Artefact | Used by |
|---|---|
| Contrast audit | `design-visual`, and Develop's token build if a value must change |
| ARIA mapping, focus rules | component descriptions and focus-state variants in Figma |
| Keyboard plan, screen-reader specs | the spec's Accessibility section |
