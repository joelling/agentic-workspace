---
name: design-governance
description: >
  Sets up the design system's rules (versioning, contribution, deprecation, naming authority) once,
  then periodically codifies conventions the project keeps repeating into GP-NNN principles and
  PA-NNN patterns, with evidence from three or more sources. Triggers on: "contribution guide",
  "design system versioning", "deprecation policy", "codify this as a principle", "principle
  audit". Not for looking up what cites a principle (design-query).
---

# Design governance — the rules, and what the project has learned

> **Design role.** Writes `design/governance/`. Run **Before you write** and **Close out** in the
> Design role rules (always loaded). Why: chapter [`12-governance.md`](../../process/12-governance.md).

**Phase A** runs once, after the visual language is set, and writes the framework. **Phase B** runs
periodically: it reads what has accumulated since the last run and turns implicit conventions into
explicit principles.

## Hard rules

- **Phase A runs once.** Never regenerate a template whose output exists.
- **No principle on fewer than three independent sources.** That rule is for earned `GP-NNN`
  principles. Composition principles declared up front in `FOUNDATION.md` are a different kind:
  Phase B tests them against evidence, and confirms one, proposes a refinement through
  `design-visual`, or flags it as contradicted; it never deletes one itself.
- **`GP-NNN` and `PA-NNN` IDs are stable.** A retired principle keeps its ID, gains `[RETIRED]` and
  a reason, and is never deleted or reused.
- **A one-off decision with a rationale is an ADR, not a principle**: a naming ruling, a
  breaking-change policy. Propose the `ADR-<n>`; record it only once the
  human has made the decision (base rules, **Write-scope**).
- **A breaking change needs a major version and migration guidance**, recorded as an ADR.
- **Naming is centralised**: `Category/ComponentName`, for components and tokens alike.
- **Present the classification before codifying.** The designer sees the candidates first.

## Phase A — the framework

1. Copy each template if its output is absent: `versioning`, `contribution-guide`,
   `deprecation-policy` and `design-principles` (from [`templates/`](templates/)) to
   `design/governance/<name>.md`. There is no changelog here: the component changelog lives with
   Develop's design-system code.
2. Fill in the project sections: naming authority (`Category/ComponentName`, from the component
   inventory); the quality gate (the `design-visual` rules enforced at contribution, plus zero
   hardcoded values, auto-layout, components rather than frames, every state represented and
   accessibility patterns applied); approval roles; the sunset timeline; and the migration support
   promised.
3. Date `design-principles.md` and stop. Principles come from Phase B, never on day one.

## Phase B — synthesis

1. **Check there is enough.** Read `principle-audit.md`. If fewer than three new specs and no new
   evaluation, finding or audit have landed since the last run, say so and stop.
2. **Read the sources** and pull out signals:

   | Source | Signal |
   |---|---|
   | `design/research/heuristic-evaluation.md`, all runs | findings at severity 2 or more; `GOVERNANCE SIGNAL:` lines |
   | `design/research/research-findings.md` | `RF-NNN` findings seen in three or more participants |
   | `research/studies/STU-NNN_*/study-outcome.md` (read-only) | confirmed and overturned hypotheses |
   | the latest `figma-audit` results and `figma-handoff` change reports | violations repeated three or more times; elements consistently overridden |
   | `specs/` | component or layout structures in three or more specs |
   | `design/interaction/interaction-model.md` | patterns on four or more screens |
   | Develop's component changelog | what keeps changing |
   | a pattern report a composition run hands over | a template worth promoting |
   | clusters of `draft` inventory entries asking for one component | a roadmap signal |
   | the composition principles in `FOUNDATION.md` | each declared principle the evidence supports or contradicts |

   Research says whether a pattern works; a study says why it exists. Both count.
3. **Classify each candidate:** ready to codify, needs more evidence, already codified (add the
   evidence to that principle), or contradicts an existing one (lifecycle review). Show the
   designer.
4. **Codify** in `design-principles.md`, using the principle schema that file carries from its
   template: an imperative, specific statement; state `emerging`; three or more evidence lines,
   each with its link (`RF-011 [[RF-011]] — <signal>`); the modes or Figma rules it affects; and a
   history line.

5. **Run the lifecycle** on each existing principle:

   | Move | When |
   |---|---|
   | retire | the project has pivoted |
   | stress | a new edge case appears |
   | question or strengthen | it is consistently violated |
   | recompose | it and another always fire together |
   | decompose | it covers two things |
   | emerging → established | it has held across five or more decisions |
   | established → canonical | the team has ratified it |

6. **Elevate patterns.** A structure in three or more specs becomes an entry in
   `pattern-library.md`, headed `## PA-003 — <pattern name>`: its abstract definition, evidence,
   candidate components and a pointer into the interaction model.
7. **Refine the rules:** the quality gate when an audit exposed a missing check, naming for new
   categories, and real examples in `versioning.md`.
8. **Record the run** in `principle-audit.md`: what was added, promoted, stressed, decomposed,
   recomposed and retired, which patterns were elevated, and which rules changed.

*Done when* every new principle cites three sources, every existing one has been through the
lifecycle, and the run is recorded.
