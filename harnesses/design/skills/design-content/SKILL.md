---
name: design-content
description: >
  Defines the words in the product: voice and tone, the terminology guide, microcopy patterns
  for buttons, fields, errors and empty states, and content templates. Feeds the spec's content
  and component text. Triggers on: "voice and tone", "terminology", "microcopy", "error message
  wording", "button labels", "what should this say". Not for how a screen behaves
  (design-interaction).
---

# Content strategy — one voice, one vocabulary

> **Design role.** Writes `design/content/`. Run **Before you write** and **Close out** in the
> Design role rules (always loaded). Why: chapter [`09-content.md`](../../process/09-content.md).

**Voice** is the product's personality and never changes. **Tone** is how that voice shifts with
context: encouraging on success, calm and actionable on errors, careful before destructive actions.

## Hard rules

- **Every label and message uses `terminology.md`.** No ad-hoc names.
- **Errors say what happened and what to do.** Never a raw error code.
- **Buttons are specific verbs**: "Save changes", not "OK"; "Delete record", not "Remove".
- **Placeholders show examples**; a placeholder is never a field's only label.
- **Per-role wording is documented**, for example clinical against administrative language.
- **Sentence case**, unless a documented reason says otherwise.
- **Specs cite the terminology guide** and align acceptance-criteria wording to its terms.

## Inputs (read-only where outside `design/`)

`research/domain-glossary.md` (the source of terms), `research/user-models/personas/` and
`behavioral-archetypes.md` (expertise and tone), and `design/interaction/error-strategy.md` and
`state-inventory.md` (the errors and states that need words).

## Workflow

1. **Voice and tone.** Copy [`templates/voice-tone.tpl.md`](templates/voice-tone.tpl.md) to
   `voice-tone.md` if absent; it seeds the contexts (success, error, warning, onboarding, critical,
   neutral). Fill in the voice adjectives, what each means, and the tone for each context.
2. **Terminology guide** in `terminology.md`: for each concept, the canonical label, its
   abbreviation, the terms never to use, and how it shows per role. Then the formats for dates,
   times, numbers, names and status labels, and the abbreviation rules.
3. **Microcopy patterns.** Copy [`templates/microcopy-patterns.tpl.md`](templates/microcopy-patterns.tpl.md)
   to `microcopy-patterns.md` if absent; it seeds the rules for buttons, fields, validation, empty
   states and status. Fill in project examples under each rule.
4. **Content templates.** Copy [`templates/content-templates.tpl.md`](templates/content-templates.tpl.md)
   to `content-templates.md` if absent; it seeds notifications, confirmation dialogs, help text and
   timestamps. Fill in project examples.

*Done when* every concept the specs use has a terminology entry, and every error and empty state in
the state inventory has its copy pattern.

## What uses it

| Artefact | Used by |
|---|---|
| Microcopy patterns, empty-state and error copy | component text properties; the spec's Content and Behaviour sections |
| Terminology | every label in design, Figma and the specs |
