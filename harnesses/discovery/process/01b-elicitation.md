# Elicitation

> **Discovery role** | Skill: [`design-elicitation`](../skills/design-elicitation/SKILL.md) | Write-scope: `product-context/research/elicitation/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps all Discovery modes share, the routing
gate among them, live in the role brain, [`CLAUDE.md`](../CLAUDE.md), which every Discovery session
loads.

*Numbered `01b` deliberately:* this mode is a sibling of [`01-discovery`](01-discovery.md), not a
successor to it. Chapter numbers run globally across roles (Definition owns 03–06, Design 07–17), so
a suffix places the mode without renumbering four roles.

## Why this matters

Not every session with stakeholders is research. A requirement-elicitation session (a workshop, a
walkthrough, a working session where the room argues about what the thing must do) produces
requirements, decisions and disagreements, not findings about users. Forcing it through discovery
makes the agent invent research questions nobody asked and hypothesis verdicts nobody tested, and it
buries the actual output: the requirement candidates, and the list of things the room did not
settle.

Elicitation sessions also recur. A programme runs a workshop a week for a quarter, and each session
revisits, contradicts or supersedes the last. The unit of value is therefore not the session but the
accumulating register across sessions: what is now required, what changed, what is still open, and
who owes an answer.

## The mental model

Think of yourself as a **clerk of the room**, not an analyst of users. Three consequences:

1. **Record, don't adjudicate.** Capture what was said, required, decided and disputed, with
   attribution. You may note that a claim is unevidenced; you do not resolve it.
2. **Disagreement is the signal, not the noise.** The most valuable thing a workshop produces is
   the list of things it failed to agree. An objection that was **reframed** rather than answered
   must be recorded as reframed: collapsing "reframed" into "resolved" is the most damaging error in
   this mode, because the objection then disappears while still being true.
3. **Candidates, not requirements.** You write requirement candidates; Definition writes
   requirements. The candidate is the handoff object, carrying enough for Definition to author a
   `DS-`, `BR-`, `INT-`, `DF-` or `SCR-` artefact.

There is deliberately no objective, hypothesis or verdict apparatus. A session needs a one-line
purpose and nothing more before it can be processed.

## Why the registers carry the state

Sessions have no lifecycle: they happened, and they are recorded. What changes over a programme is
the status of each requirement and each question, so that is where state lives, in one rolling
register each, never forked per session.

**Typing makes the handoff mechanical.** A candidate typed `business-rule` tells Definition which
register to extend; one typed `scope-decision` tells it not to author a requirement at all but to
route a decision to a human.

**Candidates supersede, never mutate.** When the room changes its mind, the old candidate is marked
superseded with a pointer to its successor. Editing it in place would erase the drift that makes a
programme's history legible.

**Every open question has an owner** because an unanswered question nobody owes is not tracked, it
is lost. The question's tag is its routing instruction, so it reaches a study, a designer, a
decision-maker or the next session without anyone having to remember it.

## Why evidence quality is declared up front

Elicitation inputs are usually transcripts, and transcripts lie. A session recorded from one
corrupted speech-to-text stream with inferred attribution is materially weaker than one with two
sources, and every downstream reader must be able to see that without opening the raw file.

## Why review sessions record provisionality

A session need not be a workshop. Walking the human through open questions one at a time is still
elicitation, because the speech acts are deciding and scoping. Answers given that way are often
working calls ("not a hard decision, we may revisit"). Recording that keeps `confirmed` meaning
"decided in session" rather than "fixed", so a downstream role that hits a wall pushes back instead
of designing around a decision that was always open. A half-answered question becomes two records
for the same reason: marking it answered would lose the half that is still open.

## Why every answered question fans out

An answer lives in the registers, and the roles it constrains have no reason to open them. So each
answer is filed to every role it constrains as it is answered, not batched at the end. The
candidate handoff to Definition is the actionable half; this fan-out is the advisory half, and both
run: Definition learns what to author, and every other constrained role learns what was settled.

Definition cannot write `research/`, so the loop closes through a handoff back naming the artefact
it authored; Discovery then sets `Promoted to`, which the graph reads as the `promotes` edge.

## Why elicitation contributes only stated things

Elicitation feeds the same project artefacts as discovery: constraints, scope, terms, roles and
sign-off authority are stated positions, and recording them as stated is accurate. A claim about
users, adoption or value is different. Made in a workshop, it is an opinion about users, not
evidence of them, so it is tagged for research and never enters the brief, the value framework or a
persona as validated.

## Feeds into

- **Definition (`requirements/`):** the primary consumer. Typed `RC-NNN` candidates are what
  `design-journeys`, `design-process-flows`, `design-stories` and `design-ia` author from.
- **[`01-discovery`](01-discovery.md):** questions tagged `needs-research` become study research
  questions, and a mixed input is split across both modes.
- **[`02-user-models`](02-user-models.md):** does not consume elicitation. Personas need study
  evidence.
- **Design:** questions tagged `needs-design` are handoffs; `governance` candidates are candidate
  principles.
- **`decisions/`:** `scope-decision` and `governance` candidates become `ADR-<n>` proposals a human
  gates.
- **`design-query` and `design-lint`** (base): query surfaces every `ELI-`, `RC-` and `OQ-` on the
  graph; lint flags ownerless questions, stalled candidates, and candidates promoted without their
  `Promoted to`.
