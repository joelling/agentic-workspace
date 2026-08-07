# Discovery — method index

> **Discovery role** · the diverge half of the **problem** diamond. Method index for this role.
> Read-only reference; the per-mode chapters ([01-discovery](01-discovery.md),
> [01b-elicitation](01b-elicitation.md), [02-user-models](02-user-models.md)) are the deep SSOTs.
> Change any chapter through the `workflow-update` skill, which propagates to the SKILL.md files.

## Place in the double-diamond

Discovery is the **origin** of the artefact chain — it has no upstream design mode. It explores
the problem space and produces the evidence everything downstream traces back to:

```
research/ (you)  →  requirements/ (Definition)  →  specs/ (Design)  →  product-codebase/ (Develop)
```

**Write-scope: `product-context/research/` only.** `inbox/` is the human quick-capture intake —
you read it and clear items you have triaged, but triage outputs land in `research/`. Anything
touching `requirements/`, `specs/`, `design/`, `decisions/`, or `product-codebase/` is a
**hand-off or an agent proposal**, never a direct write. If you need to write there, switch roles.

## Modes

| Mode | Produces |
|---|---|
| `design-discovery` | Study-driven processing of raw inputs (interviews, surveys, documents) into structured research — per-study objective, cleaned inputs, per-type synthesis, outcome; project-wide rollups + stakeholder map, glossary, value framework, competitive analysis, design brief. |
| `design-elicitation` | Recurring **requirement-elicitation** sessions (workshops, working sessions, walkthroughs) → per-session record + a rolling **requirement-candidate register** (`RC-NNN`) and **open-questions register** (`OQ-NNN`). Handed to Definition; no research apparatus. |
| `design-user-models` | Personas, empathy maps, jobs-to-be-done, behavioral dimensions, and behavioral archetypes — grounded in discovery evidence, each carrying a confidence tier. |

> **`design-discovery` vs `design-elicitation` — the distinction that matters.** Discovery processes
> **evidence about the world** (users, domain, market) and answers *"what should we understand?"*.
> Elicitation captures **stakeholders deciding what to build** and answers *"what is now required, and
> what did the room fail to settle?"*. A workshop is elicitation even when it superficially resembles
> domain discovery — but most workshops are **mixed** (domain education *and* requirement setting),
> and a mixed input is **split** across both containers, never forced into one. See the three-way
> routing gate below. Forcing a stakeholder session through `design-discovery` invents research
> questions nobody asked and hypothesis verdicts nobody tested.

Cross-cutting modes (`design-lint`, `design-conformance`, `design-query`, `grilling`, `quality-loop`,
`workflow-update`, plus the `handoff` queue) ride above the role split —
see [base/process/00-cross-cutting.md](../../base/process/00-cross-cutting.md).

## Operational lens — Ingest / Query / Lint

All three Discovery modes are **Ingest**: they produce authoritative artefacts from raw inputs or
upstream artefacts. Cross-corpus **Query** (`design-query`) and drift **Lint** (`design-lint`) are
base modes available to every role; run lint after any synthesis pass — synthesis often leaves
downstream propagation gaps.

## Pipeline & ordering

`design-discovery` and `design-elicitation` are both **entry points** — which one an input takes is
decided by the routing gate, not by sequence. `design-user-models` is downstream of `design-discovery`
only. Within a project:

1. **`design-discovery`** organises inputs into **studies** (`STU-NNN`). A study has an
   **objective** at the start and an **outcome** at the end; it moves
   `planned → active → synthesis → concluded` (or `abandoned`/`superseded`). Three tiers: per-input
   cleaning (Tier 1) → per-type
   synthesis (Tier 2, per study + project rollup) → cross-study assembly (Tier 3 project context).
2. **`design-elicitation`** records stakeholder sessions (`ELI-NNN`) and accumulates two rolling
   registers — requirement candidates (`RC-NNN`, typed to their Definition destination) and open
   questions (`OQ-NNN`, each with an owner). Sessions have **no lifecycle**; the candidates and
   questions carry the state. Runs in parallel with, and independently of, studies.
3. **`design-user-models`** consumes concluded study outcomes and synthesis to build personas and
   archetypes, promoting their **confidence tier** as evidence accumulates. It does **not** consume
   elicitation — a stakeholder's description of a user is not evidence of that user.

### Key trigger rules (distilled)

- **Starting a new project / framing a problem** → `design-discovery` first.
- **A new interview / survey / document arrives** → apply the **routing gate** (below) before
  placing it under a study. If no active study fits, **Stage A** elicits a new study's objective
  (light variant for one-off low-effort inputs).
- **A workshop / working-session / stakeholder-walkthrough transcript arrives** → `design-elicitation`,
  not `design-discovery`. Assign the next `ELI-NNN`, ask only for a one-line purpose and its track,
  then extract `RC-NNN` candidates and `OQ-NNN` questions.
- **A recurring session series** ("more sessions after this") → one `track:` shared across sessions;
  Stage B reconciles each new session against the registers and **names reversals** explicitly.
- **An input was filed under the wrong mode** → re-file per
  [01b-elicitation → Handling a misfiled input](01b-elicitation.md#handling-a-misfiled-input): move the
  evidence, tombstone the original with `superseded_by`, **void** any conclusions the wrong container
  forced, re-point inbound references. Never reuse either ID.
- **Requirement candidates are `confirmed` and unblocked** → hand off to **Definition** grouped by type;
  `scope-decision` / `governance` candidates become `ADR-<n>` proposals instead.
- **RQ1 is the only required Stage A answer** — every other field accepts "TBD" and populates
  `pending_elicitation:`, re-asked one item per session.
- **"Conclude STU-NNN" / "synthesise the X study"** → jump directly to **Stage C** (wrap-up:
  RQ verdicts, hypothesis verdicts, gaps, outcome).
- **A study's `expected_end_date` passes without an outcome** → surfaced at Step 0 of the next
  session; researcher amends / concludes / abandons.
- **A `study-outcome.md` is written** → user-models may bump persona confidence; governance (Design)
  may consume it as behavioural evidence; `design-query` Phase A refreshes the study/series view on
  the ClawVault graph.
- **Need to understand users** → `design-user-models`. A persona claiming `evidence-grounded`
  confidence **must** cite ≥1 concluded study.
- **Upstream discovery artefact updated** → re-process user models **incrementally** (process the
  delta), not a rebuild; bump provenance and flag stale downstream consumers.

### Routing gate — elicitation, discovery, or research?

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

#### Why speech acts, not room composition

An earlier version of this gate asked *who is in the room*. That is usually
**unobservable in the inputs we actually get**: call transcripts arrive without speaker labels, and
attribution has to be inferred
from argument position. Speech acts are observable in the text itself, so that is the primary
discriminator. Room composition is **corroboration** where labels exist — a session of named
stakeholders is a strong prior for elicitation — never the test.

#### Confidence rule — when to ask instead of pick

Classify the **evidence**, not only the content. If **any** of these hold, the classification is
low-confidence and rule 5 applies:

- **single source** — nothing to triangulate against (no second recording, artefact, or note);
- **no speaker labels**, or attribution that had to be inferred;
- **heavy transcription corruption** — reconstructed wording, unresolved names or terms;
- the input **changes register partway** — education, then requirement setting.

State the confidence in the artefact's evidence-quality header either way. A confident-looking
classification resting on weak evidence is the failure this rule exists to prevent.

#### Split is the default for mixed inputs, not the last resort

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

## Where outputs land

Every create-path sits inside `product-context/research/` (Discovery's write-scope).

| Mode | Output | Create-path |
|---|---|---|
| `design-discovery` | Study registry | `research/studies/_registry.md` |
| `design-discovery` | Study objective (Stage A) | `research/studies/STU-NNN_<slug>/study-objective.md` |
| `design-discovery` | Cleaned input (Tier 1) | `research/studies/STU-NNN_<slug>/inputs/{interviews,surveys,documents}/<name>.md` |
| `design-discovery` | Per-study synthesis (Tier 2) | `research/studies/STU-NNN_<slug>/{qualitative,quantitative,document}-synthesis.md` |
| `design-discovery` | Study outcome (Stage C) | `research/studies/STU-NNN_<slug>/study-outcome.md` |
| `design-discovery` | Project rollups (Tier 2, derived) | `research/{qualitative,quantitative,document}-synthesis.md` |
| `design-discovery` | Project context (Tier 3) | `research/{stakeholder-map,domain-glossary,competitive-analysis,value-framework,design-brief}.md` |
| `design-elicitation` | Session register | `research/elicitation/_register.md` |
| `design-elicitation` | Requirement candidates (`RC-NNN`, rolling) | `research/elicitation/requirement-candidates.md` |
| `design-elicitation` | Open questions (`OQ-NNN`, rolling) | `research/elicitation/open-questions.md` |
| `design-elicitation` | Session record | `research/elicitation/sessions/ELI-NNN_<slug>/session-record.md` |
| `design-elicitation` | Preserved source *(only when it's the only copy)* | `research/elicitation/sessions/ELI-NNN_<slug>/raw-transcript.md` |
| `design-elicitation` | Session reading (themes, tensions, reversals) | `research/elicitation/sessions/ELI-NNN_<slug>/session-reading.md` |
| `design-elicitation` | Project context (Tier 3, **stated only**) | `research/{design-brief,domain-glossary,stakeholder-map,value-framework,competitive-analysis}.md` |
| `design-user-models` | Personas | `research/user-models/personas/<role-name>.md` *(directory of `PER-NNN` files)* |
| `design-user-models` | Empathy maps | `research/user-models/empathy-maps/<role-name>-empathy.md` |
| `design-user-models` | Jobs-to-be-done | `research/user-models/jtbd.md` |
| `design-user-models` | Behavioral dimensions | `research/user-models/behavioral-dimensions.md` |
| `design-user-models` | Behavioral archetypes | `research/user-models/behavioral-archetypes.md` |

> **Hand-off path:** research-routed inputs (routing gate → Research) belong to the Design role's
> `design-research` at `product-context/design/research/` — outside Discovery's scope.

## Gates

| Gate | Kind | Rule |
|---|---|---|
| Routing gate | hard | Apply before filing any input, in order; **speech-act test precedes the question test**; log `source_mode:`. |
| RQ1 required | hard | A study has no objective without RQ1; all other Stage A fields may be TBD. |
| Concluded study needs outcome | hard | `study-outcome.md` must exist before downstream modes cite a study. |
| Confidence-gated routing | hard | Single-source, unlabelled, corrupted, or register-changing input ⇒ **split or ask**, never pick a container. |
| Split before force | hard | A mixed input (domain education + requirement setting) is **split** across containers, evidence referenced not duplicated — not forced into one. |
| No research apparatus in elicitation | hard | An elicitation session carries a one-line purpose — never research questions, hypotheses, verdicts, or "concluded". |
| Stakeholder claim ≠ evidence | hard | Assertions about users/adoption/value from an elicitation session are tagged `needs-research`; they never enter project artefacts as validated, and never ground a persona. |
| Every requirement is a row | hard | A requirement surfaced in a session exists as an `RC-NNN` row, typed to its Definition destination — not in prose only. |
| Every open question has an owner | hard | An `OQ-NNN` without a named owner (or an explicit "needs assigning") is not tracked. |
| Disagreement is classified | hard | `decided` / `reframed` / `deferred` / `contested` / `conceded-feasible`. `reframed` and `conceded-feasible` are **not** resolution. |
| Candidates supersede, never mutate | hard | Stable `RC-NNN`; a changed requirement gets a successor and a `superseded` pointer. |
| `evidence-grounded` persona | hard | Must cite ≥1 concluded study; a persona on an objective alone caps at `evidence-thin`. Elicitation cannot raise the tier. |
| Value-alignment check | soft | If `value-framework.md` exists, each user model traces to a vision element / driver / lever; flag any that don't. |
| Upstream-staleness sweep | soft | `scripts/sync-status` before user-models; re-process the delta if upstream changed. |
| `decisions/` writes | hard (boundary) | Material amendments and study decision records are **proposed** as `ADR-<n>`; a human gates them — Discovery never writes `decisions/`. |

After any synthesis pass run the workspace scripts and report stale downstream consumers:

```bash
scripts/sync-status         # provenance/version staleness sweep over product-context
scripts/sync-traceability   # research → requirement → spec → code chain + study folder structure
scripts/sync-retirement     # retire-don't-delete pointer integrity (superseded studies)
scripts/clawvault-index     # refresh the [[wikilink]] graph (STU-NNN / PER-NNN backlinks)
```
