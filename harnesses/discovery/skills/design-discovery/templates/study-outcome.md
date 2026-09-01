<!-- artifact: product-context/research/studies/STU-NNN_<slug>/study-outcome.md | mode: design-discovery | updated: [DATE] | evidence: study-objective.md@vN, qualitative-synthesis.md@vN, quantitative-synthesis.md@vN, document-synthesis.md@vN -->
---
id: STU-NNN
status: concluded                 # concluded | abandoned
concluded_date: [DATE]
objectives_met: partial           # full | partial | none
---

<!-- Answer first, evidence after (BLUF): the headline is written for someone who reads only that section. -->

# STU-NNN: <Name> Outcome [[STU-NNN]]

## Headline answer
[2–3 sentences. What do we now know that we didn't before?]

## Research question verdicts
| RQ | Answer | Confidence | Evidence |
|----|--------|-----------|----------|
| RQ1 | <answer> | high / medium / low | <input citations> |
| RQ2 | <answer> | high / medium / low | <input citations> |

## Hypothesis verdicts
[One row per hypothesis: restate from study-objective.md, then fill verdict and evidence.]

| ID | Hypothesis | Verdict | Evidence | Notes |
|----|------------|---------|----------|-------|
| H1 | <restated> | confirmed / overturned / partial / unresolved | <input citations> | <surprise, nuance, scope> |
| H2 | <restated> | confirmed / overturned / partial / unresolved | <input citations> |  |

## Gaps remaining
[One line each. What this study aimed to answer but could not; seeds a follow-on study or `design-research` Phase A (Design role). Unresolved `pending_elicitation:` items from study-objective.md land here with one-line justifications.]

- <gap>

## New questions surfaced
[One line each: questions nobody anticipated at the start, candidates for follow-on studies.]

- <question>

## Comparative deltas
[One line per delta; only if `continues:` or `series:` is set: confirmed/contradicted findings versus the predecessor, new gaps, scope drift.]

- Versus [[STU-NNN]]: <delta>

## Downstream effects
[One line per consumer: which downstream artefacts this study informs or revises. It names them; their owning roles act, since they live outside Discovery's write-scope.]

- `design-brief.md`: <effect>
- `value-framework.md` (levers): <effect>
- `stakeholder-map.md`: <new roles surfaced>
- Personas: <which [[PER-NNN]] this seeds or revises; pending design-user-models pickup>
- `domain-glossary.md`: <new terms>
- Requirements (Definition role): <signals that should become or revise a requirement>
- Principles (Design governance): <signals worth elevating to a principle>

## Decision record entry
[1–2 sentences per field. The decision this outcome settles. Discovery proposes it as an `ADR-<n>` in `product-context/decisions/` for the human to gate; it never writes `decisions/`.]

```
## [DATE] — STU-NNN concluded
Decision: <what the outcome decides>
Evidence: <STU-NNN, hypothesis verdicts, key citations>
Trade-off: <what was rejected / set aside>
Affects: <design-brief.md, personas, requirements, ...>
```
