---
name: design-content
description: >
  Defines content strategy — voice and tone, microcopy patterns, terminology guide, content
  templates — so every text element is consistent, clear, and audience-appropriate before
  components are built. Creates artefacts into product-context/design/content/. Triggers on:
  "content strategy", "microcopy", "voice and tone", "terminology", "labels", "error messages",
  "empty state text", "button labels", "placeholder text", "help text", "content guidelines", or
  when deciding what text appears in any UI element. Reads research/requirements read-only; feeds
  the spec's content section and downstream TEXT properties.
---

# Content Strategy — voice, tone & microcopy

> **Write-scope.** Writes only to `product-context/design/content/`. `research/` and
> `requirements/` are read-only. Content decisions feed the **spec's** content section and the
> downstream component TEXT properties.

## Dependency check

Soft inputs (warn if missing, don't block) — read-only:

- `research/user-models/personas/` — content adapts to audience expertise
- `research/user-models/behavioral-archetypes.md` — archetype tensions inform terminology complexity and tone
- `product-context/design/interaction/error-strategy.md` — error messages need content
- `product-context/design/interaction/state-inventory.md` — empty/loading/error states need content
- `research/domain-glossary.md` — terminology source of truth

## Step 0 — ground & check staleness

1. **Traceability check.** Terminology traces to the domain glossary; tone traces to personas. If a
   content decision can't be grounded, question whether it belongs.
2. **Staleness sweep.** Run `scripts/sync-status`. If upstream changed, report the delta and ask:
   re-process or proceed? Process the delta incrementally.

## Workflow

### Step 1 — voice & tone

Copy `templates/voice-tone.tpl.md` → `product-context/design/content/voice-tone.md` if it does not
exist. The template pre-seeds context rows (Success, Error, Warning, Onboarding, Critical, Neutral)
and the voice-adjective format. Fill the PROJECT-SPECIFIC sections: voice adjectives, definitions,
and a tone description per context.

### Step 2 — terminology guide

For every concept: canonical label, abbreviation, terms to never use, role-specific display.
Define formatting conventions (dates, times, numbers, names, status labels) and abbreviation rules.
Create `product-context/design/content/terminology.md`. This is the single source of truth — every
label and message draws from it.

### Step 3 — microcopy patterns

Copy `templates/microcopy-patterns.tpl.md` → `product-context/design/content/microcopy-patterns.md`
if it does not exist. The template pre-seeds the structural rules (button labels, form fields,
validation, empty states, status). Fill the PROJECT-SPECIFIC copy examples beneath each rule, using
project terminology and the voice/tone above.

### Step 4 — content templates

Copy `templates/content-templates.tpl.md` → `product-context/design/content/content-templates.md`
if it does not exist. The template pre-seeds the type inventory (notification, confirmation dialog,
help text, timestamp logic) with schemas. Fill the PROJECT-SPECIFIC examples.

## Create — paths & provenance

Stamp a provenance header on first write; bump the delta on re-processing:

```
<!-- artifact: product-context/design/content/terminology.md | mode: design-content | updated: <DATE> | evidence: domain-glossary.md@vN, personas/@vN -->
```

Create parent dirs on first write. Never write outside `product-context/design/**`.

> **Aggregated requirements view.** The source toolchain pushed terminology + acceptance-criteria
> language into a generated BRD spreadsheet. This workspace has no BRD: the canonical,
> UI-agnostic requirements view lives in `product-context/requirements/` (read-only to Design). So
> **cite** the terminology guide from specs and align acceptance-criteria language to canonical
> terms — do not generate a separate value-of-list artefact.

## ClawVault overlay

Terminology and microcopy are cited by specs and by other design artefacts. Where a content artefact
references a stable ID (a `NOTIF-NNN`, a screen), add the `[[wikilink]]` adjacent to the plain ID so
`scripts/clawvault-index` can traverse it; the plain ID remains the foreign key.

## Bridge to the spec & to Figma

| Content artefact | Consumed by | How |
|---|---|---|
| Microcopy patterns | `figma-component`, spec §Content | TEXT props: label, placeholder, helperText |
| Empty-state content | `figma-component` | State/Empty content |
| Error messages | `figma-component`, spec §Behaviour | State/Error content |
| Terminology | all design + Figma work | canonical labels everywhere |

## Output checklist

- [ ] `product-context/design/content/voice-tone.md` — voice principles, tone by context `[hybrid template]`
- [ ] `product-context/design/content/terminology.md` — canonical terms, formatting, abbreviation rules `[synthesis]`
- [ ] `product-context/design/content/microcopy-patterns.md` — buttons, forms, validation, empty states, status `[hybrid template]`
- [ ] `product-context/design/content/content-templates.md` — notifications, dialogs, help text, timestamps `[hybrid template]`

## Rules

- Every label and text element uses terminology from `terminology.md`. No ad-hoc naming.
- Error messages follow [what happened] + [what to do]. Never show raw error codes.
- Button labels are specific verbs ("Save changes" not "OK", "Delete record" not "Remove").
- Placeholder text is for examples, not labels — never the only label.
- Content is role-appropriate — document per-role variations explicitly (e.g. clinical vs. administrative language).
- Sentence case everywhere unless there is a documented reason for Title Case.
