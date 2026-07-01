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
continues: []                     # predecessor STU-NNN in a continuation lineage
continued_by: []                  # set when a successor is created
series: ""                        # series id if this study is one wave of a recurring series
see_also: []                      # STU-NNN with topical overlap but no formal lineage
pending_elicitation: []           # fields the researcher answered TBD; agent re-asks later
tags:
  - study/<topic>
---

# STU-NNN — <Name> [[STU-NNN]]

## Research question(s)
[1–3 sharply phrased questions. RQ1 is required — it is the lens that decides whether a signal belongs in this study.]

- RQ1: <question>
- RQ2: <optional question>

## Hypotheses
[Numbered, study-scoped (H1, H2…). Each carries a verdict slot to be filled at synthesis. Verdicts: confirmed / overturned / partial / unresolved.]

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
- <bullet>

**Out of scope:**
- <bullet — explicit non-targets>

## Success criteria
[How will the researcher know this study answered its questions?]
- <criterion>

## Connection to project context
- Capabilities served: <from design-brief.md, if it exists>
- Value drivers / levers touched: <from value-framework.md, if it exists>
- Personas in scope: <[[PER-NNN]] list, or "personas yet to be defined — this study seeds them">

## Predecessor context
[Only if `continues:` or `series:` is set. Show predecessor RQs and hypotheses with annotation: carried forward / retired / new.]

- Predecessor: [[STU-NNN]] (`<name>`)
- Carried hypotheses: <list>
- Retired hypotheses: <list>
- New hypotheses introduced here: <list>

## Risks / known biases
- <recruiting risk, leading-question risk, sample limitation>

## Timeline
- Fieldwork: <date range>
- Synthesis: <date range>
- Reporting: <date range>

## Amendments
[Append-only log. Every objective amendment mid-flight gets an entry. Material amendments also append to an ADR in `product-context/decisions/` — proposed by the agent, gated by the human (out of Discovery's write-scope).]

- v1 ([DATE]): initial.
