---
name: design-validation
description: >
  Validates design decisions through heuristic evaluation, cognitive walkthroughs, usability test
  planning, and post-build review checklists. Runs before the design tool (evaluating the plan) or
  after (reviewing built screens) — uses whatever design artefacts exist so far. Creates artefacts
  into product-context/design/research/. Triggers on: "validation", "heuristic evaluation",
  "usability test", "design review", "QA the design", "cognitive walkthrough", "review checklist",
  "design critique", "expert review". Routes found issues back to the owning upstream mode.
---

# Design validation

> **Quick reference**
> - **Purpose:** validate design decisions through structured evaluation, both pre-build and post-build.
> - **Inputs:** whatever design artefacts exist. The more artefacts there are, the more thorough the evaluation.
> - **Outputs:** heuristic evaluation, test plan, scenario scripts, and review checklist, all written into `product-context/design/research/`.
> - **Hard rules:** flag the real issues. Test scenarios use persona context and mock data. Never skip error/edge-case scenarios.
> - **Common mistake:** running only post-build validation. Pre-build catches structural issues before they get expensive.

> **Write-scope.** This mode writes only to `product-context/design/research/`. Validation outputs
> sit alongside the research instruments.
>
> **Skill split** is how evaluation work is divided between this mode and two neighbouring ones.
> The 10-heuristic evaluation, cognitive walkthroughs, usability test plans, and post-build review
> checklists live here. Figma-mechanical audits live in `figma-audit`: hardcoded values, detached
> components, and auto-layout. Cross-role semantic health lives in `design-lint`, which the base
> harness carries: orphans, staleness, principle drift, and broken traceability. Run all three
> before a library migration, and let each do its own part of the work.

## Dependency check

Dependencies here are flexible. This mode uses whatever artefacts exist, and the more of them there
are, the more thorough the evaluation. It reads the following, treating anything under `research/`
or `requirements/` as read-only:

- `research/design-brief.md`: success metrics to evaluate against
- `research/user-models/personas/`, `.../archetypes/`: scenario grounding
- `requirements/journeys/`: task flows for cognitive walkthroughs
- `product-context/design/interaction/`: behavioural specs to verify
- `product-context/design/content/`: content patterns to check
- `product-context/design/accessibility/`: accessibility requirements to verify
- designer-provided or project-generated test data

## Step 0: ground & check staleness

1. **Traceability check.** Each evaluation criterion traces to a brief metric, a principle, or a
   requirement. Flag any criterion that has no such grounding.
2. **Staleness sweep.** Run `scripts/sync-status`, then bump provenance on the outputs that changed.

## Workflow

### Step 1: heuristic evaluation (pre- or post-build)

Evaluate the design against the 10 classic usability heuristics, or an equivalent set. Record
findings in the Nielsen heuristic-evaluation finding format with the 0–4 severity scale: one
finding per item, no essay between findings, each carrying four fields:

| Field | What it holds |
|---|---|
| Location | the screen, flow, or artefact section where the issue appears |
| Heuristic | the violated heuristic or principle |
| Severity | 0–4 (0 no issue · 1 cosmetic · 2 minor · 3 major · 4 catastrophic) |
| Recommendation | the fix |

Then summarise how many heuristics passed, how many need attention, and how many were violated,
along with the top 3 issues. Create `product-context/design/research/heuristic-evaluation.md`.

### Step 2: usability test plan

The plan covers objectives, participants (5–8), method, metrics, tasks, and an analysis plan.

The metrics are completion, time-on-task, error rate, and SUS/CSAT. The tasks reference the scenario
scripts written in step 3. The analysis plan carries a redesign threshold. A **redesign threshold**
is the result level at which the design gets reworked rather than accepted.

Create `product-context/design/research/validation-test-plan.md`. That filename is deliberately
distinct from the Phase-A research `test-plan.md`, so the two do not collide.

### Step 3: scenario scripts

Write task-based scenarios that use personas and mock data. Include the edge cases: error recovery,
permission boundary, and empty state. Create
`product-context/design/research/validation-scenarios.md`.

### Step 4: design review checklist (post-build)

Build a per-screen checklist covering six areas:

- Information hierarchy.
- Interaction: all states represented.
- Visual consistency: tokens, type scale, and spacing.
- Content: canonical terminology, specific verbs, and error pattern.
- Accessibility: WCAG AA contrast, no colour-only meaning, visible focus, tab order, and ARIA roles.
- Completeness: serves all stories, all personas, and the edge and error paths.

Create `product-context/design/research/review-checklist.md`.

## Create: paths & provenance

Stamp a provenance header on first write. Bump the delta each time the artefact is re-processed:

```
<!-- artifact: product-context/design/research/heuristic-evaluation.md | mode: design-validation | updated: <DATE> | evidence: design-brief.md@vN -->
```

Create parent directories on first write. Never write outside `product-context/design/research/**`.

## Handoff triggers

When validation reveals an issue, update the upstream artefact first. Then let the fix propagate
down through the normal chain.

| Finding | Route to | Example |
|---|---|---|
| Missing or inconsistent states | `design-interaction` | "Error state not defined for this screen" |
| Confusing labels / unclear messages | `design-content` | "Button label 'Process' is ambiguous" |
| Contrast failure or colour-only meaning | `design-accessibility` | "Status uses colour alone — needs icon" |
| Missing screen / navigation gap | Definition (`requirements/ia`) | "No path from list to detail view" |
| User goal not served | Definition (`requirements/stories`) | "No story covers bulk operations" |
| Persona mismatch | Discovery (`research/user-models`) | "Power user needs not represented" |
| Visual hierarchy unclear | `design-visual` | "Primary action doesn't stand out" |
| Token / component issue in Figma | `figma-audit` | "Hardcoded spacing found" |

Some issues belong to `requirements/`, to `research/`, or to the codebase. Those are flagged across
the role boundary as a hand-off, and are never written here.

## Governance signal

A `GOVERNANCE SIGNAL` line is a marker that flags a repeated heuristic violation for the governance
mode to pick up. If a violation recurs across 3 or more screens, mark it in
`heuristic-evaluation.md` with such a line. `design-governance` Phase B reads these as structural
evidence when it evaluates principle candidates.

## Output checklist

- [ ] `product-context/design/research/heuristic-evaluation.md`: 10-heuristic evaluation with severity-rated findings
- [ ] `product-context/design/research/validation-test-plan.md`: test structure, metrics, analysis plan
- [ ] `product-context/design/research/validation-scenarios.md`: task scenarios using personas + mock data
- [ ] `product-context/design/research/review-checklist.md`: per-screen post-build review checklist

## Rules

- Flag the real issues rather than only confirming that the design is good.
- Test scenarios use persona context and mock data, rather than abstract instructions.
- The review checklist extends `figma-audit`, which covers tokens and auto-layout, with UX checks:
  hierarchy, content, and accessibility. Run both.
- The 10-heuristic evaluation is owned here rather than by `figma-audit`. Recurring violations get
  a `GOVERNANCE SIGNAL` line.
- Post-build validation feeds upstream. Use the hand-off table, and fix the cause rather than the
  downstream symptom.
- Never skip error/edge-case scenarios. That is where most usability issues hide.
