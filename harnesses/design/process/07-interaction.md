# Interaction Design

> **Design role** | Mode: `design-interaction` | Method SSOT — change it through `workflow-update`.

## Why this matters

Interaction design defines **how the product responds to user actions**. Without it, screens are
static pictures — no one has decided what happens when data is loading, when a form has errors, when
the user lacks permission, or when the network fails. These states are where most usability issues hide.

## The mental model

Treat every screen as a state machine. At any moment it is in one state; user actions or system
events trigger transitions. Your job: enumerate every state, define every transition, specify the
feedback. The critical discipline is **given/when/then** — every interaction specified as: Given
[precondition], When [user does X], Then [system does Y]. This format ensures testability and
eliminates ambiguity.

## Inputs (read-only)

- `requirements/ia/` — what screens exist and their content
- `requirements/ia/notifications.md` — canonical `NOTIF-NNN` catalogue; reference notifications by id, never inline copy
- `requirements/stories/story-map.md` — stories define what interactions each screen supports
- `research/user-models/behavioral-archetypes.md` — archetype tensions inform state priorities and error strategy

## Upstream sync

**On entry:** run `scripts/sync-status`. If upstream changed since the last run, report what changed
and classify severity (additive / corrective / structural); ask whether to re-process or proceed.
Re-process the delta incrementally — don't rebuild. **On completion:** bump the provenance header on
changed outputs and report which downstream modes (content, accessibility, canvas) are now stale.

## Process

**0. Check upstream + traceability.** Every interaction must trace to a requirement (a story or a
process-flow step). Flag any gap rather than inventing behaviour.

**1. Categorize each screen by interaction pattern.** Each pattern implies a *minimum* state set —
custom states extend it.

| Pattern | Description | Required states (minimum) |
|---|---|---|
| Browse & filter | List/grid; search, filter, sort | Loading, Populated, Filtered (results), Filtered (no results), Error |
| Form & submit | Fields → submission | Empty, Partially filled, Validation error, Submitting, Success, System error |
| Dashboard | Aggregated overview | Loading, Populated, Stale-data warning, Empty, Widget-level error |
| Wizard / stepper | Multi-step sequence | Per step: Empty, Filled, Step error — Global: In progress, Review, Submitted, Abandoned |
| Detail view | Single record | Loading, Populated, Not found, Unauthorized, Read-only |
| Review & decide | Human decision on a record | Loading, Populated (pending), Decided (approved/rejected/deferred), Expired |

A screen may combine patterns — merge the baselines.

**2. Build the state inventory.** For every screen and major component, enumerate all states; for
each, document when it occurs, what the user sees, and the actions available.

**3. Write behavioural specifications.** Given/when/then per key interaction, with variations and
error paths.

**4. Define the error strategy.** Copy the `error-strategy` template to
`product-context/design/interaction/error-strategy.md` if absent. It pre-seeds the 5 error categories,
display patterns, and `aria-live` defaults. Fill validation timing, recovery per category, and
destructive-action confirmation. **Notifications by reference:** when an error fires a notification,
cite its `[NOTIF-NNN]` from `requirements/ia/notifications.md`; never inline the copy. If a needed
notification doesn't exist, that is a gap to flag back to Definition — not to invent here.

**5. Define feedback and micro-interactions.** Feedback type per trigger (success → confirmation;
in-progress → spinner/skeleton; destructive → dialog; background → non-blocking status). Transition
principles: standard duration (~150 ms small changes), expansive (~300 ms panels/modals), instant
(tab switch, dropdown, focus ring); enter = ease-out, exit = ease-in. Classify every animation
*decorative* (suppressed under `prefers-reduced-motion: reduce`) or *essential* (replaced with an
instant transition that still conveys the state change).

## Outputs

| File | Type | Contains |
|---|---|---|
| `product-context/design/interaction/interaction-model.md` | synthesis | per-screen patterns + feedback/transitions |
| `product-context/design/interaction/state-inventory.md` | synthesis | all states for every screen/component |
| `product-context/design/interaction/behavioral-spec.md` | synthesis | given/when/then specs |
| `product-context/design/interaction/error-strategy.md` | hybrid template | error taxonomy + `aria-live` defaults pre-seeded; project examples filled |

## Traceability headers (mandatory)

Every interaction spec file carries: `**Story references:** DS-NNN`, `**Business rule:** BR-NN` (or
`—`), `**Host:** <Screen ID> <Screen Name>`. Consumed by specs and validated by
`scripts/sync-traceability`.

## ClawVault overlay

Interaction specs reference screens, business rules (`BR-NN`), and notifications (`NOTIF-NNN`). Per
the ClawVault convention, every stable id appears in both plain and `[[wikilink]]` form on the same
line — the plain id is the foreign key for `scripts/sync-traceability`; the wikilink is the edge
`scripts/clawvault-index` walks (Host: `SCR-002 [[SCR-002 Profile View]]`; trigger: `BR-14 [[BR-14]]`;
mapping: `→ NOTIF-021 [[NOTIF-021]]`). State ids are local and need no wikilink.

## Rules

- Every screen has at minimum Empty, Loading, Populated, Error. No screen is "always populated."
- Behavioural specs use given/when/then — non-negotiable.
- Error messages say: what happened, why, and what to do next.
- Destructive actions always require confirmation.
- State transitions must be defined — states in isolation are incomplete.
- The state inventory maps 1:1 to Figma component variants.

## Feeds into

- **[Content](09-content.md)** — error messages and empty states need content
- **[Accessibility](10-accessibility.md)** — every interaction needs a keyboard equivalent
- **[Canvas → Spec](13-canvas.md)** — states and behavioural specs are core spec sections
- **Figma Components** — each state becomes a variant
