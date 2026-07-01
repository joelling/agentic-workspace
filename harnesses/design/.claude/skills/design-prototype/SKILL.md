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

> **Required reading:** before any Figma read via MCP, follow `_figma-api-rules.md` where it touches
> the plugin API; the prototype itself is plain project code.
> **Write-scope.** All prototype outputs (code, manifest, drift log) land under
> `product-context/design/prototype/`. The spec (`product-context/specs/`) is read-only except the
> proposed-edit append (commented block) for prototype-discovered improvements. `requirements/` and
> `research/` are read-only.

> **Quick reference**
> - **Purpose:** translate Figma screens into a running, interactive prototype with drift detection.
> - **Inputs:** specs, Figma screens (MCP), the story map / walking skeleton, the interaction model (hard deps).
> - **Outputs:** prototype code, manifest, drift log → `product-context/design/prototype/`.
> - **Hard rules:** spec authoritative for intent; Figma authoritative for visuals; walking skeleton first.
> - **Common mistake:** building screens without checking the spec first — the spec is the contract, not Figma alone.

## Purpose

Translate Figma screens into a running, interactive prototype that can be navigated, tested, and
validated. Technology-agnostic — it adapts to the project's chosen stack. Its job is to prove the
design works as an experience, not just as static screens.

> **Scope note.** This is a **design-validation** prototype — throwaway-grade, proving the
> experience. It is *not* the production codebase (that is the Develop harness's `product-codebase`,
> driven by approved specs). When the Develop harness's code-side library exists, consume it; never
> let this prototype become the de-facto production build.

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

0. **Value alignment check.** If `product-context/research/value-framework.md` exists, verify this
   mode's outputs trace to a vision element, driver, or lever there. If an output can't connect to a
   documented user need or value lever, question whether it belongs. If no value framework exists,
   proceed — but flag outputs whose purpose is unclear.
1. Run `scripts/sync-status` to detect provenance/version drift across `product-context`.
2. Compare recorded upstream versions against current artefact files.
3. If upstream changed, report what changed (additive / corrective / structural) and ask the
   designer: re-process or proceed?
4. If re-processing, update incrementally — process the delta, don't rebuild from scratch.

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

Choose a stack appropriate for the project (vanilla HTML/CSS/JS — simplest; React/Next.js — closest
to production; Svelte/Vue — lightweight; any framework — the process doesn't prescribe). Scaffold in
`product-context/design/prototype/`. Copy `templates/prototype-manifest.tpl.md` →
`product-context/design/prototype/manifest.md` and `templates/drift-log.tpl.md` →
`product-context/design/prototype/drift-log.md` if those files do not already exist.

> If the Develop harness's code-side library is bootstrapped, consume its published code components +
> Style-Dictionary token build via the `figma-mapping.json` bridge (referenced, not built here).
> Otherwise fall back to ad-hoc HTML/CSS and **flag the gap** so the code library is triggered.

### Step 2 — Build screen by screen

For each screen in scope (following spec priority):

1. **Read the spec** — structure, content, components, states, a11y.
2. **Capture a Figma screenshot** via MCP — visual reference.
3. **Inspect Figma components** via MCP — exact values, properties, variants.
4. **Implement the screen** — match the spec's layout, content hierarchy, component inventory.
5. **Apply visual tokens** — colours, spacing, typography from the spec's visual specification.
6. **Implement all states** — empty, loading, populated, error, etc. as defined in the spec.
7. **Update the manifest** — add the screen-to-file mapping and sync hash.

### Step 3 — Wire flows

Using the walking skeleton as the primary flow: connect screens (navigation matching the IA
navigation model); implement transitions/micro-interactions from the interaction model; wire
behavioural specs (given/when/then) as interactive behaviours; add secondary flows from the story map
in release-slice priority order.

### Step 4 — Validate

Per screen: check acceptance criteria from the spec; verify keyboard navigation matches the a11y
specification; test responsive behaviour at the spec's breakpoints; verify all states render; run the
walking-skeleton flow end-to-end.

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
| Structural | New section, reordered layout, new/removed component | **Flag drift** — designer approves, spec updates first |

### Drift detection process

1. **Figma → Prototype:** capture a Figma screenshot via MCP, compare against the prototype render. Flag visual discrepancies.
2. **Spec → Prototype:** check all components, states, content strings in the spec exist in the prototype. Flag missing/extra.
3. **Prototype → Spec:** if the prototype evolved (interaction improvements discovered while
   prototyping), flag additions that need to flow back — as a proposed commented block on the spec,
   never an auto-edit.
4. **Token value drift (Code ↔ Figma):** compare CSS custom-property values in the prototype against
   Figma variable values. Extract CSS variables (e.g. `--color-bg-primary: #001729`), query Figma
   variables via MCP, flag mismatches with a `[TOKEN-DRIFT]` tag. Common causes: designer updated a
   Figma token without updating code, or a developer changed CSS without updating Figma. Resolution:
   determine which source is authoritative, then sync the other.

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

Stable-ID references in the manifest/drift-log (`SPEC-<area>-<n>`, story `DS-NNN`, `DRIFT-NNN`) also
appear as `[[wikilinks]]` on the same line — plain ID is the foreign key for `scripts/sync-traceability`,
the wikilink is the edge `scripts/clawvault-index` walks. Create parent dirs on first write.

---

## Rules

- **Technology is a project decision, not a process decision.** This skill defines workflow, not stack.
- **The spec is authoritative for intent.** If the prototype diverges, either update the spec
  (designer approval for structural changes) or revert the prototype.
- **Figma is authoritative for visual execution.** The prototype matches Figma's output — unless a
  prototype-discovered improvement is approved to flow back.
- **Prototype improvements flow upstream** — captured in the drift log and, once approved, propagated
  back to the spec and Figma (as a proposed commented block, never an auto-edit).
- **Walking skeleton first.** Always wire it before secondary flows.
- **Every prototype screen traces to a spec.** No screen without a spec (except clearly labelled
  exploratory spikes).
- **Manifest stays current.** Update after every screen addition or sync resolution.

---

## Split-review note

> If drift-sync logic becomes complex enough for independent re-invocation — e.g. designers
> routinely run sync checks without building new screens — evaluate extracting a separate
> `design-prototype-sync` skill (independent re-invocation, failure-blast-radius isolation).

---

## Output checklist

- [ ] `product-context/design/prototype/manifest.md` — all screen mappings + sync hashes `[schema template]`
- [ ] `product-context/design/prototype/drift-log.md` — all drifts logged and resolved `[schema template]`
- [ ] Walking-skeleton flow works end-to-end
- [ ] All screens match their specs (content, states, components)
- [ ] All screens visually match their Figma implementations
- [ ] Keyboard navigation works per a11y specification
- [ ] Responsive behaviour verified at defined breakpoints
