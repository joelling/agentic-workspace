<!-- artifact: product-context/research/studies/STU-NNN_<slug>/study-outcome.md | mode: design-discovery | updated: [DATE] | evidence: study-objective.md@vN, qualitative-synthesis.md@vN, quantitative-synthesis.md@vN, document-synthesis.md@vN -->
---
id: STU-NNN
status: concluded                 # concluded | abandoned
concluded_date: [DATE]
objectives_met: partial           # full | partial | none
---

# STU-NNN — <Name> Outcome [[STU-NNN]]

## Headline answer
[2–3 sentences. What do we now know that we didn't before? Write this as if for someone who only reads this section.]

## Research question verdicts
| RQ | Answer | Confidence | Evidence |
|----|--------|-----------|----------|
| RQ1 | <answer> | high / medium / low | <input citations> |
| RQ2 | <answer> | high / medium / low | <input citations> |

## Hypothesis verdicts
[Restate each hypothesis from study-objective.md and fill the verdict and evidence.]

| ID | Hypothesis | Verdict | Evidence | Notes |
|----|------------|---------|----------|-------|
| H1 | <restated> | confirmed / overturned / partial / unresolved | <input citations> | <surprise, nuance, scope> |
| H2 | <restated> | confirmed / overturned / partial / unresolved | <input citations> |  |

## Gaps remaining
[What this study aimed to answer but could not. Becomes the seed for a follow-on study or for `design-research` Phase A (Design role). Any unresolved `pending_elicitation:` items from study-objective.md are captured here with a one-line justification.]

- <gap>

## New questions surfaced
[Questions raised that nobody anticipated at the start. Candidates for follow-on studies.]

- <question>

## Comparative deltas
[Only if `continues:` or `series:` is set on the objective. Show deltas from predecessor study — confirmed/contradicted findings, new gaps, scope drift.]

- Versus [[STU-NNN]]: <delta>

## Downstream effects
[Which downstream artefacts this study informs or revises. Names the consumers; it does not write them — they live outside Discovery's write-scope and are picked up by their owning roles.]

- `design-brief.md`: <effect>
- `value-framework.md` (levers): <effect>
- `stakeholder-map.md`: <new roles surfaced>
- Personas: <which [[PER-NNN]] this seeds or revises — pending design-user-models pickup>
- `domain-glossary.md`: <new terms>
- Requirements (Definition role): <signals that should become or revise a requirement>
- Principles (Design governance): <signals worth elevating to a principle>

## Decision record entry
[The decision this outcome settles. Discovery proposes it; the agent offers an `ADR-<n>` in `product-context/decisions/` for the human to gate — Discovery does not write `decisions/` itself.]

```
## [DATE] — STU-NNN concluded
Decision: <what the outcome decides>
Evidence: <STU-NNN, hypothesis verdicts, key citations>
Trade-off: <what was rejected / set aside>
Affects: <design-brief.md, personas, requirements, ...>
```
