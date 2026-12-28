---
name: design-validation
description: >
  Expert review of the design without participants: heuristic evaluation, cognitive walkthroughs,
  and the post-build review that checks each built screen covers its spec's stories, states,
  content and accessibility. Triggers on: "heuristic evaluation", "cognitive walkthrough", "design
  review", "check the screens against the spec". Not for testing with participants
  (design-research) or for token and component hygiene in Figma (figma-audit).
---

# Design validation — reviewing the design before and after it is built

> **Design role.** Writes `design/research/heuristic-evaluation.md` and
> `design/research/review-checklist.md`. Run **Before you write** and **Close out** in the Design
> role rules (always loaded). Why: chapter [`11-validation.md`](../../process/11-validation.md).

Run it before the design tool to catch structural problems while they are cheap, and after screens
are built to check them against their specs. Use whatever artefacts exist; the more there are, the
deeper the review.

## Hard rules

- **Flag what is wrong**, not only what is right. A review that finds nothing has usually looked
  at too little.
- **Reuse research's instruments.** Usability testing runs from `test-plan.md` and the `SCN-NNN`
  scenarios in `scenario-scripts.md`, which `design-research` owns. If they are missing, run its
  Phase A; never write a second plan or scenario file here.
- **Fix the cause upstream.** A finding goes to the mode that owns the fault (table below); the
  fix then flows down. A fault in another role's file follows the base **Write-scope** rules.
- **Mechanical Figma hygiene is not this skill's job.** Hardcoded values, detached components and
  auto-layout belong to `figma-audit`; orphans, staleness and broken traceability to `design-lint`.

## Inputs (read-only where outside `design/`)

The design brief's success metrics; personas and archetypes; task flows in
`requirements/journeys/`; the specs; and `design/interaction/`, `design/content/` and
`design/accessibility/`. For a built screen: Figma through the figma-console bridge (screenshot
and node inspection), or the running prototype.

## Workflow

1. **Heuristic evaluation** in `heuristic-evaluation.md`, against the ten usability heuristics or an
   equivalent set. One finding per item, with no prose between findings:

   | Location | Heuristic | Severity | Recommendation |
   |---|---|---|---|
   | screen, flow or section | the violated heuristic | 0 none · 1 cosmetic · 2 minor · 3 major · 4 catastrophic | the fix |

   Close with how many heuristics passed, needed attention or were violated, and the top three
   issues. When the same violation recurs on three or more screens, add a line beginning
   `GOVERNANCE SIGNAL:`; `design-governance` reads these as evidence for a principle.
2. **Cognitive walkthrough** for a task flow and a persona, in the same file. Step through each
   action and ask: will the person try to achieve this effect; will they notice the action is
   available; will they connect the action with the effect they want; will they see that progress
   was made? Each "no" is a finding, in the table above.
3. **Post-build review** in `review-checklist.md`, one section per screen. Read the screen's spec,
   then the built screen, and check:

   | Area | The screen passes when |
   |---|---|
   | Hierarchy | primary content dominates; secondary content is one interaction away; tertiary placement is deliberate |
   | Interaction | every state in the state inventory is built (at least empty, loading, populated, error), and every action has a visible affordance |
   | Visual consistency | `figma-audit` reports no hardcoded values or detached components for the screen |
   | Content | labels match the terminology guide; errors follow the content strategy; empty-state copy exists |
   | Accessibility | AA contrast; visible focus; no meaning carried by colour alone; labels on non-text content; tab order and ARIA match the accessibility plan |
   | Coverage | every `DS-NNN` in the spec's traceability block is served by an element or interaction; nothing on screen lacks a story; edge and error paths exist |

   Each gap is a finding with its story reference. Reconcile gaps before a spec is marked final.

*Done when* every finding has a severity and a recommendation, every recurring violation has its
signal line, and every gap has gone to its owner.

## Where findings go

| Finding | Owner |
|---|---|
| Missing or inconsistent states | `design-interaction` |
| Confusing labels or messages | `design-content` |
| Contrast failure or colour-only meaning | `design-accessibility` |
| Unclear visual hierarchy | `design-visual` |
| A token or component problem in Figma | `figma-audit` |
| A missing screen or navigation path | Definition: `action` handoff citing the `SCR` or `DS` |
| A user goal no story serves | Definition: `action` handoff citing the nearest `DS` |
| A persona that does not fit what you saw | Discovery: `action` handoff citing the `PER` |

Older projects may hold `validation-test-plan.md` or `validation-scenarios.md`. Fold them into
`test-plan.md` and `scenario-scripts.md`, giving each scenario an `SCN-NNN` ID, then delete them.
