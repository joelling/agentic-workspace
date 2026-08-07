# Discovery

> **Discovery role** · Mode: `design-discovery` · Method SSOT for this chapter.
> Writes only under `product-context/research/`. Change this chapter through the
> `workflow-update` skill, which propagates to the SKILL.md.

## Why this matters

Every design decision downstream is shaped by how well the problem space is understood. Without
discovery, designers make assumptions about who the users are, what constraints exist, and what
success looks like. Those assumptions compound — a misunderstood constraint in discovery becomes a
broken interaction model in the Design role and a redesigned screen in Figma.

Discovery is not about generating solutions. It is about processing raw inputs into structured
research — so that everything downstream is built on evidence, not guesswork.

Inputs do not arrive in isolation. Each interview, survey, or document was collected for a reason —
to answer a specific question. We organise discovery around those reasons. A **study** is a bounded
research effort with a stated objective, its own inputs, and a wrap-up that reports whether the
objective was met. Synthesising inputs without knowing what they were meant to learn is signal-loss;
declaring an objective up front grounds the synthesis and lets us close the loop at the end.

## The mental model

Think of yourself as a signal processor, not a journalist. Raw inputs arrive in many formats and
qualities: a call transcript, a handwritten interview note, a regulatory PDF, a survey CSV. The job
is not to read and summarise — it is to **route the input to the right study**, classify it, extract
signals, synthesise per type within the study, then assemble cross-study project context.

Three tiers, scoped by study:

1. **Per-input cleaning (Tier 1)** — each raw file is individually structured into a consistent artefact, inside the study it belongs to.
2. **Per-type synthesis (Tier 2)** — cleaned inputs of the same type aggregate into a study-scoped view, AND a project-wide rollup aggregates across studies.
3. **Cross-type assembly (Tier 3)** — signals from all studies combine into the project context artefacts (stakeholder map, brief, etc.).

The same extraction logic applies to every input, regardless of format. A transcript and a
handwritten note are processed identically — the format is noise; the signals are what matter.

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

## Studies — the unit of organisation

A **study** has:

- A stable ID: `STU-NNN`, never reused, assigned in sequence.
- A folder: `product-context/research/studies/STU-NNN_<slug>/`.
- An **objective** at the start — `study-objective.md`: research question(s), hypotheses (H1, H2…), targets, methods, scope, success criteria, timeline.
- Its own input subfolders: `inputs/interviews/`, `inputs/surveys/`, `inputs/documents/`.
- Its own Tier 2 syntheses: `qualitative-synthesis.md`, `quantitative-synthesis.md`, `document-synthesis.md`.
- An **outcome** at the end — `study-outcome.md`: verdicts on each RQ, verdict on each hypothesis (confirmed / overturned / partial / unresolved), gaps remaining, new questions surfaced, comparative deltas if part of a series.

A study moves through `planned → active → synthesis → concluded` (or `abandoned` / `superseded`).
Status lives in `study-objective.md` frontmatter and surfaces in the registry
`studies/_registry.md`.

**Hypotheses are study-scoped.** They are local research instruments (H1, H2…), never globally
registered. A pattern that survives synthesis becomes either a finding cited by user-models, or a
principle the Design role's governance elevates.

**No input has zero declared purpose.** Even a 15-minute meeting note belongs to a study with at
least an RQ. For low-effort inputs the elicitation is light (Stage A light variant), but it still
happens. The workspace's `product-context/inbox/` buffer accepts raw human captures momentarily —
the next discovery session triages them into studies (see the `triage-inbox` command).

### Longitudinal studies — series and continuations

Same-topic studies across time get explicit pointers rather than `see_also:`:

| Field | Meaning | Use when |
|-------|---------|----------|
| `continues: [STU-NNN]` | Picks up directly where a predecessor left off. | Tight, sequential lineage — chasing predecessor's gaps. |
| `series: <series-id>` | One wave of an ongoing series with shared topic and cadence. | Loose, recurring — annual reviews, quarterly check-ins. |
| `see_also: [STU-NNN, ...]` | Topical overlap, no formal lineage. | When studies merely touch the same domain. |

Predecessors receive the reverse pointer when a successor is created (`continued_by:` or shared
`series:`). `design-query` Phase A surfaces a study-series view on the ClawVault graph when 2+
studies share a `series:` value, including a hypothesis-evolution table across waves.

## Inputs

Three categories of raw inputs that route into studies:

| Category | Examples |
|----------|----------|
| **Qualitative research** | Interview transcripts (call exports, handwritten notes, audio transcripts), focus group notes, field notes, diary study entries |
| **Quantitative research** | Survey results, analytics reports, usage metrics, NPS scores, A/B test data, heatmaps |
| **Project / client documents** | Project briefs, requirements docs, technical specs, regulatory docs, meeting notes, org charts, OKR/KPI docs, existing system audits, brand guidelines, RFPs |

Inputs that pass the routing gate to research are not discovery's concern. Inputs that arrive
without a known study land in `product-context/inbox/` and are triaged on the next discovery session
via Stage A.

> A buyer's pre-aggregated, UI-agnostic requirements document is a **document input** here — it is
> evidence, cleaned like any other. The aggregated requirements **view** itself lives natively in
> `product-context/requirements/` (the Definition role's plane), not in research.

## Extraction radar

Regardless of input type, the mode always looks for these signal types and routes each to the
correct output (all under `product-context/research/`):

| Signal type | Example | Routes to |
|-------------|---------|-----------|
| **People / roles** | "the compliance officer approves all changes" | `stakeholder-map.md` |
| **Pain signals** | "we always have to work around this" | study `qualitative-synthesis.md` |
| **Goals / intentions** | "I need to", "so that I can" | study `qualitative-synthesis.md` |
| **Behavioral observations** | what they do vs. what they say | study `qualitative-synthesis.md` |
| **Numeric patterns** | completion rates, drop-off, NPS | study `quantitative-synthesis.md` |
| **Terminology / jargon** | domain words, abbreviations | `domain-glossary.md` |
| **Constraints** | must/must-not, regulatory limits | `design-brief.md` — constraints |
| **Success criteria** | KPIs, acceptance thresholds | `design-brief.md` — success metrics |
| **Scope signals** | what's in/out, what's being replaced | `design-brief.md` — scope |
| **Analogous system references** | "similar to X", competitor mentions | `competitive-analysis.md` |
| **Strategic value / commercial drivers** | quantified KPIs, ROI claims | `value-framework.md` |
| **Hypothesis-relevant signal** | content confirming/contradicting H1/H2 | study Tier 2 + verdict slot in `study-objective.md` |
| **Forces of progress** | "it kept happening, so I…", "the old way is fine, honestly" | study `qualitative-synthesis.md` → seeds `user-models/jtbd.md` |

### Coding an interview — episodes, not just topics

Themes answer *what was discussed*. A **job** needs *what happened*: a situation, a struggle, and
something the person hired to make progress. Coding straight to themes and deriving jobs afterwards
is what produces "jobs" that are really design principles — the theme structure cannot tell the two
apart, so nothing catches it.

For any interview where the participant has **already solved the problem somehow** (a tool they use,
a workaround, a habit), code the **switch timeline** alongside the themes:

`first thought → passive looking → active looking → triggering event → the hire → life after`

The **triggering event** is load-bearing: something changed that made an acceptable situation
unacceptable. Participants rarely volunteer it, and it is the part they can still recall precisely.

Alongside the timeline, capture the **four forces** that decide a switch —
`push + pull > anxiety + habit`:

| Force | What it is | Sounds like |
|---|---|---|
| **Push** | dissatisfaction with the current situation | "it kept happening, so I…" |
| **Pull** | the appeal of the new way | "I imagined I'd finally be able to…" |
| **Anxiety** | fear of the new — risk, competence, the unknown | "I wasn't sure it would actually…" |
| **Habit** | attachment to what already works | "the old way is fine, honestly" |

**Anxiety and habit are the ones that get lost.** They oppose progress, so they never arrive as
feature requests — and they decide adoption more often than pull does. Recording *current solution*
alone captures habit and drops the other three.

This is a **collection and coding** change, not a synthesis one: forces cannot be recovered from an
interview that never probed for them. Where an existing input lacks them, **mark the gap** — never
infer a force from a transcript that did not ask.

## Project-relevance filter

Applied after the extraction radar, before routing signals into artefacts. Six questions in order;
first match wins.

| # | Question | If YES | If NO |
|---|----------|--------|-------|
| 1 | Advances a stated capability in `design-brief.md` or `value-framework.md`? | Capture against that capability | Q2 |
| 2 | Describes a **documented user's** workflow, pain point, or need? | Capture toward a persona / JTBD (seeds `user-models/`) | Q3 |
| 3 | Connects to a **value lever** in `value-framework.md`? | Capture with explicit value linkage | Q4 |
| 4 | Could be a **scope-expansion signal** for a future capability? | Flag as scope expansion in `design-brief.md`; don't act on it now | Q5 |
| 5 | About **vendor/implementor delivery process** (sprint planning, environment setup)? | **Not a design input.** Discard from artefacts; note as project context only. | Q6 |
| 6 | About **technical implementation** (model architecture, DB choice, API design)? | Capture **only** if it creates an end-user **design constraint**. Otherwise discard. | Discard. |

## Process

Three stages, anchored by the study lifecycle. Stage A elicits the objective when a study starts;
Stage B cleans and synthesises inputs into a study; Stage C wraps the study and writes the outcome.
The skill `design-discovery` carries the step-by-step prompts and the per-input templates; this
chapter is the rationale and the contract.

### Step 0 — session start

On every invocation, before anything else: read `studies/_registry.md` and surface actionable
studies (active past `expected_end_date` without an outcome; targeted inputs all cleaned; unresolved
`pending_elicitation:`); check `product-context/inbox/` for raw captures; ask what the session is
for. A direct *"conclude STU-001"* jumps to Stage C.

### Stage A — study initiation

Triggers when a new input arrives with no matching active study, the researcher invokes discovery
without one, or inbox triage produces an input that fits none. The agent elicits RQ1 (required) plus
hypotheses, targets, scope, success criteria, timeline, project connections, and lineage — any field
but RQ1 may be TBD (TBDs become `pending_elicitation:`). Then it copies the co-located
`study-objective.md` template into the study folder, assigns the next `STU-NNN`, adds a registry row,
and moves any matched inbox captures into the study's `inputs/`. A **light variant** (questions
1–3 only) handles one-off low-effort inputs, which can conclude in the same session.

### Stage B — mid-study

For each new input: apply the routing gate, confirm the study, apply the project-relevance filter,
clean the input per the Tier 1 templates (`source_mode: discovery`, `study: STU-NNN`), run the
hypothesis-relevance check, re-ask one deferred-elicitation item, and run the drift check every 2nd
or 3rd input. Amendments re-stamp the objective's provenance header and append to its Amendments log;
a **material** amendment is proposed as an `ADR-<n>` for `product-context/decisions/` — proposed by
the agent, gated by a human, since `decisions/` is outside Discovery's write-scope. A supersede
creates a new `STU` with a `supersedes:` pointer and marks the old one `superseded`.

Tier 2 per-study synthesis aggregates cleaned inputs of the same type within the study and
**must note contradictions, not just agreements**. The project-wide Tier 2 rollups at
`product-context/research/` are **derived** — edit the per-study synthesis; regenerate the rollups.

### Stage C — synthesis / wrap-up

Triggers when the researcher signals done, all targeted inputs are cleaned, `expected_end_date` has
passed and is confirmed, or *"conclude STU-NNN"* is invoked. The agent resolves pending elicitation,
runs/refreshes Tier 2 synthesis, walks each RQ and each hypothesis to a verdict, captures gaps and
new questions, runs the comparative check for series studies, then copies the `study-outcome.md`
template into the study folder and fills it. The decision-record entry is **proposed** as an
`ADR-<n>` for `product-context/decisions/` (human-gated). Finally: mark the objective `concluded`
with `actual_end_date:`, update the registry row, regenerate the rollups, and delta-update affected
Tier 3 artefacts citing `STU-NNN`.

### Stage C′ — fan out the outcome

`study-outcome.md` ends with a **Downstream effects** section naming the artefacts and roles the study
informs. Naming them there is not enough: those roles have no reason to open a study folder.

**As the outcome is written, file one `--kind context` handoff per constrained role**
(`scripts/handoff file`). Each states what the study established, what it **rules in or out** for that
role, and — critically — the **evidence ceiling**, so nobody downstream reads an n=1 finding as a
population fact.

| The outcome affects… | Goes to | Kind |
|---|---|---|
| What may be designed, or a signal worth elevating to a principle | Design | `context` |
| An end-user constraint the implementation must honour | Develop | `context` |
| A requirement that should now exist or be revised | Definition | `action` |
| A hypothesis verdict that overturns a decision already taken | **human**, as an `ADR-<n>` proposal | `context` |

Handoffs are also how a study **retracts**. An outcome that overturns a hypothesis earlier work was
built on is the most important thing a study ever produces, and the roles that built on it will not
find out from a registry row.

Discovery still **flags** rather than edits: the handoff carries the finding, the owning role acts.

### Tier 3 — cross-study assembly

Project-level artefacts that aggregate signals across all studies, each carrying `evidence:` listing
contributing studies and a "Source studies" section, updated incrementally:

- **Stakeholder map** (`stakeholder-map.md`) — every person/role signal. Primary user (daily) / secondary user (occasional) / stakeholder (shapes but doesn't use). Goal, pain point, influence.
- **Domain glossary** (`domain-glossary.md`) — every terminology signal: full name, abbreviation, plain-language definition, UI implications. Living document.
- **Value framework** (`value-framework.md`) — vision → driver → lever → metric hierarchy. The decision filter for downstream modes.
- **Competitive analysis** (`competitive-analysis.md`) — analogous systems across studies + web research. What they do well, poorly, key patterns.
- **Design brief** (`design-brief.md`) — problem statement, design principles, constraints, users summary, success metrics, scope boundaries. Cross-references `value-framework.md`.

## Provenance & downstream sync

Discovery has no upstream design modes, but it is the origin of the artefact chain. Every output
carries the workspace provenance header as its first line:

```text
<!-- artifact: product-context/research/stakeholder-map.md | mode: design-discovery | updated: 2026-07-01 | evidence: STU-001/qualitative-synthesis.md@v3, STU-002/document-synthesis.md@v1 -->
```

After producing or updating artefacts, run the workspace scripts and report which downstream
consumers are now potentially stale — and, for a concluded study,
**file the Stage C′ context handoffs** so those consumers learn of it without having to read a study
folder:

```bash
scripts/sync-status          # provenance/version staleness sweep over product-context
scripts/sync-traceability    # research → requirement → spec → code chain + study folder structure
scripts/sync-retirement      # retire-don't-delete pointer integrity (superseded studies)
scripts/clawvault-index      # refresh the [[wikilink]] graph (STU-NNN backlinks)
```

Discovery **flags** staleness (user models citing a revised outcome; requirements citing a revised
brief). It does not edit downstream artefacts — that crosses role scope.

## Outputs

| File (under `product-context/research/`) | What it contains | Tier | Scope |
|------|-----------------|------|-------|
| `studies/_registry.md` | Index of all studies — STU-NNN, name, status, dates, conclusion link | — | Project |
| `studies/STU-NNN_<slug>/study-objective.md` | Required at study start. RQs, hypotheses, targets, methods, scope, success criteria, lineage, pending elicitation | — | Study |
| `studies/STU-NNN_<slug>/study-outcome.md` | Created at synthesis end. Verdicts on RQs and hypotheses, gaps, new questions, comparative deltas, downstream effects | — | Study |
| `studies/STU-NNN_<slug>/inputs/[type]/[name].md` | Per-input cleaned artefact, study-scoped | 1 | Study |
| `studies/STU-NNN_<slug>/qualitative-synthesis.md` | Themes, quotes, pain signals across the study's qualitative inputs | 2 | Study |
| `studies/STU-NNN_<slug>/quantitative-synthesis.md` | Behavioral patterns, metrics across the study's quantitative inputs | 2 | Study |
| `studies/STU-NNN_<slug>/document-synthesis.md` | Reconciled framing, constraints across the study's documents | 2 | Study |
| `qualitative-synthesis.md` | Project-wide rollup across concluded studies | 2 | Project (derived) |
| `quantitative-synthesis.md` | Project-wide rollup | 2 | Project (derived) |
| `document-synthesis.md` | Project-wide rollup | 2 | Project (derived) |
| `value-framework.md` | Vision, drivers, levers, metrics — cross-study | 3 | Project |
| `stakeholder-map.md` | All actors, cross-study | 3 | Project |
| `domain-glossary.md` | All domain terms, cross-study | 3 | Project |
| `competitive-analysis.md` | Analogous systems, cross-study | 3 | Project |
| `design-brief.md` | Problem statement, principles, constraints, success metrics, scope | 3 | Project |

The `product-context/inbox/` intake is the workspace's quick-capture buffer, not a discovery
deliverable — Discovery triages and clears it.

## Rules

- **Write-scope: `product-context/research/` only.** Anything touching `requirements/`, `specs/`, `design/`, or `decisions/` is a hand-off or a proposal, never a direct write.
- **Every input belongs to exactly one study** (or sits in `product-context/inbox/` awaiting triage). No final input lives in a global pool.
- **No input has zero declared purpose.** Even a single meeting note triggers Stage A (light variant). RQ1 is the minimum.
- **Apply the routing gate before assigning to a study.** Log the decision as `source_mode:`.
- **Hypotheses are study-scoped (H1, H2…).** Never globally registered.
- **TBD answers are acceptable** for any Stage A question except RQ1; they go into `pending_elicitation:` and are re-asked one per session.
- **Concluded studies require `study-outcome.md`** before downstream modes may cite them.
- **A study never retires once concluded.** `superseded` only applies pre-conclusion or to abandoned studies. Retire-don't-delete: a superseded study keeps incoming references; never deleted, never ID-reused.
- **Discovery is signal extraction and synthesis, not solution design.**
- **Per-input cleaning preserves source provenance.** Never skip Tier 1.
- **Code job episodes, not only themes.** A job needs a situation, a struggle, and a hire; a theme is
  a topic. Deriving jobs from themes afterwards is what produces design principles masquerading as
  jobs — nothing downstream catches it.
- **Never infer a force the interview did not probe.** Mark it `not probed`. Push, pull, anxiety and
  habit cannot be recovered from a transcript that did not ask; a fabricated anxiety is worse than a
  recorded gap.
- **Per-type synthesis notes contradictions**, not just agreements.
- **Cross-type assembly (Tier 3) draws from all studies.** The stakeholder map and glossary are never derived from a single study.
- **Project-wide Tier 2 rollups are derived.** Edit the per-study synthesis; rollups regenerate.
- **Tier 3 artefacts cite source studies** in their `evidence:` header and a "Source studies" section.
- **Design principles must be specific to this project.** "Be user-friendly" is not a principle.
- **If a category of input is absent, note the gap** in the design brief — do not fabricate evidence.
- **Discovery does NOT produce**: personas (`design-user-models`), journey maps, user stories, voice & tone, visual rationale, heuristic evaluation. It seeds them with evidence.

## Feeds into

- **[User Models](02-user-models.md)** — `study-outcome.md` is required evidence for `evidence-grounded` persona confidence; `qualitative-synthesis.md` (per-study and rollup) grounds personas; the stakeholder map identifies who needs personas.
- **Definition role (`requirements/`)** — the design brief, value framework, and concluded study outcomes are the evidence a requirement traces back to.
- **Design role** — `design-research` (Phase B validation) is the evaluative counterpart the routing gate separates discovery from; governance elevates recurring study signals to principles; the domain glossary is the terminology source of truth.
- **`design-query` / `design-lint`** (base) — query surfaces every `STU-NNN` on the ClawVault graph; lint surfaces stale studies, orphan inbox captures, missing objectives/outcomes.
