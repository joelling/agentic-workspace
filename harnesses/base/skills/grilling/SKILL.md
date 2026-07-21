---
name: grilling
description: >
  Recommendation-bearing interrogation of a plan, decision, or idea: walk the decision tree
  dependency-ordered, ONE question per turn, every question paired with a recommended answer,
  and act only after shared understanding is confirmed. Facts are looked up; decisions are put
  to the human. Triggers on: "grill me", "grill this plan", "grilling", "stress-test my
  thinking", "interrogate this decision", "one question at a time", "pressure-test the plan".
---

# Grilling — interrogate the plan until it holds

> **Any role (base, cross-cutting)** | Write-scope: none — pure method. Resolved decisions
> land wherever the active role's normal artefacts record them (a spec's rationale, a
> requirement's notes, a study objective); grilling itself files nothing.

Interview the human relentlessly about a plan, decision, or idea until you reach shared
understanding. Walk down each branch of the decision tree, resolving dependencies between
decisions one by one. The method operationalises the base house rule: **always paired with a
recommendation, never a bare question**.

## Dependency check

None — grilling needs only the thing being grilled. But before asking anything: a **fact**
that the corpus, the graph, or the filesystem can answer is looked up (`design-query`, `Read`,
`Grep`), never asked. The **decisions** are the human's — put each one to them and wait.

## Workflow

1. **Map the open decisions.** Enumerate what is actually undecided in the plan and the
   dependency edges between those decisions (which answers unlock which questions).
2. **One question per turn, dependency-ordered.** Ask the question whose answer unblocks the
   most downstream decisions first. Asking multiple questions at once is bewildering — never
   batch them.
3. **Every question carries a recommended answer** with a one-line rationale (the base rule in
   [`CLAUDE.md`](../../CLAUDE.md) → "Clarify, question, and surface consequences"). A bare
   question is a method violation, not rigor.
4. **Wait for the answer** before the next question. The human's answer may re-rank or retire
   whole branches — re-map before continuing.
5. **Close with the resolved-decision summary** — each decision, its answer, and any
   consequence it created — and confirm shared understanding. Only then act.

## Rules

- **Never a bare question.** Recommendation + rationale, every time.
- **Never multiple questions in one turn.**
- **Flag the gap, don't invent.** If a question exposes missing grounding (an uncited claim,
  an untraceable requirement), that is a finding to record — not a hole to fill with
  invention. The traceability chain wins.
- **Do not act until confirmed.** The grill ends with explicit shared understanding, not with
  the questions running out.
- A consequence surfacing in **another role's write-scope** mid-grill → file `/handoff` and
  keep grilling; never switch roles mid-thread.
