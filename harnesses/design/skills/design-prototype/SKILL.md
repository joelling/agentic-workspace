---
name: design-prototype
description: >
  Builds a coded design-validation prototype from Figma screens, specs, and the story map.
  Technology-agnostic — adapts to the project's chosen stack. Canvas briefs/specs define intent,
  Figma defines visuals (via figma-screen-compose), the prototype makes it interactive. Includes
  drift detection and bidirectional sync with Figma and the spec. Triggers on: "prototype", "code
  prototype", "build prototype", "interactive prototype", "wire flows", "make it interactive",
  "coded prototype", "prototype this", "bring to life", or when Figma screens are ready to become a
  running, interactive experience. When the Develop harness's code-side library is bootstrapped,
  consume its published code components + Style-Dictionary token build via figma-mapping.json;
  otherwise fall back to ad-hoc HTML/CSS and flag the gap so the code library is triggered.
---

# Coded Prototype — Making Designs Interactive

> **Required reading:** before any Figma read via MCP, follow `_figma-api-rules.md` wherever it
> touches the plugin API. The prototype itself is plain project code.
>
> **Write-scope.** All prototype outputs land under `product-context/design/prototype/`. That covers
> the code, the manifest, and the drift log. The spec at `product-context/specs/` is read-only, with
> one exception: you may append a proposed edit, as a commented block, for an improvement the
> prototype discovered. `requirements/` and `research/` are read-only.

> **Quick reference**
> - **Purpose:** translate Figma screens into a running, interactive prototype with drift detection.
> - **Inputs:** specs, Figma screens (MCP), the story map / walking skeleton, the interaction model (hard deps).
> - **Outputs:** prototype code, manifest, drift log → `product-context/design/prototype/`.
> - **Hard rules:** spec authoritative for intent; Figma authoritative for visuals; walking skeleton first.
> - **Common mistake:** building screens without checking the spec first. The spec is the contract, not Figma alone.

## Purpose

Translate Figma screens into a running, interactive prototype that can be navigated, tested, and
validated. The mode is technology-agnostic: it adapts to the project's chosen stack. Its job is to
prove the design works as an experience, not just as static screens.

> **Scope note.** A **design-validation** prototype is throwaway-grade code built to prove the
> experience. That is what this mode produces. It is *not* the production codebase, which is the
> Develop harness's `product-codebase`, driven by approved specs. When the Develop harness's
> code-side library exists, consume it. Never let this prototype become the de-facto production
> build.

---

## Position in the Develop loop

One of three nodes in the per-sprint sync loop:

```
Spec (canvas brief) ◄──sync──► Figma Screens ◄──sync──► Prototype
     ▲                                                      │
     └────────────────── sync ───────────────────────────────┘
```

- **Spec** owns intent (structure, content, accessibility, behaviour).
- **Figma Screens** own visual execution (layout, components, tokens).
- **Prototype** owns interaction fidelity (flows, transitions, responsive behaviour).

---

## Dependency check

### Hard dependencies (block if missing)

| Required | Provides | Check |
|---|---|---|
| Spec / canvas brief | Per-screen contract | `product-context/specs/SPEC-<area>-<n>.md` exists |
| Figma screens | Visual reference | Figma MCP connection live, screens built |
| Walking skeleton | Flow order | `product-context/requirements/stories/story-map.md` (walking-skeleton section) exists |
| Interaction model | Behavioural specs | `product-context/design/interaction/interaction-model.md` exists |

### Soft dependencies (used if available)

- `product-context/requirements/stories/release-slices.md` — scope boundaries
- `product-context/design/interaction/behavioral-spec.md` — given/when/then detail
- `product-context/design/interaction/error-strategy.md` — error-handling patterns
- `product-context/design/accessibility/keyboard-nav-plan.md` — keyboard navigation
- `product-context/design/content/microcopy-patterns.md` — dynamic-content patterns
- `product-context/design/figma/composition-logs/{ScreenID}_composition-log.md` — read alongside
  Figma + spec for "why this layout" disambiguation when spec and Figma do not fully agree

---

## Upstream sync (step 0)

Before starting:

0. **Value alignment check.** If `product-context/research/value-framework.md` exists, verify that
   this mode's outputs trace to a vision element, driver, or lever recorded there. If an output
   cannot connect to a documented user need or value lever, question whether it belongs. If no value
   framework exists, proceed, but flag any output whose purpose is unclear.
1. Run `scripts/sync-status` to detect provenance/version drift across `product-context`.
2. Compare recorded upstream versions against current artefact files.
3. If upstream changed, report what changed (additive / corrective / structural) and ask the
   designer: re-process or proceed?
4. If re-processing, update incrementally. Process the delta rather than rebuilding from scratch.

After completing:

1. Add or increment `<!-- artifact: ... -->` provenance headers on all changed output files.
2. Report which downstream modes are now potentially stale.

```bash
scripts/sync-status          # on entry — staleness sweep over product-context
scripts/sync-traceability    # confirm research → requirement → spec → prototype chain
```

---

## Workflow

### Step 1 — Technology selection and scaffold

Choose a stack appropriate for the project. The process does not prescribe one, and any framework is
acceptable. The usual candidates trade off like this:

| Stack | What it buys you |
|---|---|
| vanilla HTML/CSS/JS | simplest |
| React/Next.js | closest to production |
| Svelte/Vue | lightweight |

Scaffold in `product-context/design/prototype/`. Copy `templates/prototype-manifest.tpl.md` →
`product-context/design/prototype/manifest.md` and `templates/drift-log.tpl.md` →
`product-context/design/prototype/drift-log.md` if those files do not already exist.

> If the Develop harness's code-side library is bootstrapped, consume its published code components
> and its Style-Dictionary token build through the `figma-mapping.json` bridge. That bridge is
> referenced here, not built here. Otherwise fall back to ad-hoc HTML/CSS and flag the gap, so that
> the code library is triggered.

### Step 2 — Build screen by screen

For each screen in scope (following spec priority):

1. Read the spec for structure, content, components, states, and a11y.
2. Capture a Figma screenshot via MCP, as the visual reference.
3. Inspect the Figma components via MCP for exact values, properties, and variants.
4. Implement the screen, matching the spec's layout, content hierarchy, and component inventory.
5. Apply visual tokens: colours, spacing, and typography from the spec's visual specification.
6. Implement all states defined in the spec, such as empty, loading, populated, and error.
7. Update the manifest with the screen-to-file mapping and the sync hash.

### Step 3 — Wire flows

The walking skeleton is the primary flow, so wire it first. Then:

- Connect the screens, with navigation matching the IA navigation model.
- Implement the transitions and micro-interactions from the interaction model.
- Wire the behavioural specs (given/when/then) as interactive behaviours.
- Add secondary flows from the story map, in release-slice priority order.

### Step 4 — Validate

Per screen:

- Check the acceptance criteria from the spec.
- Verify that keyboard navigation matches the a11y specification.
- Test responsive behaviour at the spec's breakpoints.
- Verify that all states render.
- Run the walking-skeleton flow end-to-end.

### Step 5 — Sync check

Run drift detection (below). Resolve flagged drifts before marking the screen complete.

---

## Sync rules

### Change classification

| Change type | Examples | Behaviour |
|---|---|---|
| Content/label | Button text, error message, placeholder | **Auto-sync** all three nodes |
| State change | New empty state, removed loading state | **Auto-sync** all three nodes |
| Visual tweak | Colour, spacing, radius, font size | **Auto-sync** Figma → Prototype. Spec notes delta. |
| Structural | New section, reordered layout, new/removed component | **Flag drift.** The designer approves, and the spec updates first. |

### Drift detection process

1. **Figma → Prototype:** capture a Figma screenshot via MCP, compare against the prototype render. Flag visual discrepancies.
2. **Spec → Prototype:** check all components, states, content strings in the spec exist in the prototype. Flag missing/extra.
3. **Prototype → Spec:** if the prototype evolved, because interaction improvements were discovered
   while prototyping, flag the additions that need to flow back. They go on the spec as a proposed
   commented block, never an auto-edit.
4. **Token value drift (Code ↔ Figma):** compare the CSS custom-property values in the prototype
   against the Figma variable values. Extract the CSS variables, for example
   `--color-bg-primary: #001729`. Query the Figma variables via MCP. Flag any mismatch with a
   `[TOKEN-DRIFT]` tag. Two causes are common: a designer updated a Figma token without updating
   code, or a developer changed CSS without updating Figma. To resolve, determine which source is
   authoritative, then sync the other.

### Drift log

Log all drifts to `product-context/design/prototype/drift-log.md`:

```markdown
## Drift Log

| Date | Source | Type | Description | Resolution |
|---|---|---|---|---|
| [date] | [which node changed] | [auto-sync/structural] | [what changed] | [auto-applied/approved/pending] |
```

### Sync hash

Each screen in the manifest carries a sync hash. When any node changes, hashes are compared.
Mismatches trigger drift detection.

---

## Outputs

| File | What it contains |
|---|---|
| `product-context/design/prototype/manifest.md` | Screen-to-file mapping, tech stack, sync hashes, build/run instructions `[schema template]` |
| `product-context/design/prototype/drift-log.md` | Record of detected drifts and resolutions `[schema template]` |
| `product-context/design/prototype/[project files]` | The prototype source code |

### Manifest format

```markdown
# Prototype Manifest

## Tech stack
- Framework / Build / Run / Preview

## Screen mapping
| Screen | Spec | Figma page | Prototype file | Sync hash |
|--------|------|------------|----------------|-----------|

## Flow mapping
| Flow | Story IDs | Screens (in order) |
|------|-----------|-------------------|
| Walking skeleton | [IDs] | [screen list] |
```

---

## Create — provenance & ClawVault overlay

Every output carries a provenance header on first write and a delta-bump on re-processing:

```
<!-- artifact: product-context/design/prototype/manifest.md | mode: design-prototype | updated: <DATE> | evidence: SPEC-<area>-<n>@vN -->
```

Stable-ID references in the manifest and the drift log also appear as `[[wikilinks]]` on the same
line. Those references are `SPEC-<area>-<n>`, story `DS-NNN`, and `DRIFT-NNN`. The plain ID is the
foreign key that `scripts/sync-traceability` reads, and the wikilink is the edge that
`scripts/clawvault-index` walks. Create parent dirs on first write.

---

## Rules

- **Technology is chosen by the project, not by this process.** This skill defines the workflow; the
  project decides the stack.
- **The spec is authoritative for intent.** If the prototype diverges, either update the spec or
  revert the prototype. A structural change to the spec needs designer approval.
- **Figma is authoritative for visual execution.** The prototype matches Figma's output. The one
  exception is a prototype-discovered improvement that has been approved to flow back.
- **Prototype improvements flow upstream.** Capture them in the drift log. Once approved, propagate
  them back to the spec and to Figma, as a proposed commented block, never an auto-edit.
- **Wire the walking skeleton first**, always ahead of secondary flows.
- **Every prototype screen traces to a spec.** Do not build a screen without one. The single
  exception is a clearly labelled exploratory spike.
- **Keep the manifest current.** Update it after every screen addition and after every sync
  resolution.

---

## Split-review note

> Drift-sync logic may become complex enough to be worth invoking on its own. That happens when, for
> example, designers routinely run sync checks without building new screens. If it does, evaluate
> extracting a separate `design-prototype-sync` skill. The two reasons to split are independent
> re-invocation and isolating the blast radius of a failure.

---

## Output checklist

- [ ] `product-context/design/prototype/manifest.md` — all screen mappings + sync hashes `[schema template]`
- [ ] `product-context/design/prototype/drift-log.md` — all drifts logged and resolved `[schema template]`
- [ ] Walking-skeleton flow works end-to-end
- [ ] All screens match their specs (content, states, components)
- [ ] All screens visually match their Figma implementations
- [ ] Keyboard navigation works per a11y specification
- [ ] Responsive behaviour verified at defined breakpoints
