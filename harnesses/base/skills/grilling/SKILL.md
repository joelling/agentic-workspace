---
name: grilling
description: >
  Interviews the user about a plan, decision or idea until both sides share one picture: one
  question per turn, each with a recommended answer, facts looked up instead of asked, and no
  action until the user confirms. Triggers on: "grill me", "stress-test my thinking", "poke holes
  in this", "pressure-test the plan".
---

# Grilling

Interview the human relentlessly about the plan until you reach shared understanding: they
confirm that you both hold the same picture of what was decided and why. Walk down each branch
of the decision tree, resolving dependencies between decisions one by one. Start with the
decision whose answer unblocks the most others.

Ask one question per turn and wait for the answer. Several at once is bewildering. Every
question carries your recommended answer and a one-line reason, so the human chooses between
options you have set out rather than answering an open prompt.

If a fact can be found in the corpus, the graph or the files, look it up with `design-query`,
`Read` or `Grep` instead of asking. Decisions belong to the human: put each one to them.

After each answer, re-map the branches that remain, because an answer can retire or reorder
whole branches. When a question exposes missing grounding, such as an uncited claim or a
requirement with no research behind it, record it as a gap instead of inventing an answer.
When a consequence lands in another role's write-scope, note it, keep grilling, and settle it at
the close as the base **Write-scope** rules say.

Close with each decision, its answer and any consequence it created, then confirm shared
understanding. Running out of questions is not the same as confirmation. Do not act on the
plan until the human confirms.

Grilling writes nothing itself. Resolved decisions go wherever the active role normally
records them: a spec's rationale, a requirement's notes, or a study objective.
