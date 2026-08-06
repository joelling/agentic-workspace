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

> **Write-scope.** This mode writes only to `product-context/design/interaction/`. It produces
> behavioural specs and state inventories, and those are consumed by specs. A spec lives at
> `product-context/specs/SPEC-<area>-<n>.md` and is authored by `design-canvas`. The artefacts
> this mode writes do not become specs themselves. `requirements/` and `research/` are
> read-only here.

## Dependency check

These inputs are soft. Warn when one is missing and carry on rather than blocking. All of them
are read-only.

| Input | What it gives you |
|---|---|
| `requirements/ia/screen-inventory.md` | What screens exist and their content |
| `requirements/stories/story-map.md` | What interactions each screen must support |
| `research/user-models/behavioral-archetypes.md` | Archetype tensions, which inform state priorities and error strategy |
| `requirements/ia/notifications.md` | The canonical `NOTIF-NNN` catalogue. Reference entries by id, never inline copy |

## Step 0 — ground & check staleness

1. Traceability check. Every interaction spec must trace to a requirement, meaning a story or a
   process-flow step, and behind that requirement to research. Where you cannot trace an
   interaction to an upstream requirement, flag the gap. Do not invent the behaviour.
2. Staleness sweep. Run `scripts/sync-status` to detect provenance and version drift across
   `product-context`. If an upstream artefact changed since this mode last ran, report the delta
   and classify it as additive, corrective, or structural. Then ask whether to re-process or to
   proceed. Re-process the delta incrementally rather than rebuilding.

## Workflow

### Step 1 — interaction model per screen

Categorise each screen by its interaction pattern. Each pattern implies a *minimum* state set,
and custom states extend that baseline.

| Pattern | Description | Required states (minimum) |
|---|---|---|
| Browse & filter | List/grid, search, filter, sort | Loading, Populated, Filtered (results), Filtered (no results), Error |
| Form & submit | Fields → submission | Empty, Partially filled, Validation error, Submitting, Success, System error |
| Dashboard | Aggregated overview | Loading, Populated, Stale-data warning, Empty, Widget-level error |
| Wizard / stepper | Multi-step sequence | Per step: Empty, Filled, Step error — Global: In progress, Review, Submitted, Abandoned |
| Detail view | Single record | Loading, Populated, Not found, Unauthorized, Read-only |
| Review & decide | Human decision on a record | Loading, Populated (pending), Decided (approved/rejected/deferred), Expired |

A screen may combine patterns. Where it does, merge the baselines. Create
`product-context/design/interaction/interaction-model.md`.

### Step 2 — state inventory

For every screen and major component, enumerate all states: Empty, Loading, Populated, Error,
Partial, Filtered-no-results, Unauthorized, Read-only, Stale. Record three things for each
state. The condition that produces it, what the user sees, and the action available. Create
`product-context/design/interaction/state-inventory.md`.

> The state inventory maps 1:1 to Figma component variants. A state in the inventory must be
> built as a variant downstream.

### Step 3 — behavioural specifications

**Given/when/then** is the format every behavioural spec uses: given a precondition, when the
user does something, then the system responds. It is non-negotiable, because it is what makes a
behaviour testable. Write one spec per key interaction, with its variations and its error paths.
A variation is an alternative precondition. Create
`product-context/design/interaction/behavioral-spec.md`.

### Step 4 — error strategy

Copy `templates/error-strategy.tpl.md` to
`product-context/design/interaction/error-strategy.md` if it does not already exist. The
template pre-seeds the 5 error categories, the display patterns, and the `aria-live` defaults.
Fill in the PROJECT-SPECIFIC sections:

- Validation timing: on blur, on submit, or real-time.
- Recovery actions per category.
- The destructive-action confirmation pattern.
- Examples.

**Notifications by reference** means citing a notification by its id rather than repeating its
wording. When an error or a behaviour triggers a notification, reference it by its `[NOTIF-NNN]`
tag from `requirements/ia/notifications.md`, which is read-only here. Never carry the message
text inline, because the notification catalogue is the canonical owner. If a needed notification
does not exist, that is a gap to flag back to Definition. It is a requirements change, not
something to invent here.

### Step 5 — feedback & micro-interactions

Define feedback patterns and transition principles in `interaction-model.md`, or in a sibling
file.

Feedback pairs a trigger with the response the user perceives:

| Trigger | Feedback |
|---|---|
| Success | Confirmation, or a state change |
| In progress | Spinner or skeleton |
| Destructive action | Confirmation dialog |
| State change | Subtle visual signal, plus an optional toast |
| Background work | Persistent, non-blocking status |

Transitions fall into three classes:

| Class | Duration | Applies to |
|---|---|---|
| Standard | e.g. 150 ms | Small changes |
| Expansive | e.g. 300 ms | Panels, modals, page |
| Instant | immediate | Tab switch, dropdown, focus ring |

Enter uses ease-out and exit uses ease-in.

Reduced motion. Classify every animation as either *decorative* or *essential*, and handle each
class as follows:

| Classification | Behaviour under `prefers-reduced-motion: reduce` |
|---|---|
| Decorative | Suppressed |
| Essential | Replaced with an instant transition that still conveys the state change |

Never lose state information to a disabled animation.

## Create — paths, provenance, traceability

Every output carries a provenance header on first write. Re-processing applies a **delta-bump**,
which means updating that existing header rather than leaving it at its original values.

```
<!-- artifact: product-context/design/interaction/state-inventory.md | mode: design-interaction | updated: <DATE> | evidence: story-map.md@vN, screen-inventory.md@vN -->
```

Traceability headers are mandatory on every interaction spec file. Specs consume them, and
`scripts/sync-traceability` validates them.

| Header | What it records |
|---|---|
| `**Story references:** DS-NNN, DS-NNN` | Which stories this spec covers |
| `**Business rule:** BR-NN` | Which rules govern it. Write `—` where none apply |
| `**Host:** <Screen ID> <Screen Name>` | Which screen or screens it applies to |

Create parent directories on first write. Never write outside `product-context/design/**`. If
you need to change a story or a notification, that is Definition's job, so flag it.

## ClawVault overlay

Interaction specs reference screens, business rules (`BR-NN`), and notifications (`NOTIF-NNN`).
The **ClawVault overlay** is the workspace convention that every stable-ID reference also
appears as an Obsidian `[[wikilink]]` on the same line. The two forms do different jobs. The
plain ID is the foreign key for `scripts/sync-traceability`. The wikilink is the traversable
edge that `scripts/clawvault-index` walks.

- Host line: `**Host:** SCR-002 [[SCR-002 Profile View]]`
- Behavioural trigger: `... BR-14 [[BR-14]] gates the upload.`
- Error mapping: `on BR-14 [[BR-14]] violation → NOTIF-021 [[NOTIF-021]]`
- State IDs are local per spec and need no wikilink.

The interaction spec is not itself a graph entity. Screen, story, and rule nodes link *to* it.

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
- Behavioural specs use given/when/then. This is non-negotiable.
- Error messages always say what happened, why where that helps, and what to do next. Raw error
  codes stay out of the message.
- Destructive actions always require confirmation. Define the pattern once and reuse it
  everywhere.
- State transitions must be defined. A set of states without the transitions between them is
  incomplete.
- Accessibility is part of the design from the start. Every interaction has a keyboard
  equivalent, and the detail is handed off to `design-accessibility`.
- Every behaviour traces back to a requirement. Flag the gap rather than inventing one.
