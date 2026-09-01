---
name: design-content
description: >
  Defines content strategy — voice and tone, microcopy patterns, terminology guide, content
  templates — so every text element is consistent, clear, and audience-appropriate before
  components are built. Creates artefacts into product-context/design/content/. Triggers on:
  "content strategy", "microcopy", "voice and tone", "terminology", "labels", "error messages",
  "empty state text", "button labels", "placeholder text", "help text", "content guidelines", or
  when deciding what text appears in any UI element. Reads research/requirements read-only; feeds
  the spec's content section and downstream text properties.
---

# Content Strategy — voice, tone & microcopy

> **Write-scope.** A write-scope is the set of paths a mode is allowed to write to. This mode
> writes only to `product-context/design/content/`. Both `research/` and `requirements/` are
> read-only here. Content decisions feed the **spec's** content section, and they feed the
> downstream component TEXT properties.

## Dependency check

The inputs below are soft. Warn when one is missing and carry on, rather than blocking the mode.
All of them are read-only.

- `research/user-models/personas/` — content adapts to audience expertise
- `research/user-models/behavioral-archetypes.md` — archetype tensions inform terminology complexity and tone
- `product-context/design/interaction/error-strategy.md` — error messages need content
- `product-context/design/interaction/state-inventory.md` — empty/loading/error states need content
- `research/domain-glossary.md` — terminology source of truth

## Step 0 — ground & check staleness

1. **Traceability check.** Terminology traces to the domain glossary, and tone traces to the
   personas. Where a content decision cannot be grounded in either, question whether it belongs.
2. **Staleness sweep.** Run `scripts/sync-status`. If upstream changed, report the delta and ask
   whether to re-process or to proceed. Process the delta incrementally.

## Workflow

### Step 1 — voice & tone

Voice is the product's consistent personality, which stays the same everywhere. Tone is how that
voice shifts by context: encouraging on success, calm and actionable on errors, cautious on
destructive actions.

Copy `templates/voice-tone.tpl.md` to `product-context/design/content/voice-tone.md` if that file
does not already exist. The template pre-seeds the context rows (Success, Error, Warning,
Onboarding, Critical, Neutral) and the voice-adjective format. Fill in the PROJECT-SPECIFIC
sections: the voice adjectives, their definitions, and a tone description per context.

### Step 2 — terminology guide

Record four things for every concept: the canonical label, the abbreviation, the terms to never
use, and the role-specific display. Then define the formatting conventions for dates, times,
numbers, names and status labels, along with the abbreviation rules.

Create `product-context/design/content/terminology.md`. It is the single source of truth for
naming. Every label and every message draws from it.

### Step 3 — microcopy patterns

Microcopy is the small functional text in a user interface: button labels, field hints,
validation messages and the like.

Copy `templates/microcopy-patterns.tpl.md` to
`product-context/design/content/microcopy-patterns.md` if that file does not already exist. The
template pre-seeds the structural rules covering button labels, form fields, validation, empty
states and status. Fill in the PROJECT-SPECIFIC copy examples beneath each rule, using the
project terminology and the voice and tone settled above.

### Step 4 — content templates

Copy `templates/content-templates.tpl.md` to
`product-context/design/content/content-templates.md` if that file does not already exist. The
template pre-seeds the type inventory, covering notifications, confirmation dialogs, help text
and timestamp logic, each with its schema. Fill in the PROJECT-SPECIFIC examples.

## Create — paths & provenance

A provenance header is the comment that records which upstream inputs an artefact derives from,
which is what makes staleness visible. Stamp one on first write, and bump the delta when you
re-process:

```
<!-- artifact: product-context/design/content/terminology.md | mode: design-content | updated: <DATE> | evidence: domain-glossary.md@vN, personas/@vN -->
```

Create parent directories on first write. Never write outside `product-context/design/**`.

> **Aggregated requirements view.** The source toolchain pushed terminology and
> acceptance-criteria language into a generated BRD spreadsheet, where BRD stands for business
> requirements document. This workspace has no BRD. The canonical, UI-agnostic requirements view
> lives in `product-context/requirements/`, which is read-only to Design. So **cite** the
> terminology guide from specs, and align acceptance-criteria language to the canonical terms. Do
> not generate a separate value-of-list artefact.

## ClawVault overlay

ClawVault is the graph index that lets one artefact be traversed from another. Terminology and
microcopy are cited by specs and by other design artefacts, so they need to be reachable through
it.

Where a content artefact references a stable ID, such as a `NOTIF-NNN` or a screen, add the
`[[wikilink]]` next to the plain ID so `scripts/clawvault-index` can traverse it. The plain ID
stays the foreign key.

## Bridge to the spec & to Figma

| Content artefact | Consumed by | How |
|---|---|---|
| Microcopy patterns | `figma-component`, spec §Content | TEXT props: label, placeholder, helperText |
| Empty-state content | `figma-component` | State/Empty content |
| Error messages | `figma-component`, spec §Behaviour | State/Error content |
| Terminology | all design + Figma work | canonical labels everywhere |

## Output checklist

The tag on each row records how that file is produced. A `[hybrid template]` starts from a
shipped template that you then fill in. A `[synthesis]` is written from scratch out of the
upstream inputs.

- [ ] `product-context/design/content/voice-tone.md` — voice principles, tone by context `[hybrid template]`
- [ ] `product-context/design/content/terminology.md` — canonical terms, formatting, abbreviation rules `[synthesis]`
- [ ] `product-context/design/content/microcopy-patterns.md` — buttons, forms, validation, empty states, status `[hybrid template]`
- [ ] `product-context/design/content/content-templates.md` — notifications, dialogs, help text, timestamps `[hybrid template]`

## Rules

- Every label and text element uses terminology from `terminology.md`. No ad-hoc naming.
- Error messages follow [what happened] + [what to do]. Never show raw error codes.
- Button labels are specific verbs: "Save changes" rather than "OK", and "Delete record" rather
  than "Remove".
- Placeholder text carries examples rather than labels. It is never the only label on a field.
- Content is role-appropriate. Document the per-role variations explicitly, for example clinical
  language against administrative language.
- Sentence case everywhere, unless there is a documented reason for Title Case.
