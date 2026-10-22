---
name: design-interaction
description: >
  Defines how each screen behaves: its interaction pattern, every state, given/when/then
  behavioural specs, the error strategy and feedback and motion rules. Feeds the spec's behaviour
  and acceptance criteria. Triggers on: "interaction model", "what states does this screen need",
  "behavioural spec", "error handling", "loading and empty states", "how should this respond".
  Not for the words on screen (design-content).
---

# Interaction design — how the product responds

> **Design role.** Writes `design/interaction/`. Run **Before you write** and **Close out** in the
> Design role rules (always loaded). Why: chapter [`07-interaction.md`](../../process/07-interaction.md).

Treat every screen as a state machine: it is always in exactly one state, and user actions or
system events move it to another. Name every state, every transition and the feedback for each.

## Hard rules

- **Every screen has at least Empty, Loading, Populated and Error.** No screen is "always populated".
- **Behavioural specs use given/when/then**, because that is what makes a behaviour testable.
- **States come with their transitions.** A list of states with no transitions is incomplete.
- **Every state becomes a Figma component variant** downstream; the inventory maps one to one.
- **Notifications by reference.** Cite `[NOTIF-NNN]` from `requirements/ia/notifications.md`; never
  copy its wording. A notification that does not exist is an `action` handoff to Definition.
- **Errors say what happened, why where that helps, and what to do next.** No raw error codes.
- **Destructive actions always confirm**, with one pattern defined once and reused.
- **Every interaction has a keyboard equivalent**; the detail goes to `design-accessibility`.

## Inputs (read-only)

`requirements/ia/screen-inventory.md` (the screens), `requirements/stories/story-map.md` (what each
must support), `requirements/ia/notifications.md`, and
`research/user-models/behavioral-archetypes.md` (archetype tensions shape state priority and error
strategy).

## Workflow

1. **Interaction model** in `interaction-model.md`. Give each screen its pattern; the pattern sets
   its minimum states, and custom states extend them. Merge the baselines of a screen that combines
   patterns.

   | Pattern | Minimum states |
   |---|---|
   | Browse and filter | Loading, Populated, Filtered with results, Filtered with none, Error |
   | Form and submit | Empty, Partly filled, Validation error, Submitting, Success, System error |
   | Dashboard | Loading, Populated, Stale-data warning, Empty, Widget error |
   | Wizard or stepper | per step: Empty, Filled, Step error; overall: In progress, Review, Submitted, Abandoned |
   | Detail view | Loading, Populated, Not found, Unauthorized, Read-only |
   | Review and decide | Loading, Pending, Decided (approved, rejected, deferred), Expired |

2. **State inventory** in `state-inventory.md`: for every screen and major component, each state
   with the condition that produces it, what the person sees, and the actions open to them.
3. **Behavioural specs** in `behavioral-spec.md`: one per key interaction, with its variations
   (other preconditions) and its error paths. Each file opens with
   `**Story references:** DS-012 [[DS-012]]`, `**Business rule:** BR-14 [[BR-14]]` (or `—`) and
   `**Host:** SCR-002 [[SCR-002|Profile View]]`.
4. **Error strategy.** Copy [`templates/error-strategy.tpl.md`](templates/error-strategy.tpl.md) to
   `error-strategy.md` if absent; it seeds five error categories, display patterns and `aria-live`
   defaults. Fill in validation timing (on blur, on submit or live), recovery per category, the
   destructive-action confirmation and examples.
5. **Feedback and motion** in `interaction-model.md`:

   | Trigger | Feedback |
   |---|---|
   | Success | a confirmation or a state change |
   | In progress | a spinner or skeleton |
   | Destructive action | a confirmation dialog |
   | State change | a subtle signal, optionally a toast |
   | Background work | a persistent, non-blocking status |

   Transitions are standard (about 150 ms, small changes), expansive (about 300 ms, panels, modals
   and pages) or instant (tab switches, dropdowns, focus rings). Enter eases out; exit eases in.
   Classify every animation as decorative, suppressed under `prefers-reduced-motion: reduce`, or
   essential, replaced by an instant transition that still shows the change. Never lose state
   information to a disabled animation.

*Done when* every screen in scope has a pattern, every state has its condition, view and actions,
and every key interaction has a given/when/then spec with its error paths.

## What the spec and Figma take from here

| Artefact | Feeds |
|---|---|
| State inventory | the spec's States section; a component variant per state |
| Interaction model | the spec's Behaviour section; page structure and feedback |
| Error strategy | the spec's Behaviour section; error and validation variants |
| Behavioural specs | the spec's Behaviour and acceptance criteria |
