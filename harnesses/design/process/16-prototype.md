# Prototype

> **Design harness — per-sprint Develop loop** | Mode: `design-prototype`

## Why this matters

Figma screens show what a design looks like. A coded prototype shows what it *feels* like.
Transitions, responsive behaviour, real data flow, keyboard navigation, screen-reader announcements —
these can only be validated in a running environment. The prototype closes the gap between static
mockups and user testing.

This is a **design-validation** prototype — throwaway-grade, proving the experience. It is not the
production codebase; that is the Develop harness's `product-codebase`, driven by approved specs.

## The mental model

You are translating a visual blueprint into a living, interactive experience. The **spec** tells you
*what* each screen contains and *why*. The Figma screens show you *how it looks*. The story map tells
you *what order* users move through it. Your job is to make it real enough that someone can use it,
break it, and give feedback — without building production infrastructure.

## Position in the Develop loop

One of three nodes in the per-sprint sync loop:

```
Spec ◄──sync──► Figma Screens ◄──sync──► Prototype
   ▲                                         │
   └────────────────── sync ──────────────────┘
```

- **Spec** — intent, structure, content, accessibility (aggregated from upstream)
- **Figma Screens** — visual execution, layout, component implementation
- **Prototype** — interaction fidelity, flow validation, responsive behaviour

Changes propagate between all three. See **Sync rules** below.

## Inputs

| Artefact | What it provides | Path |
|---|---|---|
| Spec | Per-screen contract (structure, content, states, a11y, behaviour) | `product-context/specs/SPEC-<area>-<n>.md` |
| Figma screens | Visual reference via MCP (screenshot, inspect, component details) | Figma MCP tools |
| Walking skeleton | Flow order — which screens to wire first | `product-context/requirements/stories/story-map.md` |
| Story map + release slices | Scope — which stories are in this round | `product-context/requirements/stories/{story-map,release-slices}.md` |
| Interaction model | Behavioural specs (given/when/then) for wiring | `product-context/design/interaction/interaction-model.md` |
| Behavioural specs | Detailed interaction patterns | `product-context/design/interaction/behavioral-spec.md` |

## Upstream sync

The prototype consumes specs, Figma screens, and story/interaction artefacts. The per-sprint sync
loop handles drift between the three Develop nodes; the upstream sync protocol extends awareness to
changes in the specs' upstream sources.

**On entry:** run `scripts/sync-status` and compare recorded spec/upstream versions against current
files. If specs or their upstream sources changed since the last run: report what changed, which
prototype screens are affected, and severity; ask the designer to update affected screens or proceed;
if updating, revise only affected screens — don't rebuild.

**On completion:** update the prototype manifest with current sync hashes; report any drift discovered
during prototyping back to the spec (via the drift log, as a proposed commented block — never an
auto-edit).

## Process

**0. Check upstream sync** (above). On a first run, note which specs and Figma screens are available.

**1. Choose technology and scaffold.** Select a stack appropriate for the project (vanilla
HTML/CSS/JS, React, Next.js, Svelte, etc.). Technology-agnostic — what matters is that the prototype
can render screens, handle navigation, and respond to interactions. Scaffold in
`product-context/design/prototype/`. Copy `templates/prototype-manifest.tpl.md` →
`product-context/design/prototype/manifest.md` and `templates/drift-log.tpl.md` →
`product-context/design/prototype/drift-log.md` if those files do not already exist.

**2. Build screen by screen.** For each screen in scope: read the spec for structure, content, and
states; capture a Figma screenshot via MCP; implement the screen matching the spec's layout, content,
and component inventory; apply visual tokens (colours, spacing, typography) from the spec's visual
specification; implement all states defined in the spec (empty, loading, populated, error, …).

**3. Wire flows.** Using the walking skeleton as the primary flow and the story map for secondary
flows: connect screens with navigation matching the IA navigation model; implement transitions and
micro-interactions from the interaction model; wire behavioural specs (given/when/then) as
interactive behaviours.

**4. Validate against acceptance criteria.** Per screen: check the spec's acceptance criteria; verify
keyboard navigation matches the a11y specification; test responsive behaviour at the spec's
breakpoints; verify all states render.

**5. Sync check.** Run drift detection (below). Resolve any flagged drifts before considering the
screen complete.

## Outputs

| File | Type | What it contains |
|---|---|---|
| `product-context/design/prototype/manifest.md` | schema template | Screen-to-file mapping, tech stack, sync hashes, build/run instructions — schema from `templates/prototype-manifest.tpl.md` |
| `product-context/design/prototype/drift-log.md` | schema template | Record of detected drifts and resolutions — schema from `templates/drift-log.tpl.md` |
| `product-context/design/prototype/[project files]` | synthesis | The prototype source code |

## Sync rules

### Change classification

| Change type | Examples | Behaviour |
|---|---|---|
| Content/label | Button text, error message, placeholder | **Auto-sync** — propagate to all three nodes |
| State change | New empty state, removed loading state | **Auto-sync** — propagate to all three nodes |
| Visual tweak | Colour, spacing, radius, font size | **Auto-sync** — Figma → Prototype. Spec notes delta. |
| Structural | New section, reordered layout, added/removed component | **Flag drift** — designer approves direction, spec updates first, then propagates |

### Drift detection

1. **Figma → Prototype:** capture a Figma screenshot via MCP, compare against the prototype render. Flag visual discrepancies.
2. **Spec → Prototype:** check all components, states, and content strings in the spec exist in the prototype. Flag missing/extra.
3. **Prototype → Spec:** if the prototype evolved (interaction improvements discovered while prototyping), flag additions that need to flow back — as a proposed commented block on the spec, never an auto-edit.

Drifts are logged to `product-context/design/prototype/drift-log.md` with timestamp, source node,
change type, description, and resolution.

### Sync hash

Each screen entry in the manifest carries a sync hash — a fingerprint of the last-known aligned state
across all three nodes. When any node changes, the hash is compared; mismatches trigger drift
detection.

## Rules

- **Technology is a project decision, not a process decision.** This mode defines workflow, not stack.
- **The spec is authoritative for intent.** If the prototype diverges, update the spec (designer
  approval for structural changes) or revert the prototype.
- **Figma is authoritative for visual execution.** The prototype matches Figma's output — unless a
  prototype-discovered improvement is approved to flow back.
- **Prototype improvements flow upstream** — captured in the drift log and, once approved, propagated
  back to the spec and Figma.
- **Walking skeleton first.** Always wire it before secondary flows.
- **Every screen traces to a spec.** No prototype screen without a spec (except clearly labelled
  exploratory spikes).

## Feeds into

- **`design-validation`** — the prototype is the test subject for usability testing and heuristic evaluation
- **Spec** — prototype discoveries flow back as proposed spec edits (via the drift log)
- **Figma screens** — approved prototype improvements propagate to Figma
- **`design-component-library`** (Develop) — when the code-side library exists, the prototype consumes
  it via the `figma-mapping.json` bridge; absence of the library is a gap to flag, triggering its bootstrap
