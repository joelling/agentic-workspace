---
name: design-stories
description: >
  Builds the story map: backbone, walking skeleton, release slices and MVP boundary, plus one file
  per story (DS-NNN) with acceptance criteria, edges and an INVEST audit. Also authors story and
  non-functional requirement candidates (RC-NNN). Triggers on: "story map", "user stories",
  "INVEST audit", "release slices", "MVP scope", "what to build first".
---

# Story Mapping — what to build, in what order

> **Definition role.** Writes `requirements/stories/`. Run **Before you write** and **Close out**
> in the Definition role rules (always loaded). Why story mapping: chapter
> [`05-stories.md`](../../process/05-stories.md).

Picture a wall of sticky notes. The top row is the **backbone**: the major user activities, left to
right in workflow order. Under each activity sit its tasks, and under each task its stories, most
important first. Horizontal lines across the wall are **release slices**. The **walking skeleton**
is the thinnest line that touches every backbone activity.

## Hard rules

- **Each story file is the source of truth** for its story: `requirements/stories/<DS-NNN>.md`.
  `story-map.md` is only an index, one row per story; never copy story detail into it.
- **Story statement:** "As a <persona>, I want to <goal> so that <outcome>." Goals and outcomes,
  never screens or interactions.
- **Acceptance criteria** are UX-focused, agnostic EARS statements: an optional trigger or
  precondition, then one system response, with any tag closing the bullet. "The information is
  available within 2 seconds" is an AC; "the API returns 200" is not. Include concrete
  business-logic values where known.
- **Tags are foreign keys, never copies.** The text lives only in the owning file. Integrations and
  data-flows are edges, never AC (the role's cardinality rule):

  | Tag | Resolves to | Owner |
  |---|---|---|
  | `[BR-NN]` | a rule in `process-flows/business-rules-register.md` | `design-process-flows` |
  | `[EXC-NN]` | an exception's user-visible outcome in `process-flows/exception-register.md` | `design-process-flows` |
  | `[NOTIF-NNN]` | a notification in `ia/notifications.md` | `design-ia` |
  | `[STATE]`, `[BEHAVIOR]` | an interaction state or behavioural spec | Design (interaction) |
  | `[A11Y]` | an accessibility pattern | Design (accessibility) |
  | `[SPEC]` | a gap surfaced while synthesising a spec | Design (canvas) |
  | `[CANVAS]` | a decision captured during a canvas-first sketch | Design (canvas) |

  A story-origin bullet carries no tag. For each rule or exception you cite, add the story to that
  row's `Cited by` line so the link walks both ways.
- **Every story file carries an INVEST audit**, the required quality gate (below).
- **The walking skeleton touches every backbone activity.** If it does not, it is a slice, not a
  skeleton. Do not size it like an MVP.
- If upstream spec-style stories exist, decompose them into finer stories rather than duplicating
  them.

## Inputs (read-only)

`requirements/journeys/*`, `research/user-models/personas/*`, `research/user-models/jtbd.md` (a
job's emotional dimension becomes non-functional AC; its social dimension a constraint),
`requirements/process-flows/business-rules-register.md` and `exception-register.md`.

## Workflow

1. **Backbone.** Open `requirements/stories/story-map.md` with the backbone: the major activities in
   workflow order, drawn from journey stages.
2. **Tasks.** Under each activity, list the user tasks that make it up.
3. **Index the stories** under each task, by priority, one row each:
   `- **DS-001** [[DS-001]] — <title> · slice 0 · status ready → [DS-001.md](DS-001.md)`.
4. **Write each story file** from [`templates/story.md`](templates/story.md): statement,
   acceptance criteria with their tags, edges (`depends-on`, `moves-data`, `renders-on`), INVEST
   audit and provenance. An EXC, INT or DF dimension the story has none of gets one whole-line
   declaration in place of its edge (`INT: none`, `EXC: N/A — <reason>`): the sprint gate reads a
   missing edge as an unwalked vertical. Status is a per-story judgement and may differ between
   stories of one flow.
5. **Walking skeleton** in `requirements/stories/walking-skeleton.md`, from
   [`templates/walking-skeleton.md`](templates/walking-skeleton.md): one story per backbone activity.
6. **Release slices and the MVP boundary** in `requirements/stories/release-slices.md`, from
   [`templates/release-slices.md`](templates/release-slices.md). Each slice adds value on the last.

*Done when* every story has its file and index row, every file has an INVEST audit with an outcome
that matches its slice, every tag resolves (`scripts/graph-compile --check`), and the skeleton
touches every backbone activity.

## The INVEST audit

INVEST is not a second checklist beside the map; each letter reads out a rule the mapping method
already imposes. Judge it at the story, never at an activity or task.

| Letter | Reads out | `✓` when |
|---|---|---|
| Independent | the dependency structure | `depends-on` edges are explicit and acyclic, and the story adds a distinct increment. A story bundled into a skeleton or slice is `⚠ partial`, never a fail: the map creates that ordering on purpose. |
| Negotiable | the cardinality rule | AC state outcomes; mechanics live in the registers |
| Valuable | no enabler stories | it is a user goal, not a schema folded into AC |
| Estimable | the per-flow vertical | the vertical is walked: its `[EXC]`, `INT` and `DF` edges are complete, or declared N/A, and no `OH-` or `AP-` item is open |
| Small | backbone → task → story | one user goal at the leaf |
| Testable | AC with foreign keys | every AC is checkable, and its `[BR]`, `[EXC]` and `[NOTIF]` resolve |

**Outcome:** `ready` when all six are ✓; `partial` when Independent or Small is `⚠` but the story
ships in its slice; `blocked` when Estimable or Testable fails. A blocked story is flagged
not build-ready, with a recommended split or the blocker, never passed through. The outcome must
agree with the story's slice and with the sprint-snapshot coverage audit, which makes the same
Estimable judgement for a whole slice.
