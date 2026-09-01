<!-- artifact: product-context/research/studies/STU-NNN_<slug>/study-objective.md | mode: design-discovery | updated: [DATE] | evidence: — -->
---
id: STU-NNN
slug: <kebab-slug>
name: <Human-readable study name>
status: planned                   # planned | active | synthesis | concluded | abandoned | superseded
phase: pre-fieldwork              # pre-fieldwork | mid-fieldwork | analysis | concluded
start_date: [DATE]
expected_end_date: [DATE]
actual_end_date: ""
researcher_lead: <name or role>
stakeholders: []
supersedes: []
superseded_by: []
continues: []                     # predecessor STU-NNN
continued_by: []                  # set when a successor is created
series: ""                        # id shared by waves of a recurring series
see_also: []                      # STU-NNN with topical overlap, no formal lineage
pending_elicitation: []           # fields the researcher answered TBD; agent re-asks later
tags:
  - study/<topic>
---

# STU-NNN: <Name> [[STU-NNN]]

## Research question(s)
[1–3 questions, one line each. RQ1 is required: the lens deciding whether a signal belongs in this study.]

- RQ1: <question>
- RQ2: <optional question>

## Hypotheses
[One line per hypothesis, study-scoped (H1, H2…). Each carries a verdict slot filled at synthesis. Verdicts: confirmed / overturned / partial / unresolved.]

| ID | Hypothesis | Verdict | Verdict evidence |
|----|------------|---------|------------------|
| H1 | <statement> | _unresolved_ | _to be filled at synthesis_ |
| H2 | <statement> | _unresolved_ | _to be filled at synthesis_ |

## Target participants / sources
| Type | Criteria | Target n | Recruited n |
|------|----------|----------|-------------|
| Primary user | <criteria> |  |  |
| Secondary user |  |  |  |
| Document corpus | <which docs> |  |  |

## Methods
- Interviews: <semi-structured / contextual inquiry / unmoderated>
- Surveys: <if applicable>
- Document review: <which doc set>
- Other: <field observation / diary study / analytics pull>

## Scope
**In scope:**
- <one line each>

**Out of scope:**
- <one line each; explicit non-targets>

## Success criteria
[One criterion per line: what shows the questions are answered?]
- <criterion>

## Connection to project context
[One line each.]
- Capabilities served: <from design-brief.md, if it exists>
- Value drivers / levers: <from value-framework.md, if it exists>
- Personas in scope: <[[PER-NNN]] list, or "yet to be defined; this study seeds them">

## Predecessor context
[One line each. Only if `continues:` or `series:` is set. Show predecessor RQs and hypotheses with annotation: carried forward / retired / new.]

- Predecessor: [[STU-NNN]] (`<name>`)
- Carried hypotheses: <list>
- Retired hypotheses: <list>
- New hypotheses: <list>

## Risks / known biases
[One line each.]
- <recruiting risk, leading-question risk, sample limitation>

## Timeline
- Fieldwork: <date range>
- Synthesis: <date range>
- Reporting: <date range>

## Amendments
[Append-only log, one line per entry, for every mid-flight amendment. Material amendments also append to an ADR in `product-context/decisions/`: proposed by the agent, gated by the human, out of Discovery's write-scope.]

- v1 ([DATE]): initial.
