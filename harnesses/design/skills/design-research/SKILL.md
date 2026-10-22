---
name: design-research
description: >
  Usability research with real participants: writes the test plan and SCN-NNN scenario scripts
  before testing, then synthesises completed sessions into RF-NNN findings and hands persona or
  story challenges to their owners. Triggers on: "usability test plan", "scenario scripts",
  "synthesise the usability sessions", "research findings". Not for an expert review without
  participants (design-validation) or for codifying principles (design-governance).
---

# Design research — testing the design with people

> **Design role.** Writes `design/research/`: `test-plan.md`, `scenario-scripts.md`,
> `research-findings.md` and `_research-log.md`. Run **Before you write** and **Close out** in the
> Design role rules (always loaded). Why this mode is shaped this way: chapter
> [`11-validation.md`](../../process/11-validation.md).

This research is **evaluative**: it asks whether a designed thing works, once there is something to
test. Discovery's research is **generative**: it explores the problem before any design exists, and
its studies (`STU-NNN`) are read-only here.

## Hard rules

- **Two phases.** Phase A writes the instruments before testing. Phase B synthesises results after
  testing, and runs only when new session output exists.
- **One test plan, one scenario set.** `test-plan.md` and `scenario-scripts.md` are the only copies;
  `design-validation` reuses them. Never write a second plan or scenario file.
- **Every scenario has an `SCN-NNN` ID**, digits only, error and edge scenarios included. The graph
  indexes `SCN-\d+` in `scenario-scripts.md`; `SCN-E01` is never indexed.
- **Findings are `RF-NNN`**, stable and never reused. A retired finding keeps its ID and gains
  `[RETIRED]`.
- **Never write principles, personas or stories.** Governance codifies principles from your
  findings. A finding that challenges a persona or a story is an `action` handoff to its owner.
- **Scenarios use the participant's language and mock data.** "You've finished your report; submit
  it for review" is a scenario. "Click submit" is not.

## Inputs (read-only)

| Phase | Input | What it supplies |
|---|---|---|
| A | `research/user-models/personas/`, `behavioral-archetypes.md` | participant criteria, archetype variations |
| A | `requirements/stories/story-map.md` | the tasks and the stories they cover |
| A | `research/design-brief.md` | success metrics for thresholds |
| A | `design/interaction/state-inventory.md` | error and edge cases to cover |
| B | the session output the designer provides | the evidence; **stop if absent** |
| B | `scenario-scripts.md`, personas, story map | what the tasks intended, the baselines |

A scenario may cite an originating `STU-NNN [[STU-NNN]]` when a study's open question became its
hypothesis. A finding may close a discovery gap; it never becomes a study outcome.

## Phase A — before testing

1. **Test plan.** Copy [`templates/test-plan.tpl.md`](templates/test-plan.tpl.md) to
   `test-plan.md` if absent. Fill the participant criteria from the in-scope personas and
   archetypes, the task list from the scenario IDs, the success thresholds from the design brief,
   and the redesign threshold: the result at which a design is reworked rather than accepted.
2. **Scenario scripts** in `scenario-scripts.md`, one block each:

   ```markdown
   ## SCN-007 — Submit a finished report for review
   Persona: PER-03 [[PER-03]] · Archetype: <name> · Story: DS-012 [[DS-012]]
   Context: <one or two sentences of realistic setup>
   Task: <the goal, with no interface hints>
   Success: <the observable outcome that confirms completion>
   Variation: <an alternate starting condition or boundary case>
   ```

   Cover at least: one scenario per primary story per in-scope persona; one archetype-specific
   path wherever archetypes behave differently; one error recovery per form or submit; one
   permission boundary if access control is in scope; one empty state.

*Done when* the coverage minimums hold and every task row in the plan names a scenario that exists.

## Phase B — after sessions

1. **Confirm there is something new.** Read `_research-log.md`. If no session output has arrived
   since the last run, say so and stop. Otherwise report the sessions, participants and scenarios
   covered.
2. **Read the output against the scenarios:** which tasks succeeded, which failed, and what
   happened that nobody expected.
3. **Record findings** in `research-findings.md`:

   ```markdown
   ## RF-011 — <the finding, specific and observable>
   Type: behavioural | usability | preference | gap · Severity: critical | major | minor | observation
   Frequency: <N of M participants> · Scenario: SCN-007 [[SCN-007]] · Story: DS-012 [[DS-012]]
   Evidence: <quotes, observed actions, error patterns>
   Implication: <what it means for the design or the user model>
   ```

   Frequency matters downstream: governance codifies patterns seen in three or more participants.
4. **Hand challenges to their owners.** For each finding that raises or lowers confidence in a
   persona, or reveals a story gap, a wrong assumption or a story worth deprioritising, file an
   `action` handoff naming the change you recommend:
   `scripts/handoff file --ref PER-03,RF-011 --what "RF-011: <what should change and why>"`.
5. **Propose spec corrections.** A critical finding that contradicts a spec's acceptance criteria
   becomes a proposed edit, as a commented block at the end of the spec. Never apply it yourself.
6. **Log the run** in `_research-log.md`: the date, the sessions, the findings added and the
   handoffs filed.

*Done when* every finding cites its scenario and story, and every persona or story challenge has a
handoff.

Older projects may hold `_increment-flags/` or `governance-input-<date>.md` files from before the
handoff queue. File a handoff for each flag still `pending`, then mark it `handed off`; governance
now reads the findings directly.
