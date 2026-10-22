# Elicitation

> **Discovery role** · Mode: `design-elicitation` · Method SSOT for this chapter.
> Writes only under `product-context/research/elicitation/`. Change this chapter through the
> `workflow-update` skill, which propagates to the SKILL.md.
>
> *Numbered `01b` deliberately:* this mode is a **sibling** of [`01-discovery`](01-discovery.md), not a
> successor to it. The chapter numbers run globally across roles (Definition owns 03–06, Design 07–17),
> so a suffixed number inserts the mode in the right conceptual place without renumbering four roles.

## Why this matters

Not every session with stakeholders is research. A **requirement-elicitation session** — a workshop, a
walkthrough, a working session where the room argues about what the thing must do — produces
*requirements, decisions and disagreements*, not *findings about users*. Forcing it through
[`01-discovery`](01-discovery.md) makes the agent invent research questions nobody asked and hypothesis
verdicts nobody tested, and it buries the actual output: the requirement candidates, and the list of
things the room did not settle.

Elicitation sessions also **recur**. A programme runs a workshop a week for a quarter; each session
revisits, contradicts, or supersedes the last. The unit of value is therefore not the individual session
but the **accumulating register** across sessions — what is now required, what changed, what is still
open, and who owes an answer.

This mode exists so that raw stakeholder sessions have a home that is honest about what they are, and so
that the requirements they contain reach the Definition role in a shape it can act on.

## The mental model

Think of yourself as a **clerk of the room**, not an analyst of users.

Three consequences:

1. **Record, don't adjudicate.** A session's job is to capture what was said, required, decided and
   disputed — with attribution. You may note that a claim is unevidenced; you do not resolve it.
2. **Disagreement is the signal, not the noise.** The most valuable thing a workshop produces is the
   list of things it *failed* to agree. Every contested item is classified (below) — and in particular,
   an objection that was **reframed** rather than answered must be recorded as reframed. Collapsing
   "reframed" into "resolved" is the single most damaging error in this mode.
3. **Candidates, not requirements.** You write **requirement candidates** (`RC-NNN`). Definition writes
   requirements. The candidate is the handoff object; it carries enough for Definition to author a
   `DS-`/`BR-`/`INT-`/`DF-`/`SCR-` artefact, and it is marked `promoted` when Definition does.

There is deliberately **no objective/hypothesis/verdict apparatus** here. A session needs a one-line
**purpose**, and nothing more, before it can be processed.

## Routing gate — elicitation, discovery, or research?

Applied to **every** new input, in order; **first match wins**. It separates stakeholder
**requirement setting** (`design-elicitation`), generative **pre-build discovery**
(`design-discovery`), and
evaluative **post-design research** (the Design role's `design-research`).

| # | Test | Decision |
|---|------|----------|
| 1 | **Reference test.** Does the input cite a specific persona (`[[PER-NNN]]`), story (`[[DS-NNN]]`), scenario script, screen, or prototype interaction **in order to evaluate it**? | → **Research**. Hand to the Design role's `design-research`; author nothing here. *(A prototype shown as a **stimulus** for defining the target state is not evaluation — that is elicitation.)* |
| 2 | **Speech-act test.** Which speech acts dominate — *requiring, deciding, objecting, scoping, prescribing* (people settling what to build), or *recounting, describing, experiencing* (someone reporting their world)? | Settling → **Elicitation**. Reporting → test 3. |
| 3 | **Question test.** Is the input **evidence about the world** — users, a domain, a market? | → **Discovery**. |
| 4 | **Question test.** Does it answer *"does what we designed or built work?"* | → **Research**. |
| 5 | **Mixed, or low-confidence** (both defined below). | → **Split** it, or **ask** one clarifying question. **Never pick.** |

### Why speech acts, not room composition

An earlier version of this gate asked *who is in the room*. That is usually
**unobservable in the inputs we actually get**: call transcripts arrive without speaker labels, and
attribution has to be inferred
from argument position. Speech acts are observable in the text itself, so that is the primary
discriminator. Room composition is **corroboration** where labels exist — a session of named
stakeholders is a strong prior for elicitation — never the test.

### Confidence rule — when to ask instead of pick

Classify the **evidence**, not only the content. If **any** of these hold, the classification is
low-confidence and rule 5 applies:

- **single source** — nothing to triangulate against (no second recording, artefact, or note);
- **no speaker labels**, or attribution that had to be inferred;
- **heavy transcription corruption** — reconstructed wording, unresolved names or terms;
- the input **changes register partway** — education, then requirement setting.

State the confidence in the artefact's evidence-quality header either way. A confident-looking
classification resting on weak evidence is the failure this rule exists to prevent.

### Split is the default for mixed inputs, not the last resort

Workshops routinely contain **domain education** (how the business works, which constraints bind —
genuine evidence) *and* **requirement setting** (what we will therefore build). That is the normal
shape of a stakeholder session, not an edge case. When both are present:

- file the requirement-setting passages as an **elicitation session**;
- file the domain evidence as a **study input**;
- **cross-reference both**, and **do not duplicate the evidence** — one copy, referenced from the other
  container (house rule: reference, never mirror).

Prefer splitting to forcing one container. Forcing is what invents research questions nobody asked.

Log the decision as `source_mode: elicitation | discovery | research`. An input routed to **research**
leaves Discovery's write-scope entirely — note the hand-off and stop; it is never authored into
`product-context/design/`.

> **The failure modes are asymmetric, which is why rule 5 exists.** Misfiling a workshop as a study
> **invents** research questions and hypothesis verdicts — loud, and usually caught. Misfiling genuine
> user evidence as elicitation is **silent**: elicitation can never ground a persona, so personas stay
> `evidence-thin` with nothing announcing why. When the tests disagree, split or ask; do not guess.

## Sessions — the unit of capture

A **session** has:

- A stable ID: `ELI-NNN`, never reused, assigned in sequence.
- A folder: `product-context/research/elicitation/sessions/ELI-NNN_<slug>/`.
- A **purpose** — one line, in the session record's frontmatter. That is the whole ceremony.
- A `track:` — the recurring thread it belongs to (e.g. `ai-pdlc-workshops`), and `session_number:`
  its ordinal *within the real-world series*, which may differ from its `ELI-NNN` if earlier sessions
  were filed elsewhere.
- Three files:
  - `session-record.md` — the cleaned capture: purpose, participants, key moments, verbatim quotes, decisions, disagreements, signals.
  - `raw-transcript.md` — the preserved source, **when the workspace holds the only copy**. Skip it when the source is a durable file elsewhere; reference that instead.
  - `session-reading.md` — the analytical layer: themes across the session, tensions, cross-session deltas. One page at most, one line per entry, from the skill's `templates/session-reading.md`. Optional for short sessions.

Sessions have **no lifecycle states**. They happened; they are recorded. The things that carry state are
the candidates and the open questions.

### Two session shapes — capture and review

A session need not be a workshop. Both shapes are `ELI-NNN`, both use the same registers, and both are
recorded the same way:

| Shape | What happens | Dominant output |
|---|---|---|
| **Capture** | A workshop, walkthrough or working session is processed from a transcript or notes. | New `RC` and `OQ` rows. |
| **Review** | The human is walked through **open questions**, one at a time, and answers them. | `OQ`s closed, `RC`s advanced or superseded, **new `RC`s** where the answer creates a requirement. |

A review session is elicitation, not something else: the speech acts are *deciding, scoping,
prescribing*. It has the same one-line purpose and no research apparatus.

Two things a review session must record that a capture session usually need not:

- **Provisionality.** Answers given in review are frequently working calls — "this is not a hard
  decision, we may revisit." Record that verbatim in the session record and in a standing note on the
  registers. `confirmed` then means *decided in session*, never *fixed*.
- **A split answer is two records.** When the human settles part of a question and holds the rest open,
  close the original `OQ` on the part answered and **open a new `OQ`** for the remainder. Do not mark a
  half-answered question answered, and do not leave the settled half uncaptured.

### Evidence-quality header is mandatory

Elicitation inputs are usually transcripts, and transcripts lie. Every `session-record.md` opens with an
explicit statement of: source type and count, whether **triangulation** was possible, whether
**speaker attribution** is reliable, and which names/terms are unresolved. Mark reconstructed
wording as
reconstructed and residual uncertainty `[?]`. A session recorded from a single corrupted ASR stream with
inferred attribution is materially weaker evidence than one with two sources, and every downstream reader
must be able to see that without opening the raw file.

## The requirement-candidate register — `RC-NNN`

`product-context/research/elicitation/requirement-candidates.md`.
**The load-bearing output of this mode.** One rolling register across all sessions — never
per-session, never forked.

Each row/block carries:

| Field | Meaning |
|---|---|
| `RC-NNN` | Stable ID; never reused. |
| Candidate | One sentence, in requirement voice, tech- and UI-agnostic. |
| Type | The Definition destination it is headed for: `story` · `business-rule` · `exception` · `integration` · `data-flow` · `screen/IA` · `non-functional` · `scope-decision` · `governance`. |
| Raised in | `[[ELI-NNN]]` (plus later sessions that touched it). |
| Raised by | Who asked for it — attribution matters for follow-up. |
| Rationale | Why the room wanted it, in one line, with the driving pain or constraint. |
| Status | `raised` → `confirmed` → `promoted`, or `superseded` / `withdrawn`. |
| Confidence | `asserted` (one voice, no pushback) · `agreed` (room converged) · `contested` (see disagreement log). |
| Blocked by | Open question ID(s) that must be answered before Definition can author it. |
| Promoted to | The Definition artefact FK (`DS-NNN`, `BR-NN`, …) once authored. Empty until then. |

**Typing is what makes the handoff mechanical.** A candidate typed `business-rule` tells Definition
which register to extend; one typed `scope-decision` tells it not to author a requirement at all but to
route an `ADR-<n>` proposal.

**A candidate is never edited into a different requirement.** If the room changes its mind, the old
candidate is marked `superseded` with a pointer to its successor. This is what makes cross-session drift
legible.

## The open-questions register

`product-context/research/elicitation/open-questions.md`. `OQ-NNN`, rolling, one register.

Each question carries: the question, `raised in`, **who owes the answer** (a named role or person), what
it blocks (`RC-NNN` list), status (`open` / `answered` / `dropped`), and a tag —
`needs-decision` · `needs-research` · `needs-information` · `needs-design`. The tag is the routing
instruction: `needs-research` becomes a `01-discovery` study, `needs-design` a handoff, `needs-decision`
an `ADR-<n>` proposal, `needs-information` a question you re-ask the human next session.

**An unanswered question that nobody owes is not tracked, it is lost.** Every `OQ` gets an owner, even
if the owner is "unassigned — needs assigning."

## Extraction radar

Applied to every session before writing the record. Elicitation looks for different things than
discovery does:

| Signal type | Example | Routes to |
|---|---|---|
| **Stated requirement** | "each line item must be signed off separately" | `RC-NNN`, typed |
| **Decision** | "we prescribe this structure" | session record → Decisions; a material one → `ADR-<n>` proposal |
| **Disagreement** | an objection and its response | session record → Disagreement log, classified |
| **Constraint** | commercial, contractual, regulatory, timeline, technical | `RC` typed `non-functional`, and `design-brief.md` constraints |
| **Scope statement** | "that sits outside the product" | `RC` typed `scope-decision`; `design-brief.md` scope |
| **Owner / accountability** | who authors, who signs off, who countersigns | `stakeholder-map.md` (as *stated* roles) |
| **Open question** | anything asked and not answered | `OQ-NNN`, with an owner |
| **Action** | "send me the spec set" | session record → Actions, with owner |
| **Terminology** | domain words, abbreviations, product names | `domain-glossary.md` |
| **Claim about users/value** | "adoption will follow" | session record only, tagged `needs-research`; **never** into the brief as fact |
| **Magnitude** | "200 rows", "2 days" | session record → Magnitudes, marked *claim, not measurement* |

## Disagreement classification

Every contested item in the session record is classified. This vocabulary is the mode's core discipline:

| Class | Meaning |
|---|---|
| `decided` | A position was argued and settled, with a stated reason. Record the reason. |
| `reframed` | The objection was **not answered** — the question was recast so it no longer applied. Record both the original objection and the recast, and keep the item live. |
| `deferred` | Explicitly parked. Becomes an `OQ` with an owner. |
| `contested` | Live disagreement, no resolution attempted. Becomes an `OQ`. |
| `conceded-feasible` | "Yes, we could do that" — feasibility granted, **decision not taken**. Becomes an `OQ` tagged `needs-decision`. |

`reframed` and `conceded-feasible` exist because both read as agreement in a transcript and are not.

## Process

### Step 0 — session start

Before anything else: read `elicitation/_register.md` and surface (a) candidates at `raised` with no
movement across two or more sessions, (b) `OQ`s open with an owner, to re-ask, (c) candidates
`confirmed` and unblocked — these are ready to hand to Definition. Check `product-context/inbox/` for
captures. Then ask what the session is for.

### Stage A — capture

1. Apply the **routing gate**. If research → hand off, stop. If discovery → `01-discovery`. If mixed →
   split.
2. Assign the next `ELI-NNN`; create the session folder; ask only: *"one line — what was this session
   for?"* and *"which track does it belong to, and which session number is it?"*
3. Preserve the raw source **if this is the only copy**.
4. Write `session-record.md`: evidence-quality header → participants (with attribution reliability) →
   key moments → verbatim quotes → **decisions** → **disagreement log (classified)** → signals →
   magnitudes → actions.
5. Extract into the two registers: new `RC-NNN` rows (typed, attributed, statused) and new `OQ-NNN`
   rows (owned, tagged). **Nothing is captured only in prose** — if it is a requirement, it is a row.
6. Write `session-reading.md` if the session warrants an analytical layer (themes, cross-session deltas; one page at most, from the skill's template).
7. Add the session to `elicitation/_register.md`.

### Stage B — cross-session reconciliation

Run whenever a new session lands and at least one earlier session exists in the same `track:`.

- For each existing candidate the session touched: advance status, or **supersede** it with a successor.
  Never rewrite in place.
- For each open question the session answered: close it, recording the answer and where it came from.
  Then **fan out** — Stage B′ below.
- **Name reversals explicitly.** Where this session contradicts an earlier one, record it in
  `session-reading.md` as a reversal, with both positions and whether the room acknowledged the earlier
  one. **A reconciliation you construct is yours, not the room's** — label it as the synthesist's reading
  and flag it for the human to confirm.
- Update the track table in `_register.md`.

### Stage B′ — fan out every answered question

**Run this as each question is answered, not batched at the end of the session.** An answer is only
recorded in the registers, and the roles it constrains have no reason to open them.

For every `OQ` closed:

1. **Name the roles it constrains.** Not "who might find this interesting" — who will now do their own
   work differently. An answer that constrains nobody needs no handoff; say so and move on.
2. **File one `--kind context` handoff per affected role**, via `scripts/handoff file`. Each states:
   what was decided, what it **rules in or out** for that role, and any consequence the decision creates
   that nobody asked for.
3. **Say when it is provisional.** If the human framed the answer as a working call, the handoff says so
   in `--what`. A downstream role that hits a wall should push back, not design around a decision that
   was always open.
4. **Record the handoff ids** in `_register.md` under the session, so the session record and the queue
   agree.

Typical routing — the `OQ` tag is a prior, not the answer:

| The answer settles… | Goes to | Kind |
|---|---|---|
| How something is expressed, sequenced, disclosed, or what the user is shown | Design | `context` |
| An implementation constraint, format, or technology boundary discovered while deciding | Develop | `context` |
| A requirement that is now authorable | Definition | `action` |
| A candidate typed `scope-decision` / `governance` | **human**, as an `ADR-<n>` proposal | `context` |

**`action` is for work that must happen; `context` is for a decision the role must not be ignorant of.** Most fan-out from a review session is `context` — the point is that the decision reaches the
role, not that it commissions a task.

### Stage C — hand off

Candidates that are `confirmed` and not `blocked by` an open question are ready. File an **`action`**
handoff (`scripts/handoff file`) to **Definition** listing the `RC-NNN` IDs, grouped by type.
`scope-decision` and `governance` candidates instead become `ADR-<n>` **proposals** for
`product-context/decisions/` — human-gated, never written by this role.

Stage C is the *actionable* half; Stage B′ is the *advisory* half. They are complementary and both
run: Definition gets told what to author, every other constrained role gets told what was settled.

Definition cannot write `research/`, so the loop closes through a handoff: Definition cites the
`RC-NNN` in the artefact it authors and files an `action` handoff back to Discovery naming the new
ID (an action ticket, so it is counted in Discovery's queue), and Discovery then sets `Promoted to` and the `promoted` status. `scripts/graph-compile` reads
`Promoted to` as the `promotes` edge.

### Tier 3 — what elicitation contributes to project context

Elicitation feeds the **same** project artefacts as `01-discovery`, with one hard restriction: it
contributes **stated** things, never **evidenced** things.

- `domain-glossary.md` — freely. Terminology is terminology.
- `design-brief.md` — constraints and scope, freely (they *are* stated positions). Problem statement and
  principles, **only** where the session states them as decisions.
- `stakeholder-map.md` — roles, ownership and sign-off authority as **stated**.
- `value-framework.md` — drivers and levers **only** as stakeholder-asserted, marked as such.
- `competitive-analysis.md` — referenced tools and systems.
- **Never** personas, and never a value claim recorded as validated.

## Handling a misfiled input

An input processed under the wrong mode is **re-filed, not deleted** (retire-don't-delete):

1. Create the correct container and **move** the evidence files into it. Evidence lives in one place.
2. In the original container, keep its files as a tombstone: add a retirement banner at the top of each,
   set frontmatter `status: superseded` and `superseded_by: <new ID>`, and
   **void any conclusions the wrong container forced** — an explicit statement that the research
   questions / hypothesis verdicts
   were an artefact of misfiling and are not findings.
3. Re-point inbound references: `evidence:` provenance headers, registry rows, and any open handoffs
   (append a note to the handoff rather than rewriting its history).
4. Never reuse either ID.

> This overrides the [`01-discovery`](01-discovery.md) rule *"a study never retires once concluded"* for
> the misfiling case only: the conclusion is being **withdrawn as invalid**, not superseded by better
> evidence. Both statuses stay visible so the record shows what happened.

## Provenance & downstream sync

Every output carries the workspace provenance header as its first line:

```text
<!-- artifact: product-context/research/elicitation/requirement-candidates.md | mode: design-elicitation | updated: 2026-07-30 | evidence: ELI-001/session-record.md@v1, ELI-002/session-record.md@v1 -->
```

After a session, run and report:

```bash
scripts/graph-compile        # ELI-/RC-/OQ- nodes and their edges
scripts/sync-status          # provenance/version staleness sweep
scripts/sync-traceability    # elicitation → requirement → spec → code chain
scripts/graph-compile      # refresh the [[wikilink]] graph
```

Then report which downstream consumers are potentially stale. Elicitation **flags**; it does not edit
downstream artefacts.

## Outputs

| File (under `product-context/research/elicitation/`) | What it contains | Scope |
|---|---|---|
| `_register.md` | Index of all sessions — `ELI-NNN`, purpose, track, session number, date, source quality; plus the per-track table | Project |
| `requirement-candidates.md` | **`RC-NNN` rolling register** — the handoff object to Definition | Project |
| `open-questions.md` | `OQ-NNN` rolling register — question, owner, blocks, tag, status | Project |
| `sessions/ELI-NNN_<slug>/session-record.md` | Cleaned capture: evidence quality, participants, key moments, quotes, decisions, disagreement log, signals, magnitudes, actions | Session |
| `sessions/ELI-NNN_<slug>/raw-transcript.md` | Preserved source — only when this is the only copy | Session |
| `sessions/ELI-NNN_<slug>/session-reading.md` | Themes, tensions, cross-session deltas and reversals | Session |

## Rules

- **Write-scope: `product-context/research/elicitation/` only** (plus the shared Tier 3 artefacts under
  `research/`). `requirements/` is Definition's — a candidate is a handoff, never a direct write.
- **Apply the three-way routing gate before filing anything**, in order. The **speech-act test**
  precedes the question test; low-confidence or mixed input ⇒ **split or ask, never pick**. Log
  `source_mode:`.
- **No research apparatus.** No research questions, no hypotheses, no verdicts, no "concluded". A
  one-line purpose is the whole ceremony.
- **A stakeholder claim is not user evidence.** Never promote an assertion about users, adoption or value
  into project artefacts as validated; tag it `needs-research`.
- **Classify every disagreement.** `reframed` and `conceded-feasible` are not agreement and must not be
  recorded as resolution.
- **Every requirement is a row.** If it exists only in the session prose, it is lost. Same for open
  questions — and every `OQ` names who owes the answer.
- **Every answered question fans out.** Close an `OQ` and immediately file a `--kind context` handoff to
  each role it constrains (Stage B′) — as it is answered, not batched. A decision recorded only in the
  registers is a decision the constrained role will not see. If it constrains nobody, say so explicitly.
- **A half-answered question is two records** — close the part settled, open a new `OQ` for the rest.
  Never mark a partially answered question answered.
- **Provisionality is recorded, not assumed away.** Where an answer is a working call, say so in the
  session record, on the registers, and in every handoff it generates. `confirmed` means *decided in
  session*, never *fixed*.
- **Registers are rolling and never forked.** One `RC` register, one `OQ` register, across all sessions.
- **Candidates supersede, never mutate.** Stable IDs, retire-don't-delete, no ID reuse.
- **Evidence quality is declared up front** — sources, triangulation, attribution reliability, unresolved
  names.
- **A reconciliation across sessions is the synthesist's reading** until the human confirms it. Label it.
- **Elicitation does NOT produce**: personas, journeys, stories, business rules, specs, or verdicts. It
  produces candidates, questions, and a faithful record.

## Feeds into

- **Definition role (`requirements/`)** — the primary consumer. `RC-NNN` candidates, typed to their
  destination artefact, are what `design-journeys` / `design-process-flows` / `design-stories` /
  `design-ia` author from. Definition cites the `RC-NNN` and hands the new ID back; Discovery sets `Promoted to`.
- **[`01-discovery`](01-discovery.md)** (this role) — `OQ`s tagged `needs-research` become study
  research questions; a mixed input is split across both modes.
- **[`02-user-models`](02-user-models.md)** (this role) — **does not consume elicitation.** Personas
  require study evidence; a stakeholder's description of a user is not evidence of that user.
- **Design role** — `OQ`s tagged `needs-design` are handoffs; `governance` candidates are candidate
  principles.
- **`decisions/`** — `scope-decision` and `governance` candidates become `ADR-<n>` **proposals**,
  human-gated.
- **`design-query` / `design-lint`** (base) — query surfaces every `ELI-`/`RC-`/`OQ-` on the graph; lint
  surfaces stalled candidates, ownerless open questions, and candidates promoted without an FK.
