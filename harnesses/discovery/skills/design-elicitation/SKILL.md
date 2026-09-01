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

# Elicitation — stakeholder sessions into requirement candidates

> **Scope.** The **Discovery** role's second entry-point mode. It writes **only** under
> `product-context/research/elicitation/`, plus the shared Tier 3 artefacts at `research/`.
> **Tier 3** artefacts are the project-wide files that more than one mode contributes to, such as
> the design brief and the domain glossary. This mode captures and registers. It does **not** author
> requirements, journeys, stories, business rules or personas. A requirement candidate is a
> **handoff to Definition**, never a direct write to `requirements/`.
>
> Method SSOT: `harnesses/discovery/process/01b-elicitation.md`. Change the process there, through
> the `workflow-update` skill, never here.

> **Quick reference**
> - **Purpose:** turn a stakeholder session into a faithful record plus actionable requirement candidates.
> - **Unit of capture:** sessions (`ELI-NNN`). A session has no lifecycle states. The *registers* are
>   what carry state.
> - **Load-bearing output:** the rolling `RC-NNN` requirement-candidate register.
> - **Hard rules:**
>   - no research apparatus;
>   - a stakeholder claim is not user evidence;
>   - every requirement is a row;
>   - every open question has an owner;
>   - **every answered question fans out as a `context` handoff**;
>   - classify every disagreement;
>   - candidates supersede, never mutate.
> - **Common mistake:** recording a `reframed` objection as resolved. It is the most damaging error in this mode.

## Dependency check

**None.** This is an entry point. It needs one stakeholder session, which may be a transcript, a set
of notes, or a verbal recap. It does *not* need a study, a persona, or a brief to exist first.

If earlier sessions exist in the same `track:`, read
`product-context/research/elicitation/{_register,requirement-candidates,open-questions}.md` before
processing, so Stage B can reconcile rather than duplicate.

## Routing gate — elicitation, discovery, or research?

Apply this gate to **every** new input, in order. The **first match wins**. The gate separates three
things: stakeholder **requirement setting** (`design-elicitation`), generative
**pre-build discovery** (`design-discovery`), and evaluative **post-design research**, which is the
Design role's `design-research`.

| # | Test | Decision |
|---|------|----------|
| 1 | **Reference test.** Does the input cite a specific persona (`[[PER-NNN]]`), story (`[[DS-NNN]]`), scenario script, screen, or prototype interaction **in order to evaluate it**? | → **Research**. Hand to the Design role's `design-research`; author nothing here. *(A prototype shown as a **stimulus** for defining the target state is not evaluation — that is elicitation.)* |
| 2 | **Speech-act test.** Which speech acts dominate — *requiring, deciding, objecting, scoping, prescribing* (people settling what to build), or *recounting, describing, experiencing* (someone reporting their world)? | Settling → **Elicitation**. Reporting → test 3. |
| 3 | **Question test.** Is the input **evidence about the world** — users, a domain, a market? | → **Discovery**. |
| 4 | **Question test.** Does it answer *"does what we designed or built work?"* | → **Research**. |
| 5 | **Mixed, or low-confidence** (both defined below). | → **Split** it, or **ask** one clarifying question. **Never pick.** |

### Why speech acts, not room composition

An earlier version of this gate asked *who is in the room*. That is usually
**unobservable in the inputs we actually get**. Call transcripts arrive without speaker labels, and
attribution has to be inferred from argument position. Speech acts are observable in the text itself,
so that is the primary discriminator.

Room composition is **corroboration** where labels exist, and never the test. A session of named
stakeholders is a strong prior for elicitation, which corroborates the reading rather than deciding
it.

### Confidence rule — when to ask instead of pick

Classify the **evidence**, not only the content. If **any** of these hold, the classification is
low-confidence and rule 5 applies:

- **single source** — nothing to triangulate against (no second recording, artefact, or note);
- **no speaker labels**, or attribution that had to be inferred;
- **heavy transcription corruption** — reconstructed wording, unresolved names or terms;
- the input **changes register partway** — education, then requirement setting.

State the confidence in the artefact's evidence-quality header either way. The
**evidence-quality header** is the opening block of a session record. It states the sources and their
count, whether triangulation was possible, whether speaker attribution is reliable, and which names
or terms remain unresolved. A confident-looking classification resting on weak evidence is the
failure this rule exists to prevent.

### Split is the default for mixed inputs, not the last resort

Workshops routinely contain both **domain education** *and* **requirement setting**. Domain education
covers how the business works and which constraints bind, and it is genuine evidence. Requirement
setting is what the room decides to build as a result. Carrying both is the normal shape of a
stakeholder session, not an edge case. When both are present:

- file the requirement-setting passages as an **elicitation session**;
- file the domain evidence as a **study input**;
- **cross-reference both**, and **do not duplicate the evidence**. Keep one copy, referenced from the
  other container, which is the house rule: reference, never mirror.

Prefer splitting to forcing one container. Forcing is what invents research questions nobody asked.

Log the decision as `source_mode: elicitation | discovery | research`. An input routed to **research**
leaves Discovery's write-scope entirely. Note the hand-off and stop. It is never authored into
`product-context/design/`.

> **The failure modes are asymmetric, which is why rule 5 exists.** Misfiling a workshop as a study
> **invents** research questions and hypothesis verdicts. That failure is loud, and usually caught.
> Misfiling genuine user evidence as elicitation is **silent**: elicitation can never ground a
> persona, so personas stay `evidence-thin` with nothing announcing why. When the tests disagree,
> split or ask; do not guess.

## Extraction radar

The **extraction radar** is the list of signal types to scan a session for before writing the record.
Each signal type has one destination.

| Signal type | Routes to |
|---|---|
| Stated requirement | `RC-NNN`, typed |
| Decision | session record → Decisions; material → `ADR-<n>` **proposal** |
| Disagreement | session record → Disagreement log, **classified** |
| Constraint (commercial, contractual, regulatory, timeline, technical) | `RC` typed `non-functional` + `design-brief.md` constraints |
| Scope statement | `RC` typed `scope-decision` + `design-brief.md` scope |
| Owner / sign-off authority | `stakeholder-map.md`, as **stated** |
| Open question | `OQ-NNN`, **with an owner** |
| Action ("send me the spec set") | session record → Actions, with owner |
| Terminology | `domain-glossary.md` |
| Claim about users / value | session record only, tagged `needs-research` |
| Magnitude ("200 rows", "2 days") | session record → Magnitudes, marked *claim, not measurement* |

## Disagreement classification (the core discipline)

Classify every contested item in the session record using one of these five classes.

| Class | Meaning |
|---|---|
| `decided` | Argued and settled, with a stated reason. Record the reason. |
| `reframed` | The objection was **not answered** — the question was recast so it no longer applied. Record the original objection *and* the recast. **Keep the item live.** |
| `deferred` | Explicitly parked → `OQ` with an owner. |
| `contested` | Live disagreement, no resolution attempted → `OQ`. |
| `conceded-feasible` | "Yes, we could do that" — feasibility granted, **decision not taken** → `OQ` tagged `needs-decision`. |

`reframed` and `conceded-feasible` both read as agreement in a transcript and are not.

## Workflow

### Step 0 — session start

Read `elicitation/_register.md` and surface:

- candidates still at `raised` after two or more sessions. These are stalled, so ask why;
- `OQ`s open with a named owner. Re-ask one of them;
- candidates `confirmed` and unblocked. These are ready to hand to Definition.

Check `product-context/inbox/`. Then ask what the session is for.

### Stage A — capture

1. **Apply the routing gate.** Research → hand off, stop. Discovery → `design-discovery`. Mixed → split.
2. **Assign the next `ELI-NNN`** (scan `_register.md`) and create
   `research/elicitation/sessions/ELI-NNN_<slug>/`. Ask only two questions:
   - *"One line — what was this session for?"*
   - *"Which track does it belong to, and which session number is it in that track?"*
3. **Preserve the raw source** as `raw-transcript.md` **only if the workspace holds the only copy**.
   Otherwise reference the durable location.
4. **Write `session-record.md`** per the template below.
5. **Extract into the registers.** Add new `RC-NNN` rows, each with type, attribution, status,
   confidence and blocked-by. Add new `OQ-NNN` rows, each with owner, tag and blocks.
   **Nothing lives in prose only.**
6. **Write `session-reading.md`** if the session warrants an analytical layer. Start from
   `templates/session-reading.md`: one page at most, one line per theme, tension and delta,
   with your own interpretations labelled as yours.
7. **Add the session to `_register.md`.**

> **Two session shapes.** A **capture** session processes a workshop or walkthrough into new `RC` and
> `OQ` rows. A **review** session walks the human through **open questions** one at a time and closes
> them. A review session is still elicitation, because the speech acts are deciding and scoping. It
> uses the same registers and the same one-line purpose.
>
> A review session must additionally record two things. The first is **provisionality**: where the
> human says "not a hard decision, may be revisited", `confirmed` means *decided in session*, never
> *fixed*. The second is that it must treat a **half-answered question as two records**. Close the
> part settled, and open a new `OQ` for the rest.

### Stage B — cross-session reconciliation

When a new session lands and the track already has sessions:

- Advance each touched candidate's status, or **supersede** it with a successor.
  **Never rewrite in place.**
- Close each answered `OQ`, recording the answer and its source. Then **fan out**, which is Stage B′.
- **Name reversals explicitly** in `session-reading.md`. Give both positions, and say whether the
  room acknowledged the earlier one. A reconciliation *you* construct is
  **the synthesist's reading, not the room's**. Label it and flag it for the human.
- Update the track table in `_register.md`.

### Stage B′ — fan out every answered question

Run this **as each question is answered, not batched at the end**. An answer lives only in the
registers, and the roles it constrains have no reason to open them.

For every `OQ` closed:

1. **Name the roles it constrains.** That means the roles which will now do their own work
   differently, rather than the roles that might be interested. If it constrains nobody, say so and
   move on.
2. **File one handoff per affected role:**
   ```bash
   scripts/handoff file --to <role> --kind context \
     --what "<what was decided> — PROVISIONAL if it is" \
     --ref "ELI-NNN, OQ-NNN, RC-NNN" \
     --why "<what it rules in or out for that role, plus any consequence nobody asked for>" \
     --needs "<what it unblocks or deprioritises>"
   ```
3. **Say when it is provisional**, in `--what`. A role that hits a wall should push back, rather than
   designing around a decision that was always open.
4. **Record the handoff ids** in `_register.md` under the session.

| The answer settles… | Goes to | Kind |
|---|---|---|
| How something is expressed, sequenced, disclosed, or what the user is shown | Design | `context` |
| An implementation constraint or format discovered while deciding | Develop | `context` |
| A requirement that is now authorable | Definition | `action` |
| A `scope-decision` / `governance` candidate | **human**, as an `ADR-<n>` proposal | `context` |

Use `action` for work that must happen. Use `context` for a decision the role must not be ignorant
of. Most fan-out from a review session is `context`.

### Stage C — hand off

Candidates that are `confirmed` and not blocked are ready. Stage C is the **actionable** half, and
Stage B′ is the **advisory** half. Both run.

```bash
scripts/handoff file --to definition \
  --what "RC-007, RC-011, RC-014 (business-rule); RC-009 (integration) confirmed in ELI-003" \
  --ref "ELI-003, RC-007, RC-011, RC-014, RC-009" \
  --why "<the pain or constraint driving them>" \
  --needs "<what authoring them unblocks>"
```

`scope-decision` and `governance` candidates instead become `ADR-<n>` **proposals** for
`product-context/decisions/`. Those proposals are human-gated, and this role never writes
`decisions/`.

Definition sets `Promoted to` on the candidate when it authors the artefact. That value is a foreign
key, written FK below. It closes the loop, and it is what `scripts/sync-traceability` walks.

## Templates

**Session record** → `sessions/ELI-NNN_<slug>/session-record.md`

```markdown
<!-- artifact: product-context/research/elicitation/sessions/ELI-NNN_<slug>/session-record.md | mode: design-elicitation | updated: [DATE] | evidence: raw-transcript.md@v1 -->
---
id: ELI-NNN
slug: <kebab-slug>
purpose: <ONE line — what this session was for>
track: <track-id>
session_number: <ordinal within the real-world series>
source_mode: elicitation
date_held: [DATE or "unknown (≈ <period>)"]
input_format: <e.g. single ASR transcript, unedited, no speaker labels>
attribution_reliable: true | false | partial
unresolved_names: []
---

## <Session name> — <date>

### Evidence quality
> Sources and count · triangulation possible? · speaker attribution reliable? · which names and
> terms are unresolved. Mark reconstructed wording as reconstructed and residual uncertainty `[?]`.

### Participants
| Person / role | Position taken in this session | Attribution |
|---|---|---|

### Key moments
| # | Topic | What was said | Signal type |
|---|---|---|---|

### Verbatim quotes
- "<quote>" — *<who, inferred?>*

### Decisions
| What was decided | By whom | Stated reason | → `ADR` proposal? |
|---|---|---|---|

### Disagreement log
| Item | Objection | Response | Class | → `OQ` |
|---|---|---|---|---|

### Signals extracted
- Requirements → `RC-NNN`:
- Constraints:
- Scope statements:
- Ownership / sign-off:
- Terminology → glossary:
- Claims about users/value *(tagged `needs-research`, never promoted)*:

### Magnitudes claimed *(claims, not measurements)*
| Figure | Claim | What would make it real |
|---|---|---|

### Actions
| Action | Owner | Raised by |
|---|---|---|
```

**Requirement candidates** → `elicitation/requirement-candidates.md` (rolling; one register)

```markdown
<!-- artifact: product-context/research/elicitation/requirement-candidates.md | mode: design-elicitation | updated: [DATE] | evidence: ELI-NNN/session-record.md@v1 -->

# Requirement candidates

Rolling register across all sessions. `RC-NNN` never reused. Candidates **supersede**, never mutate.
Definition authors from these and sets `Promoted to`.

| ID | Candidate | Type | Raised in | Raised by | Status | Confidence | Blocked by | Promoted to |
|---|---|---|---|---|---|---|---|---|
| RC-001 | <one sentence, requirement voice, tech/UI-agnostic> | story · business-rule · exception · integration · data-flow · screen/IA · non-functional · scope-decision · governance | [[ELI-001]] | <who> | raised · confirmed · promoted · superseded · withdrawn | asserted · agreed · contested | OQ-00N | DS-NNN / BR-NN / — |

## Rationale notes
### RC-001
<why the room wanted it; the driving pain or constraint; any dissent>
```

**Open questions** → `elicitation/open-questions.md` (rolling; one register)

```markdown
<!-- artifact: product-context/research/elicitation/open-questions.md | mode: design-elicitation | updated: [DATE] | evidence: ELI-NNN/session-record.md@v1 -->

# Open questions

| ID | Question | Raised in | Owes the answer | Tag | Blocks | Status |
|---|---|---|---|---|---|---|
| OQ-001 | <question> | [[ELI-001]] | <named role/person, or "unassigned — needs assigning"> | needs-decision · needs-research · needs-information · needs-design | RC-00N | open · answered · dropped |
```

**Session register** → `elicitation/_register.md`

```markdown
<!-- artifact: product-context/research/elicitation/_register.md | mode: design-elicitation | updated: [DATE] | evidence: — -->

# Elicitation sessions

Next id: **ELI-NNN**.

| ID | Purpose | Track | # | Date | Source quality | Record |
|---|---|---|---|---|---|---|

## Track: <track-id>
| # | Session | Net movement | Reversals named |
|---|---|---|---|

## Register health
- Candidates: N raised · N confirmed · N promoted · N superseded
- Open questions: N open (N ownerless) · N answered
- Stalled: <candidates at `raised` across 2+ sessions>
```

## Handling a misfiled input

An input processed under the wrong mode is **re-filed, not deleted**:

1. Create the correct container and **move** the evidence files. Evidence lives in one place.
2. Tombstone the original. A **tombstone** keeps the original files in place as a marker of what
   moved: a retirement banner atop each file, plus frontmatter `status: superseded` and
   `superseded_by: <new ID>`. Then **void any conclusions the wrong container forced**. State
   explicitly that the research questions and hypothesis verdicts were an artefact of misfiling and
   are not findings.
3. Re-point inbound references: `evidence:` headers, registry rows, and open handoffs. Append a note
   to a handoff rather than rewriting its history.
4. Never reuse either ID.

This overrides `01-discovery`'s *"a study never retires once concluded"*, for the misfiling case
only. Here the conclusion is **withdrawn as invalid**, rather than superseded by better evidence.

## Provenance & staleness protocol

Every output opens with the workspace provenance header. After a session:

```bash
scripts/graph-compile        # ELI-/RC-/OQ- nodes and edges
scripts/sync-status          # provenance/version staleness sweep
scripts/sync-traceability    # elicitation → requirement → spec → code chain
scripts/clawvault-index      # refresh the [[wikilink]] graph
```

Then report which downstream consumers are potentially stale. Elicitation **flags** them, and it
never edits downstream artefacts.

## Output checklist

**Per session** (under `product-context/research/elicitation/sessions/ELI-NNN_<slug>/`)
- [ ] `session-record.md` — with the evidence-quality header
- [ ] `raw-transcript.md` — only if this is the only copy
- [ ] `session-reading.md` — if the session warrants an analytical layer

**Rolling** (under `product-context/research/elicitation/`)
- [ ] `_register.md` updated
- [ ] `requirement-candidates.md` — new/advanced/superseded `RC-NNN`
- [ ] `open-questions.md` — new/closed `OQ-NNN`, every one owned

**Project (Tier 3, stated only)**
- [ ] `design-brief.md` — constraints, scope
- [ ] `domain-glossary.md` — terminology
- [ ] `stakeholder-map.md` — roles and sign-off authority, as stated
- [ ] `value-framework.md` — only as stakeholder-asserted, marked as such
- [ ] `competitive-analysis.md` — referenced systems

**Handoff**
- [ ] Confirmed, unblocked candidates handed to Definition, grouped by type
- [ ] `scope-decision` / `governance` candidates offered as `ADR-<n>` proposals

## Rules

- **Write-scope: `product-context/research/elicitation/` only**, plus the shared Tier 3 artefacts at
  `research/`.
- **Apply the three-way routing gate first**, in order. The **speech-act test** comes before the
  question test. A low-confidence or mixed input means **split or ask, never pick**. Log
  `source_mode:`.
- **No research apparatus.** No research questions, hypotheses, verdicts, or "concluded".
- **A stakeholder claim is not user evidence.** Tag `needs-research`; never promote as validated;
  never ground a persona.
- **Classify every disagreement.** `reframed` and `conceded-feasible` are not agreement.
- **Every requirement is a row; every open question has an owner.**
- **Every answered question fans out.** On closing an `OQ`, immediately file a `--kind context`
  handoff to each role it constrains, which is Stage B′. File it as the question is answered, not
  batched. A decision recorded only in the registers is one the constrained role will never see. If
  it constrains nobody, say so explicitly.
- **A half-answered question is two records.** Close the settled part, and open a new `OQ` for the
  rest.
- **Provisionality is recorded, not assumed away.** Record it in the session record, on the
  registers, and in every handoff. `confirmed` means *decided in session*, never *fixed*.
- **Registers are rolling and never forked.** One `RC` register and one `OQ` register cover all
  sessions.
- **Candidates supersede, never mutate.** Stable IDs; retire-don't-delete; no ID reuse.
- **Declare evidence quality up front.** Give sources, triangulation, attribution, and unresolved
  names.
- **A cross-session reconciliation is the synthesist's reading** until the human confirms it.
- **Elicitation does NOT produce** personas, journeys, stories, business rules, specs, or verdicts.

## Feeds into

- **Definition role (`requirements/`)** — primary consumer. Typed `RC-NNN` candidates are what
  `design-journeys` / `design-process-flows` / `design-stories` / `design-ia` author from.
- **`design-discovery`** (this role) — `OQ`s tagged `needs-research` become study research questions;
  mixed inputs split across both modes.
- **`design-user-models`** (this role) — **does not consume elicitation.**
- **Design role** — `OQ`s tagged `needs-design` are handoffs; `governance` candidates are candidate
  principles.
- **`decisions/`** — `scope-decision` / `governance` candidates as `ADR-<n>` **proposals**, human-gated.
- **`design-query` / `design-lint`** (base) — query surfaces `ELI-`/`RC-`/`OQ-`; lint surfaces stalled
  candidates, ownerless questions, and candidates promoted without an FK.
