---
name: design-research
description: >
  Two-phase evaluative research mode. Phase A (init): writes scenario scripts + a test plan —
  research instruments derived from personas, archetypes, and the story map; runs once before
  build. Phase B (synthesis): synthesizes completed usability/field results into research
  findings (RF-NNN), flags persona/story revisions, and prepares behavioural evidence for
  governance Phase B. Creates artefacts into product-context/design/research/. Triggers on:
  "research", "scenario scripts", "test plan", "usability scenarios", "usability testing",
  "research synthesis", "findings", "persona confidence", "story gap from research", or when
  usability research is done and findings need synthesizing back. Never codifies design
  principles — that is governance's job.
---

# Design Research — planning + synthesis

> **Quick reference**
> - **Phase A** writes the research instruments: scenario scripts and a test plan, derived from personas and stories. It runs once, before build.
> - **Phase B** synthesizes completed research into findings, flags persona and story revisions, and feeds governance Phase B. It requires actual research output to exist.
> - **Hard rule:** this mode never writes principles. Only `design-governance` Phase B writes `GP-NNN` entries.

> **Write-scope.** Write-scope is the set of paths a mode may write to. This mode writes only to
> `product-context/design/research/`.
>
> This mode does **evaluative** research. Evaluative research asks whether the designed thing
> works, once there is something to test. It is distinct from the **generative** research the
> **Discovery** role produces in `research/studies/`, which explores the problem before a design
> exists. Discovery's `research/studies/` is read-only to this role.
>
> Phase B *flags* persona and story revisions rather than making them. It does not edit
> `research/` or `requirements/`; those belong to Discovery and Definition. A flag is a hand-off:
> you record what should change, and the owning role decides whether to change it.

## Boundary with Discovery

Discovery is generative and runs before build. Design research is evaluative and runs after
personas, stories, and scenarios exist.

| | Discovery | Design research |
|---|---|---|
| Kind of research | generative | evaluative |
| When it runs | pre-build | after personas, stories and scenarios exist |
| Its unit of output | the study, `STU-NNN` | the finding, `RF-NNN` |

Design research stays finding-centric. Finding-centric means `RF-NNN` findings are its unit of
output; it never creates studies of its own.

Two directions of reference are allowed between the two roles:

- A Phase A scenario may cite an originating `[[STU-NNN]]`. Do this when a discovery study left a
  question unresolved and that question became the scenario's testable hypothesis.
- A Phase B finding may close a discovery gap. It never retroactively becomes a study outcome.

When you are unsure how to route an input, that call belongs to Discovery's routing gate. The
routing gate is Discovery's test for which container a raw input belongs in. Defer to the
Discovery role rather than deciding here.

## Dependency check

### Phase A — warn if missing, and continue

This mode reads all of these and writes none of them. Note any that are absent, then proceed. A
missing artefact here never blocks the run.

| Artefact | What it supplies |
|---|---|
| `research/user-models/personas/` | participant criteria and scenario context |
| `research/user-models/behavioral-archetypes.md` | archetype-specific scenario variations |
| `requirements/stories/story-map.md` | task list and story coverage |
| `research/design-brief.md` | success metrics for test thresholds |
| `product-context/design/interaction/state-inventory.md` | error and edge-case coverage |

### Phase B — exit if absent

Each of these must be present. If one is missing, exit.

| Artefact | What it supplies |
|---|---|
| Completed research output: session notes, test results, field observations | the evidence itself; the designer provides it |
| `product-context/design/research/scenario-scripts.md` | the intended tasks to interpret findings against |
| `research/user-models/personas/` | the baseline for assessing confidence change |
| `requirements/stories/story-map.md` | the basis for identifying story gaps |

## Step 0 — ground & check staleness

**Phase A, on a first run.** Note which artefacts are available and proceed regardless. Then run
the value-alignment check. If `research/value-framework.md` exists, verify that your scenarios
trace to user needs documented there.

**Phase B, on synthesis.** Check `product-context/design/research/_research-log.md` for the date
of the last run. Confirm that new research output has arrived since that date. If none has, exit.
Otherwise report the accumulation scope, which is what has built up since the last run.

**Either phase.** Run `scripts/sync-status` to check staleness, then bump provenance on any output
you changed.

## Workflow — Phase A: init

### Step 1 — copy the test-plan template

Copy `templates/test-plan.tpl.md` to `product-context/design/research/test-plan.md`, if that file
does not already exist. The template pre-seeds the methodology, the metric frameworks, and the
analysis-plan format.

Then fill the PROJECT-SPECIFIC sections. Each draws on a different source:

| Section | Where its content comes from |
|---|---|
| Participant criteria | the in-scope personas and archetypes |
| Task list | the `SCN-NNN` ids in the scenario scripts |
| Success thresholds | `design-brief.md` |

### Step 2 — write scenario scripts

Write task-based scenarios grounded in persona context. Phrase them in **user language**, the
words a participant would use, rather than in system or UI language. Use this shape:

```markdown
**SCN-NNN**
Persona: [name]   Archetype: [name]   Story reference: DS-NNN

Context: [1–2 sentence realistic setup]
Task: [the goal to perform — no UI hints]
Success criteria: [observable outcome confirming completion]
Edge case variation: [alternate starting condition or boundary case]
```

Meet these coverage minimums:

- At least one scenario per primary story, per in-scope persona.
- At least one archetype-specific path wherever behaviour differs between archetypes.
- At least one error-recovery scenario per form or submit.
- At least one permission-boundary scenario, if RBAC is in scope.
- At least one empty-state scenario.

Create `product-context/design/research/scenario-scripts.md`.

## Workflow — Phase B: synthesis

### Step 0 — confirm accumulation

Check `_research-log.md`. If no new output has arrived since the last run, exit. Otherwise report
the sessions, the participants, and the scenarios covered.

### Step 1 — read all research output

Cross-reference it against the scenario scripts. Establish which tasks succeeded, which failed,
and which produced unexpected behaviour.

### Step 2 — document findings (RF-NNN)

Record each finding in `product-context/design/research/research-findings.md`, using this shape:

```markdown
## RF-[NNN] — [finding statement — specific and observable]
**Type:** behavioural | usability | preference | gap
**Frequency:** [N of N participants]
**Severity:** critical | major | minor | observation
**Scenario reference:** SCN-NNN     **Story reference:** DS-NNN
**Evidence:** [quotes, observed actions, error patterns]
**Implication:** [what it means for the design or user model]
```

### Step 3 — write persona increment flags

An **increment flag** is a record of a change another role should consider making. You write the
flag; the owning role decides whether to act on it.

Persona increment flags go to
`product-context/design/research/_increment-flags/user-models-<YYYYMMDD>.md`. They are a hand-off
to Discovery. Each one records four things:

- the confidence change: up, down, or gap-revealed
- the evidence, as an `RF-NNN` reference
- the recommended action
- `Status: pending`

### Step 4 — write story increment flags

Story increment flags go to
`product-context/design/research/_increment-flags/stories-<YYYYMMDD>.md`. They are a hand-off to
Definition. Type each one as gap, assumption-change, or deprioritize-candidate.

### Step 5 — write the governance input

Write `product-context/design/research/governance-input-<YYYYMMDD>.md`. This file is the
behavioural evidence stream that governance reads. It carries behavioural patterns seen in three
or more participants, contradictions, and observed conventions.

Governance decides whether any of that qualifies as a design principle. This mode never makes
that call.

Produce this file on every Phase B run, even when it holds no codifiable patterns. An empty file
is itself evidence: it records that nothing reached the threshold this round.

### Step 6 — update the research log

Append a run record to `_research-log.md`.

## Create — paths, provenance, traceability

A provenance header records what an artefact was derived from, and when. Stamp one on first
write, then bump the delta each time you re-process:

```
<!-- artifact: product-context/design/research/research-findings.md | mode: design-research | updated: <DATE> | evidence: scenario-scripts.md@vN, sessions@<date> -->
```

`RF-NNN` ids are stable scaffolding sitting under the workspace's `SPEC-`/`ADR-` chain. A
critical finding feeds back as a correction to a spec's acceptance criteria. Propose that
correction; never auto-apply it.

Create parent directories on first write. Never write outside
`product-context/design/research/**`.

## ClawVault overlay

Findings emit `RF-NNN` ids, and reference personas as `PER-NNN` and stories as `DS-NNN`.

The ClawVault convention is that every id appears twice on the same line, once in plain form and
once in `[[wikilink]]` form. The plain id stays the foreign key. The wikilink is the graph edge
that `scripts/clawvault-index` traverses. Three examples:

- A finding heading is plain: `### RF-011 — {headline}`. Its body then opens with `RF-011 [[RF-011]]`.
- A persona link reads `Observed in: PER-03 [[PER-03]]`.
- An increment flag reads `confidence evidence-thin → evidence-grounded, grounded in RF-011 [[RF-011]]`.

There is no separate `WIKI/` tree. The finding artefact is itself the graph node. `design-query`
Phase A indexes that node, then links the persona, story, and principle nodes to it.

## Output checklist

### Phase A
- [ ] `product-context/design/research/test-plan.md` — template filled `[hybrid template]`
- [ ] `product-context/design/research/scenario-scripts.md` — SCN-NNN scenarios `[synthesis]`

### Phase B
- [ ] `product-context/design/research/research-findings.md` — RF-NNN findings `[synthesis]`
- [ ] `product-context/design/research/_increment-flags/user-models-<date>.md` — persona flags `[synthesis]`
- [ ] `product-context/design/research/_increment-flags/stories-<date>.md` — story flags `[synthesis]`
- [ ] `product-context/design/research/governance-input-<date>.md` — behavioural evidence stream `[synthesis]`
- [ ] `product-context/design/research/_research-log.md` — run record `[synthesis]`

## Rules

- This mode writes findings and increment flags. It never writes principles. Only governance
  Phase B codifies `GP-NNN`.
- Phase B requires actual research output. Check the log, and synthesize only where evidence
  exists.
- Increment flags are hand-offs to the owning role: Discovery for personas, Definition for
  stories. That role decides whether to apply the change.
- Scenario scripts use persona context and mock data. "Click submit" is not a scenario; "You've finished your report — submit it for review" is.
- `RF-NNN` ids are stable and are never reused. A retired finding keeps its id and gains a
  `[RETIRED]` marker.
- Every Phase B run produces a governance-input file, even when that file is empty.
