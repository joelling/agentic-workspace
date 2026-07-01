---
name: design-interaction
description: >
  Defines interaction models, state inventories, behavioural specs (given/when/then), error
  strategies, and feedback patterns for each screen — the "how it behaves" layer between a
  requirement and a spec. Creates artefacts into product-context/design/interaction/. Triggers
  on: "interaction design", "interaction model", "states", "behavioural spec", "error handling",
  "form behaviour", "state machine UI", "micro-interactions", "feedback patterns", "loading
  states", "empty states", or when deciding how a screen responds to user actions. Reads
  requirements (the stories/flows) read-only; feeds the spec's behaviour + acceptance criteria.
---

# Interaction Design — behavioural models & state inventory

> **Write-scope.** This mode writes only to `product-context/design/interaction/`. The
> behavioural specs and state inventories it produces are consumed by **specs**
> (`product-context/specs/SPEC-<area>-<n>.md`, authored by `design-canvas`) — they do not
> become specs themselves. `requirements/` and `research/` are read-only here.

## Dependency check

Soft inputs (warn if missing, don't block) — all read-only:

- `requirements/ia/screen-inventory.md` — what screens exist and their content
- `requirements/stories/story-map.md` — what interactions each screen must support
- `research/user-models/behavioral-archetypes.md` — archetype tensions inform state priorities and error strategy
- `requirements/ia/notifications.md` — the canonical `NOTIF-NNN` catalogue (reference by id, never inline copy)

## Step 0 — ground & check staleness

1. **Traceability check.** Every interaction spec must trace to a requirement (a story or a
   process-flow step) and, behind it, to research. If you cannot trace an interaction to an
   upstream requirement, **flag the gap** — do not invent the behaviour.
2. **Staleness sweep.** Run `scripts/sync-status` to detect provenance/version drift across
   `product-context`. If an upstream artefact changed since this mode last ran, report the
   delta (additive / corrective / structural) and ask: re-process or proceed? Re-process the
   delta incrementally — don't rebuild.

## Workflow

### Step 1 — interaction model per screen

Categorise each screen by its interaction pattern. Each pattern implies a *minimum* state set —
custom states extend the baseline.

| Pattern | Description | Required states (minimum) |
|---|---|---|
| Browse & filter | List/grid, search, filter, sort | Loading, Populated, Filtered (results), Filtered (no results), Error |
| Form & submit | Fields → submission | Empty, Partially filled, Validation error, Submitting, Success, System error |
| Dashboard | Aggregated overview | Loading, Populated, Stale-data warning, Empty, Widget-level error |
| Wizard / stepper | Multi-step sequence | Per step: Empty, Filled, Step error — Global: In progress, Review, Submitted, Abandoned |
| Detail view | Single record | Loading, Populated, Not found, Unauthorized, Read-only |
| Review & decide | Human decision on a record | Loading, Populated (pending), Decided (approved/rejected/deferred), Expired |

A screen may combine patterns — merge the baselines. Create
`product-context/design/interaction/interaction-model.md`.

### Step 2 — state inventory

For every screen and major component, enumerate all states (Empty, Loading, Populated, Error,
Partial, Filtered-no-results, Unauthorized, Read-only, Stale). For each: condition, what the user
sees, action available. Create `product-context/design/interaction/state-inventory.md`.

> The state inventory maps **1:1 to Figma component variants**. A state in the inventory must be
> built as a variant downstream.

### Step 3 — behavioural specifications

For each key interaction, write a **given/when/then** spec (non-negotiable — it ensures
testability), with variations (alternative preconditions) and error paths. Create
`product-context/design/interaction/behavioral-spec.md`.

### Step 4 — error strategy

Copy `templates/error-strategy.tpl.md` → `product-context/design/interaction/error-strategy.md`
if it does not already exist. The template pre-seeds the 5 error categories, display patterns, and
`aria-live` defaults. Fill the PROJECT-SPECIFIC sections: validation timing (on blur / on submit /
real-time), recovery actions per category, destructive-action confirmation pattern, examples.

**Notifications by reference.** When an error or behaviour triggers a notification, reference it by
its `[NOTIF-NNN]` tag from `requirements/ia/notifications.md` (read-only). Never carry the message
text inline — the notification catalogue is the canonical owner. If a needed notification does not
exist, that is a **gap to flag back to Definition** (a requirements change), not something to invent here.

### Step 5 — feedback & micro-interactions

Define feedback patterns and transition principles in `interaction-model.md` (or a sibling file):

- **Feedback** — success → confirmation/state change; in-progress → spinner/skeleton; destructive →
  confirmation dialog; state change → subtle visual + optional toast; background → persistent non-blocking status.
- **Transitions** — standard duration (e.g. 150 ms for small changes), expansive (e.g. 300 ms for
  panels/modals/page), instant (tab switch, dropdown, focus ring). Enter = ease-out, exit = ease-in.
- **Reduced motion** — classify every animation *decorative* (suppressed under
  `prefers-reduced-motion: reduce`) or *essential* (replaced with an instant transition that still
  conveys the state change). Never lose state information to a disabled animation.

## Create — paths, provenance, traceability

Every output carries a provenance header on first write and a delta-bump on re-processing:

```
<!-- artifact: product-context/design/interaction/state-inventory.md | mode: design-interaction | updated: <DATE> | evidence: story-map.md@vN, screen-inventory.md@vN -->
```

**Traceability headers are mandatory** on every interaction spec file (consumed by specs and by
`scripts/sync-traceability`):

- `**Story references:** DS-NNN, DS-NNN` — which stories this spec covers
- `**Business rule:** BR-NN` — which rules govern it (or `—`)
- `**Host:** <Screen ID> <Screen Name>` — which screen(s) it applies to

Create parent dirs on first write. **Never write outside `product-context/design/**`** — if you
need to change a story or a notification, that is Definition's job: flag it.

## ClawVault overlay

Interaction specs reference screens, business rules (`BR-NN`), and notifications (`NOTIF-NNN`). Per
the workspace ClawVault convention, every stable-ID reference also appears as an Obsidian
`[[wikilink]]` on the same line — the plain ID is the foreign key for `scripts/sync-traceability`;
the wikilink is the traversable edge that `scripts/clawvault-index` walks:

- Host line: `**Host:** SCR-002 [[SCR-002 Profile View]]`
- Behavioural trigger: `... BR-14 [[BR-14]] gates the upload.`
- Error mapping: `on BR-14 [[BR-14]] violation → NOTIF-021 [[NOTIF-021]]`
- State IDs are local per spec and need no wikilink.

The interaction spec is not itself a graph entity — screen, story, and rule nodes link *to* it.

## Bridge to the spec & to Figma

| Interaction artefact | Consumed by | How |
|---|---|---|
| State inventory | spec §States, `figma-component` | each state → a component variant |
| Interaction model | spec §Behaviour, `figma-page-setup` | page structure, feedback patterns |
| Error strategy | spec §Behaviour, `figma-component` | error/validation states |
| Behavioural specs | spec §Behaviour + §Acceptance criteria | given/when/then becomes checkable AC |

## Output checklist

- [ ] `product-context/design/interaction/interaction-model.md` — patterns + feedback/transitions
- [ ] `product-context/design/interaction/state-inventory.md` — all states per screen/component
- [ ] `product-context/design/interaction/behavioral-spec.md` — given/when/then specs
- [ ] `product-context/design/interaction/error-strategy.md` — unified error handling `[hybrid template]`

## Rules

- Every screen has at minimum Empty, Loading, Populated, Error. No screen is "always populated."
- Behavioural specs use given/when/then — non-negotiable.
- Error messages always say: what happened, why (if it helps), and what to do next. No raw codes.
- Destructive actions always require confirmation; define the pattern once, reuse everywhere.
- State transitions must be defined — states in isolation are incomplete.
- Accessibility is built in, not bolted on: every interaction has a keyboard equivalent (hand off to `design-accessibility`).
- Every behaviour traces back to a requirement; flag the gap rather than invent it.
