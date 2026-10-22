---
name: design-elicitation
description: >
  Records recurring requirement-elicitation sessions — workshops, working sessions, stakeholder
  walkthroughs — where the room decides what to build. Produces a per-session record plus two
  rolling registers: requirement candidates (RC-NNN, typed to their Definition destination) and
  open questions (OQ-NNN, each with an owner). Deliberately carries no research apparatus: no
  research questions, no hypotheses, no verdicts and nothing to conclude — a one-line purpose is the
  whole ceremony. Classifies every disagreement, so an objection that was reframed rather than answered
  stays visible. Creates into product-context/research/elicitation/. Triggers on: "process this
  workshop transcript", "requirement gathering", "requirements workshop", "requirements session",
  "elicitation", "new session", "another session", "what did we agree", "what's still open", "requirement candidates",
  "open questions", "ELI-", "RC-", "OQ-", "workshop notes", "working session", "stakeholder
  session", "client walkthrough", "meeting transcript", or when a transcript captures stakeholders
  setting requirements rather than users being studied. Upstream: none — this is an entry point.
  Hands off to the Definition role.
---

# Elicitation: stakeholder sessions into requirement candidates

> **Discovery role.** Writes under `product-context/research/elicitation/`, plus the shared Tier 3
> artefacts at `research/`, stated content only. Run **Before you write** (the routing gate first)
> and **Close out** in the Discovery role rules. Templates are in `templates/`. Why: chapter
> [`01b-elicitation.md`](../../process/01b-elicitation.md).

A session (`ELI-NNN`) records stakeholders deciding what to build. The session has no lifecycle; the
two rolling registers carry the state: requirement candidates (`RC-NNN`), the handoff object to
Definition, and open questions (`OQ-NNN`).

## Hard rules

- **No research apparatus.** No research questions, hypotheses, verdicts or "concluded". A
  one-line purpose is the whole ceremony.
- **A stakeholder claim is not user evidence.** Tag it `needs-research`; it never enters a project
  artefact as validated and never grounds a persona.
- **Classify every disagreement** (below). `reframed` and `conceded-feasible` read as agreement in a
  transcript and are not; recording a reframed objection as resolved is the most damaging error in
  this mode.
- **Every requirement is a row and every open question has an owner**, even if the owner is
  "unassigned — needs assigning". Nothing lives in prose only.
- **Registers are rolling, never forked**: one `RC` register and one `OQ` register across all
  sessions.
- **Candidates supersede, never mutate.** A changed requirement gets a successor and a `superseded`
  pointer.
- **Declare evidence quality up front** in every session record.
- **Provisionality is recorded, not assumed away**, in the session record, on the registers and in
  every handoff. `confirmed` means decided in session, never fixed.
- **A half-answered question is two records**: close the settled part, open a new `OQ` for the
  rest.
- **A reconciliation across sessions is the synthesist's reading** until the human confirms it.
- **Elicitation produces** candidates, questions and a faithful record; never personas, journeys,
  stories, business rules, specs or verdicts.

## Extraction radar

Scan the session for these before writing the record.

| Signal type | Example | Routes to |
|---|---|---|
| Stated requirement | "each line item must be signed off separately" | `RC-NNN`, typed |
| Decision | "we prescribe this structure" | session record, Decisions; a material one is also an `ADR-<n>` proposal |
| Disagreement | an objection and its response | session record, Disagreement log, classified |
| Constraint | commercial, contractual, regulatory, timeline, technical | `RC` typed `non-functional`, and `design-brief.md` constraints |
| Scope statement | "that sits outside the product" | `RC` typed `scope-decision`, and `design-brief.md` scope |
| Owner / sign-off authority | who authors, signs off, countersigns | `stakeholder-map.md`, as stated |
| Open question | anything asked and not answered | `OQ-NNN`, with an owner |
| Action | "send me the spec set" | session record, Actions, with an owner |
| Terminology | domain words, abbreviations, product names | `domain-glossary.md` |
| Claim about users or value | "adoption will follow" | session record only, tagged `needs-research` |
| Magnitude | "200 rows", "2 days" | session record, Magnitudes, marked *claim, not measurement* |

## Disagreement classes

| Class | Meaning |
|---|---|
| `decided` | Argued and settled, with a stated reason. Record the reason. |
| `reframed` | The objection was **not answered**; the question was recast so it no longer applied. Record the objection and the recast, and keep the item live. |
| `deferred` | Explicitly parked: an `OQ` with an owner. |
| `contested` | Live disagreement, no resolution attempted: an `OQ`. |
| `conceded-feasible` | "Yes, we could do that": feasibility granted, decision not taken. An `OQ` tagged `needs-decision`. |

## The registers

**Requirement candidates** (`requirement-candidates.md`, from `templates/requirement-candidates.md`):

| Field | Meaning |
|---|---|
| Candidate | One sentence in requirement voice, free of technology and UI |
| Type | Its Definition destination: `story` · `business-rule` · `exception` · `integration` · `data-flow` · `screen/IA` · `non-functional` · `scope-decision` · `governance` |
| Raised in / by | `[[ELI-NNN]]`, plus later sessions that touched it; who asked for it |
| Status | `raised` → `confirmed` → `promoted`, or `superseded` / `withdrawn` |
| Confidence | `asserted` (one voice, no pushback) · `agreed` (the room converged) · `contested` |
| Blocked by | `OQ` IDs that must be answered before Definition can author it |
| Promoted to | The Definition artefact's ID once authored; empty until then |

A rationale note per candidate records why the room wanted it and any dissent.

**Open questions** (`open-questions.md`, from `templates/open-questions.md`): the question, where it
was raised, who owes the answer, what it blocks, its status (`open` · `answered` · `dropped`) and a
tag that suggests where it goes. The tag is a prior, not the answer: route by what the answer
actually settles.

| Tag | Usually goes to |
|---|---|
| `needs-research` | a research question for a `design-discovery` study |
| `needs-design` | a handoff to Design |
| `needs-decision` | an `ADR-<n>` proposal for a human |
| `needs-information` | re-asked of the human next session |

## Step 0: session start

Read `elicitation/_register.md` (and the two registers) and surface: candidates still `raised`
after two or more sessions (stalled: ask why); `OQ`s open with a named owner (re-ask one);
candidates `confirmed` and unblocked (ready for Definition, Stage C). Check
`product-context/inbox/`. Then ask what the session is for.

## Stage A: capture

1. The routing gate has sent it here; a mixed input is already split.
2. Assign the next `ELI-NNN` from `_register.md` and create
   `research/elicitation/sessions/ELI-NNN_<slug>/`. Ask only: "One line: what was this session
   for?" and "Which track does it belong to, and which session number is it in that track?" A
   track is the recurring thread of sessions (for example `ai-pdlc-workshops`); the session number
   counts the real-world series, which may differ from the `ELI-NNN` if earlier sessions were filed
   elsewhere.
3. Keep the raw source as `raw-transcript.md` only if the workspace holds the only copy; otherwise
   reference its durable location.
4. Write `session-record.md` from `templates/session-record.md`: evidence quality (sources and
   count, triangulation, attribution reliability, unresolved names; mark reconstructed wording and
   residual doubt `[?]`), participants, key moments, quotes, decisions, the classified
   disagreement log, signals, magnitudes, actions.
5. Add `RC-NNN` rows (typed, attributed, with status, confidence and blocked-by) and `OQ-NNN` rows
   (owned, tagged, with what they block).
6. If the session warrants an analytical layer, write `session-reading.md` from
   `templates/session-reading.md`: one page at most, your interpretations labelled as yours.
7. Add the session to `_register.md` (from `templates/register.md` on first use).

**Review sessions.** Walking the human through open questions one at a time is elicitation too:
the speech acts are deciding and scoping. It uses the same registers and one-line purpose, and
must record provisionality verbatim ("not a hard decision, may be revisited") and split a
half-answered question into two records. Most of its fan-out is `context`: the point is that the
decision reaches the role, not that it commissions a task.

## Stage B: reconcile across sessions

When the track already has sessions:

- Advance each touched candidate's status, or supersede it with a successor. Never rewrite one in
  place.
- Close each answered `OQ` with the answer and its source, then fan it out at once (the role
  rules' close-out, step 4). Record the handoff IDs, or "constrains nobody", in `_register.md`
  under the session.
- Name each reversal in `session-reading.md`: both positions, and whether the room acknowledged the
  earlier one. A reconciliation you construct is labelled as yours and flagged for the human.
- Update the track table in `_register.md`.

## Stage C: hand off ready candidates

Candidates that are `confirmed` with nothing in `Blocked by` go to Definition in one `action`
handoff, grouped by type:

```bash
scripts/handoff file --to definition \
  --what "RC-007, RC-011 (business-rule); RC-009 (integration) confirmed in ELI-003" \
  --ref "ELI-003, RC-007, RC-011, RC-009" \
  --why "<the pain or constraint driving them>" --needs "<what authoring them unblocks>"
```

`scope-decision` and `governance` candidates become `ADR-<n>` proposals for a human instead.

Definition cannot write `research/`, so it closes the loop with an `action` handoff back naming the
artefact it authored. On that ticket, set the candidate's `Promoted to` and its status `promoted`,
then close the ticket. `scripts/graph-compile` reads `Promoted to` as the `promotes` edge.

## Tier 3: stated content only

Elicitation feeds the same project artefacts as discovery, but contributes stated things, never
evidenced ones:

- `domain-glossary.md`: freely.
- `design-brief.md`: constraints and scope freely; problem statement and principles only where the
  session states them as decisions.
- `stakeholder-map.md`: roles, ownership and sign-off authority, as stated.
- `value-framework.md`: drivers and levers only as stakeholder-asserted, marked as such.
- `competitive-analysis.md`: tools and systems referenced.
- Never personas, and never a value claim recorded as validated.

*Done when* the session record declares its evidence quality and classifies every disagreement,
every requirement is an `RC` row and every question an owned `OQ` row, every answered question has
fanned out, and ready candidates are handed to Definition.
