---
name: grilling
description: >
  Recommendation-bearing interrogation of a plan, decision, or idea: walk the decision tree
  dependency-ordered, one question per turn, every question paired with a recommended answer,
  and act only after shared understanding is confirmed. Facts are looked up; decisions are put
  to the human. Triggers on: "grill me", "grill this plan", "grilling", "stress-test my
  thinking", "interrogate this decision", "one question at a time", "pressure-test the plan".
---

# Grilling — interrogate the plan until it holds

> **Any role (base, cross-cutting)** | Write-scope: none. Grilling is a pure method and files
> nothing itself. Resolved decisions land wherever the active role's normal artefacts already
> record them: a spec's rationale, a requirement's notes, or a study objective.

Interview the human relentlessly about a plan, decision, or idea until you reach shared
understanding. **Shared understanding** means the human has confirmed that the two of you hold
the same picture of what was decided and why.

Walk down each branch of the decision tree, resolving dependencies between decisions one by
one. The method operationalises the base house rule:
**always paired with a recommendation, never a bare question**. Every question you put to the human
arrives with a recommended answer
beside it, so they are choosing between options you have set out rather than answering an open
prompt.

## Dependency check

None. Grilling needs only the thing being grilled.

Before asking anything, sort what you need into two kinds.

- A **fact** is anything the corpus, the graph, or the filesystem can answer. Look it up with
  `design-query`, `Read`, or `Grep`. A fact is never asked.
- A **decision** belongs to the human. Put each one to them and wait for their answer.

## Workflow

1. **Map the open decisions.** Enumerate what is actually undecided in the plan. Enumerate the
   dependency edges between those decisions as well, meaning which answers unlock which
   questions.
2. **One question per turn, dependency-ordered.** Ask the question whose answer unblocks the
   most downstream decisions first. **Dependency-ordered** means the sequence follows those
   edges, rather than the order the topics happen to appear in. Asking multiple questions at
   once is bewildering, so never batch them.
3. **Every question carries a recommended answer** with a one-line rationale. This is the base
   rule set out in [`CLAUDE.md`](../../CLAUDE.md) under
   "Clarify, question, and surface consequences".
   A bare question is a method violation, not rigor.
4. **Wait for the answer** before the next question. The human's answer may re-rank or retire
   whole branches, so re-map before continuing.
5. **Close with the resolved-decision summary.** State each decision, its answer, and any
   consequence it created. Then confirm shared understanding. Only then act.

## Rules

- **Never a bare question.** Give a recommendation and a one-line rationale, every time.
- **Never multiple questions in one turn.** Ask one question per turn, then wait.
- **Flag the gap** rather than inventing what is absent. If a question exposes missing
  grounding, such as an uncited claim or an untraceable requirement, that is a finding to
  record. It is not a hole to fill with invention. The traceability chain wins.
- **Do not act until confirmed.** The grill ends with explicit shared understanding. Running
  out of questions is not the same thing.
- When a consequence surfaces in **another role's write-scope** mid-grill, file `/handoff` and
  keep grilling. Never switch roles mid-thread.
