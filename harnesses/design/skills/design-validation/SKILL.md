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

# Design Validation — evaluation & testing

> **Quick reference**
> - **Purpose:** validate design decisions through structured evaluation (pre-build and post-build).
> - **Inputs:** whatever design artefacts exist — more artefacts = more thorough evaluation.
> - **Outputs:** heuristic evaluation, test plan, scenario scripts, review checklist → `product-context/design/research/`.
> - **Hard rules:** be honest — flag real issues. Test scenarios use persona context and mock data. Never skip error/edge-case scenarios.
> - **Common mistake:** running only post-build validation — pre-build catches structural issues before they're expensive.

> **Write-scope.** Writes only to `product-context/design/research/` (validation outputs sit
> alongside research instruments). **Skill split:** the 10-heuristic evaluation, cognitive walkthroughs,
> usability test plans, and post-build review checklists live here. Figma-mechanical audits
> (hardcoded values, detached components, auto-layout) live in `figma-audit`. Cross-role semantic
> health (orphans, staleness, principle drift, broken traceability) lives in `design-lint` (base).
> Run all three before a library migration; don't duplicate their work.

## Dependency check

Flexible — uses whatever exists. More artefacts = more thorough. Reads (read-only where in
`research/`/`requirements/`):

- `research/design-brief.md` — success metrics to evaluate against
- `research/user-models/personas/`, `.../archetypes/` — scenario grounding
- `requirements/journeys/` — task flows for cognitive walkthroughs
- `product-context/design/interaction/` — behavioural specs to verify
- `product-context/design/content/` — content patterns to check
- `product-context/design/accessibility/` — accessibility requirements to verify
- designer-provided or project-generated test data

## Step 0 — ground & check staleness

1. **Traceability check.** Each evaluation criterion traces to a brief metric, a principle, or a
   requirement. Flag ungrounded criteria.
2. **Staleness sweep.** Run `scripts/sync-status`; bump provenance on changed outputs.

## Workflow

### Step 1 — heuristic evaluation (pre- or post-build)

Evaluate against the 10 classic usability heuristics (or an equivalent set). For each: rating (Good / Needs attention /
Violation), evidence (specific examples), recommendation if needed. Summarise passed / needs-attention
/ violations and the top 3 issues. Create
`product-context/design/research/heuristic-evaluation.md`.

### Step 2 — usability test plan

Objectives, participants (5–8), method, metrics (completion, time-on-task, error rate, SUS/CSAT),
tasks (reference scenario scripts), analysis plan with a redesign threshold. Create
`product-context/design/research/validation-test-plan.md` (kept distinct from the Phase-A research
`test-plan.md` so the two don't collide).

### Step 3 — scenario scripts

Task-based scenarios using personas and mock data, including edge cases (error recovery, permission
boundary, empty state). Create `product-context/design/research/validation-scenarios.md`.

### Step 4 — design review checklist (post-build)

A per-screen checklist covering information hierarchy, interaction (all states represented),
visual consistency (tokens, type scale, spacing), content (canonical terminology, specific verbs,
error pattern), accessibility (WCAG AA contrast, no colour-only meaning, visible focus, tab order,
ARIA roles), and completeness (serves all stories, all personas, edge/error paths). Create
`product-context/design/research/review-checklist.md`.

## Create — paths & provenance

Stamp a provenance header on first write; bump the delta on re-processing:

```
<!-- artifact: product-context/design/research/heuristic-evaluation.md | mode: design-validation | updated: <DATE> | evidence: design-brief.md@vN -->
```

Create parent dirs on first write. Never write outside `product-context/design/research/**`.

## Handoff triggers — route issues to the owning mode

When validation reveals an issue, update the **upstream artefact first**, then let the fix propagate
through the normal chain:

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

Issues that belong to `requirements/`, `research/`, or the codebase are **flagged across the role
boundary** (a hand-off), never written here.

## Governance signal

If heuristic violations recur across 3+ screens, mark them in `heuristic-evaluation.md` with a
`GOVERNANCE SIGNAL` line — `design-governance` Phase B reads these as structural evidence when
evaluating principle candidates.

## Output checklist

- [ ] `product-context/design/research/heuristic-evaluation.md` — 10-heuristic evaluation with ratings
- [ ] `product-context/design/research/validation-test-plan.md` — test structure, metrics, analysis plan
- [ ] `product-context/design/research/validation-scenarios.md` — task scenarios using personas + mock data
- [ ] `product-context/design/research/review-checklist.md` — per-screen post-build review checklist

## Rules

- Heuristic evaluation is honest — flag real issues, not just confirm the design is good.
- Test scenarios use persona context and mock data — not abstract instructions.
- The review checklist extends `figma-audit` (tokens/auto-layout) with UX checks (hierarchy, content, a11y). Run both.
- The 10-heuristic evaluation is owned here, not by `figma-audit`. Recurring violations get a `GOVERNANCE SIGNAL` line.
- Post-build validation feeds upstream — use the hand-off table; don't fix downstream symptoms.
- Never skip error/edge-case scenarios — that's where most usability issues hide.
