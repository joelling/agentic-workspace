# Content Strategy

> **Design role** | Mode: `design-content` | Method SSOT — change it through `workflow-update`.

## Why this matters

Every UI element contains text — labels, messages, errors, empty states, help text. Without a content
strategy, different screens use different terms for the same concept, error messages are inconsistent,
and button labels are vague. Content strategy ensures the product speaks with one voice and one vocabulary.

## The mental model

You are defining how the product talks to its users. Two dimensions: **voice** (the product's
consistent personality — always the same) and **tone** (how the voice shifts by context — success is
encouraging, errors are calm and actionable, destructive actions are cautious). And one source of
truth: the **terminology guide** — every concept has one canonical label, documented once, used everywhere.

## Inputs (read-only where in research/requirements)

- `research/user-models/personas/`, `.../archetypes/` — content adapts to audience expertise
- `product-context/design/interaction/error-strategy.md` — error messages need content
- `product-context/design/interaction/state-inventory.md` — empty/loading/error states need content
- `research/domain-glossary.md` — terminology source of truth

## Upstream sync

**On entry:** run `scripts/sync-status`; report and classify changes; re-process the delta. **On
completion:** bump provenance; report stale downstream (accessibility, canvas, figma-component).

## Process

**0. Check upstream + grounding.** Terminology traces to the domain glossary; tone to personas.

**1. Define voice and tone.** Copy the `voice-tone` template to
`product-context/design/content/voice-tone.md` if absent. It pre-seeds context rows (Success, Error,
Warning, Onboarding, Critical, Neutral) and the voice-adjective format. Fill voice adjectives and a
tone description per context.

**2. Build the terminology guide.** Per concept: canonical label, abbreviation, terms to never use,
role-specific display. Formatting conventions for dates, times, numbers, names, status labels.

**3. Create microcopy patterns.** Copy the `microcopy-patterns` template if absent. It pre-seeds
structural rules (buttons, form fields, validation, empty states, status). Fill project copy examples.

**4. Write content templates.** Copy the `content-templates` template if absent. It pre-seeds the type
inventory (notification, confirmation dialog, help text, timestamp logic) with schemas. Fill examples.

## Aggregated requirements view (reconciliation)

The source toolchain pushed terminology and acceptance-criteria language into a generated BRD
spreadsheet. This workspace has **no BRD**: the canonical, UI-agnostic requirements view lives in
`product-context/requirements/` (read-only to Design). So **cite** the terminology guide from specs
and align acceptance-criteria language to canonical terms — do not generate a separate value-of-list
artefact, and do not run a BRD generator (retired; see `harnesses/PORT-AUDIT.md`).

## Outputs

| File | Type | Contains |
|---|---|---|
| `product-context/design/content/voice-tone.md` | hybrid template | context rows pre-seeded; adjectives + tone filled |
| `product-context/design/content/terminology.md` | synthesis | canonical terms, formatting, abbreviation rules |
| `product-context/design/content/microcopy-patterns.md` | hybrid template | structural rules pre-seeded; copy examples filled |
| `product-context/design/content/content-templates.md` | hybrid template | type inventory with schemas pre-seeded; examples filled |

## Rules

- Every label and message uses terminology from `terminology.md`. No ad-hoc naming.
- Error messages follow [what happened] + [what to do]. Never show raw error codes.
- Button labels are specific verbs ("Save changes" not "OK").
- Placeholder text is for examples, not labels.
- Content is role-appropriate — document per-role variations explicitly.
- Sentence case everywhere unless documented otherwise.

## Feeds into

- **Figma Components** — TEXT properties use these patterns
- **[Canvas → Spec](13-canvas.md)** — exact labels and messages per screen
- **[Accessibility](10-accessibility.md)** — content affects screen-reader announcements
