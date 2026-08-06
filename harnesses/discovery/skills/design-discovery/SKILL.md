---
name: design-discovery
description: >
  Processes raw project inputs — interviews, surveys, analytics, briefs, specs, regulatory docs
  — into structured research, organised by study. Each study is a bounded research effort with a
  stated objective; inputs are routed via the THREE-WAY routing gate (elicitation / discovery /
  research), cleaned per study,
  synthesised per type and rolled up across studies, then concluded with an outcome that reports
  verdicts on research questions and hypotheses. Creates into product-context/research/studies/.
  Triggers on: "discovery", "design brief", "stakeholder map", "competitive analysis", "problem
  framing", "start discovery", "understand the problem", "design principles", "domain glossary",
  "interview transcripts", "research synthesis", "process inputs", "clean up transcripts",
  "new study", "study objective", "conclude study", "synthesise study", "STU-", or when beginning
  upstream problem-framing work for a new project. NOT for stakeholder sessions: a workshop,
  working-session, meeting or client-walkthrough transcript is design-elicitation, even when it
  looks like domain discovery — apply the routing gate before processing, and SPLIT a mixed input
  across both containers rather than forcing it into a study. This mode handles evidence about the
  world (users, domain, market); user models and everything downstream build on its outputs.
---

# Discovery — study-driven signal processing into `research/`

> **Scope.** This is the **Discovery** role's mode. It writes **only** under
> `product-context/research/`. It extracts and synthesises signal. It does **not** design
> solutions, and it does **not** write `requirements/`, `specs/`, `design/`, or `decisions/`.
> Where a step would touch those, such as a decision record, the agent *proposes* the artefact
> for the owning role/human to gate. It never crosses scope silently.

> **Quick reference**
> - **Purpose:** transform raw inputs into structured research, organised by study.
> - **Unit of organisation:** studies (`STU-NNN`) — bounded efforts with a declared objective and a final outcome.
> - **Inputs:** interviews, surveys, analytics, briefs, specs, regulatory docs.
> - **Creates:** per study — objective, cleaned inputs, per-type synthesis, outcome. Project-wide — synthesis rollups, stakeholder map, glossary, value framework, competitive analysis, design brief.
> - **Hard rules:** every input belongs to one study (or sits in `product-context/inbox/` awaiting triage). Apply the routing gate before assigning. Hypotheses are study-scoped (H1, H2…). No input has zero declared purpose.
> - **Common mistake:** synthesising without a declared study objective — signal loss and no way to close the loop.

## Dependency check

No upstream design mode. Discovery is the origin of the chain. **Requires** at least one input
from the team, OR a researcher invoking discovery to declare a new study before inputs arrive.

Inputs fall into three categories. Qualitative research covers interview transcripts, usability
notes, and field observations. Quantitative research covers survey results, analytics, and usage
metrics. Project / client documents cover briefs, specs, regulatory docs, and meeting notes.

If no documentation exists, warn the user and ask them to describe the project context verbally.
Capture what they provide as a project/client document input under a newly-elicited study.

## Routing gate — elicitation, discovery, or research?

Applied to **every** new input, in order; **first match wins**. It separates three kinds of input.
Stakeholder **requirement setting** goes to `design-elicitation`. Generative
**pre-build discovery** goes to `design-discovery`. Evaluative **post-design research** goes to
the Design role's `design-research`.

| # | Test | Decision |
|---|------|----------|
| 1 | **Reference test.** Does the input cite a specific persona (`[[PER-NNN]]`), story (`[[DS-NNN]]`), scenario script, screen, or prototype interaction **in order to evaluate it**? | → **Research**. Hand to the Design role's `design-research`; author nothing here. *(A prototype shown as a **stimulus** for defining the target state is not evaluation — that is elicitation.)* |
| 2 | **Speech-act test.** Which speech acts dominate — *requiring, deciding, objecting, scoping, prescribing* (people settling what to build), or *recounting, describing, experiencing* (someone reporting their world)? | Settling → **Elicitation**. Reporting → test 3. |
| 3 | **Question test.** Is the input **evidence about the world** — users, a domain, a market? | → **Discovery**. |
| 4 | **Question test.** Does it answer *"does what we designed or built work?"* | → **Research**. |
| 5 | **Mixed, or low-confidence** (both defined below). | → **Split** it, or **ask** one clarifying question. **Never pick.** |

### Why speech acts, not room composition

An earlier version of this gate asked *who is in the room*. That is usually
**unobservable in the inputs we actually get**. Call transcripts arrive without speaker labels,
and attribution has to be inferred from argument position. Speech acts are observable in the text
itself, so that is the primary discriminator.

Room composition is **corroboration** where labels exist. A session of named stakeholders is a
strong prior for elicitation. It is never the test.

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

Workshops routinely contain two things at once. The first is **domain education**: how the
business works and which constraints bind, which is genuine evidence. The second is
**requirement setting**: what we will therefore build. That is the normal shape of a stakeholder
session, not an edge case. When both are present:

- file the requirement-setting passages as an **elicitation session**;
- file the domain evidence as a **study input**;
- **cross-reference both**, and **do not duplicate the evidence**. Keep one copy, referenced from
  the other container. The house rule is: reference, never mirror.

Prefer splitting to forcing one container. Forcing is what invents research questions nobody asked.

Log the decision as `source_mode: elicitation | discovery | research`. An input routed to
**research** leaves Discovery's write-scope entirely. Note the hand-off and stop. It is never
authored into `product-context/design/`.

> **The failure modes are asymmetric, which is why rule 5 exists.** Misfiling a workshop as a
> study **invents** research questions and hypothesis verdicts. That failure is loud, and usually
> caught. Misfiling genuine user evidence as elicitation is **silent**. Elicitation can never
> ground a persona, so personas stay `evidence-thin` with nothing announcing why. When the tests
> disagree, split or ask; do not guess.

## Extraction radar

The **extraction radar** is the fixed list of signal types to look for in any input, whatever its
format. Applied to **every** input before cleaning. Regardless of input type, always look for:

| Signal type | Routes to (all under `product-context/research/`) |
|-------------|---------|
| People / roles | `stakeholder-map.md` |
| Pain signals | study `qualitative-synthesis.md` + project rollup |
| Goals / intentions | study `qualitative-synthesis.md` |
| Behavioral observations | study `qualitative-synthesis.md` |
| Numeric patterns | study `quantitative-synthesis.md` |
| Terminology / jargon | `domain-glossary.md` |
| Constraints | `design-brief.md` — constraints |
| Success criteria | `design-brief.md` — success metrics |
| Scope signals | `design-brief.md` — scope |
| Analogous system references | `competitive-analysis.md` |
| Strategic value / commercial drivers | `value-framework.md` |
| Hypothesis-relevant signal | study `qualitative-`/`quantitative-synthesis.md` + verdict slot in the study's `study-objective.md` |
| Forces of progress (push · pull · anxiety · habit) | study `qualitative-synthesis.md` → seeds `user-models/jtbd.md` |

## Project-relevance filter

The **project-relevance filter** decides whether an extracted signal is worth capturing at all.
Applied to **every** input after the extraction radar. First match wins.

| # | Question | If YES | If NO |
|---|----------|--------|-------|
| 1 | Advances a stated capability in `design-brief.md` or `value-framework.md`? | Capture against that capability | Q2 |
| 2 | Describes a documented user's workflow, pain point, or need? | Capture toward a persona / JTBD (seeds `user-models/`) | Q3 |
| 3 | Connects to a value lever in `value-framework.md`? | Capture with explicit value linkage | Q4 |
| 4 | Could be a scope-expansion signal for a future capability? | Flag in `design-brief.md` as scope expansion; don't act on it now | Q5 |
| 5 | About vendor/implementor delivery process? | Not a design input. Discard (note as project context only). | Q6 |
| 6 | About technical implementation? | Capture **only** if it creates an end-user constraint. Otherwise discard. | Discard. |

When borderline, ask: **"Does this help documented users do their jobs better through this product?"**

## Workflow

### Step 0 — session start

On every invocation, before anything else:

1. Read `product-context/research/studies/_registry.md` and surface **actionable studies**:
   - `status: active` past `expected_end_date` without an outcome → propose Stage C.
   - Targeted inputs all cleaned → propose Stage C.
   - Unresolved `pending_elicitation:` items → re-ask one item this session.
2. Check `product-context/inbox/` for raw human captures awaiting triage. The inbox is the
   workspace's quick-capture intake, and triaging it is Discovery's job. See the `triage-inbox`
   command/skill.
3. Ask: *"Anything in mind for this session — new input to ingest, a study to wrap up, or a follow-up?"*

If the researcher invokes a specific entry like *"conclude STU-001"* or
*"synthesise the clinician study"*, jump directly to **Stage C** for that study.

### Stage A — study initiation

Trigger: a new input with no matching active study, OR a researcher invokes discovery without an
active study, OR inbox triage produces an input that fits no existing study.

Ask, in order. **Any question may be answered "unknown" / "TBD" except RQ1.** TBD answers populate
`pending_elicitation:` and are re-asked progressively across Stage B.

1. *"Is this part of a study you've already planned?"* (Look up `_registry.md`. If yes → Stage B.)
2. *"What is the single research question this work is trying to answer?"* (Required. RQ1.)
3. *"What are you assuming the answer will be? List your hypotheses — one or two short statements."*
4. *"Who are you planning to talk to, or what documents are you analysing?"*
5. *"What's in scope? What's explicitly out of scope?"*
6. *"How will you know you've answered the question?"*
7. *"When do you expect fieldwork to end and synthesis to start?"*
8. *"Does this study connect to a specific capability, value lever, or persona we already have?"* (Only if those artefacts exist.)
9. *"Is this study a continuation of an earlier one, or part of a series?"* (Optional. Sets `continues:` and/or `series:`.)

Then **create**:

- Copy the co-located template `templates/study-objective.md` →
  `product-context/research/studies/STU-NNN_<slug>/study-objective.md` (create parent dirs on first write).
- Fill in answers; TBDs become `_TBD_` in the body + entries in `pending_elicitation:`.
- Assign the next available `STU-NNN` (scan `_registry.md`).
- Add a row to `product-context/research/studies/_registry.md`.
- Move any matched `product-context/inbox/` captures into
  `product-context/research/studies/STU-NNN_<slug>/inputs/[type]/`, then clear them from the inbox.

#### Light variant for low-effort inputs

For a single meeting note, hallway chat, or one document where no multi-input study is expected:

- Ask **only** questions 1, 2, 3, plus *"Was this a one-off, or do you expect more inputs in this thread?"*
- Other fields default to TBD in `pending_elicitation:` (they won't gate anything).
- The study still gets a real `STU-NNN`.
- If one-off, Stage C can run immediately with a one-paragraph outcome.
- If the researcher later signals expansion, the rest of Stage A is elicited then.

### Stage B — mid-study (objective exists, new inputs arrive)

For each new input:

1. **Apply the routing gate** (Reference test + Question test). If research, hand off; stop.
2. *"This new [interview/survey/document] arrived. Does it belong to STU-NNN (<name>) or a different study?"*
3. Apply the **project-relevance filter**.
4. Clean the input per the Tier 1 templates below. **Create** at
   `product-context/research/studies/STU-NNN_<slug>/inputs/[type]/[name].md`. Each cleaned input
   carries `source_mode: discovery` and `study: STU-NNN` frontmatter.
5. **Hypothesis-relevance check.** *"This input contains [N] signals tied to H1, [M] tied to H2. H1 is now leaning toward [confirmed / overturned / partial]. Capture in qualitative-synthesis with citations?"*
6. **Deferred elicitation.** If `pending_elicitation:` is non-empty, re-ask **one** item, framed against what's been learned.
7. **Drift check (every 2nd or 3rd input).** *"Has anything you've heard made you want to change RQ1 or the hypotheses? Amend the objective, or open a new study?"*
   - Amend → re-stamp the provenance header on `study-objective.md`, append to its Amendments log.
   - Material amendment → the agent **proposes** an `ADR-<n>` for `product-context/decisions/`. A
     human gates it. It is out of Discovery's write-scope and is never authored here.
   - Supersede → new `STU` with a `supersedes:` pointer; old study sets `status: superseded`, `superseded_by:`.

#### Tier 1 templates (study-scoped, created into `inputs/[type]/`)

**Tier 1** is the per-input cleaning layer. Each raw file becomes one structured artefact inside
the study it belongs to.

**Interview / transcript** → `inputs/interviews/[name].md`
```markdown
<!-- artifact: product-context/research/studies/STU-NNN_<slug>/inputs/interviews/[name].md | mode: design-discovery | updated: [DATE] | evidence: — -->
---
study: STU-NNN
source_mode: discovery
participant_role: <role/title, anonymised if needed>
input_format: <call transcript / handwritten notes / audio>
date_collected: [DATE]
---

## [Interview Name] — [DATE]

### Key moments
| Topic | What was said | Signal type |
|-------|---------------|-------------|

### Direct quotes (verbatim, worth preserving)
- "[quote]"

### Signals extracted
- Pain signals:
- Goals:
- Behaviors observed:
- Terminology:
- People/roles mentioned:

### Hypothesis-relevant signals
- H1: <signal supporting/contradicting H1, with quote>
- H2: <signal supporting/contradicting H2, with quote>

### Switch timeline
*Only when the participant already solved this somehow (a tool, a workaround, a habit). The triggering event is load-bearing — participants rarely volunteer it, but can recall it precisely.*

| Stage | What happened | When |
|---|---|---|
| First thought | | |
| Passive looking | | |
| Active looking | | |
| **Triggering event** | | |
| The hire | | |
| Life after | | |

### Forces of progress
*`push + pull > anxiety + habit`. Anxiety and habit oppose progress, so they never arrive as feature requests — and they decide adoption more often than pull does.*

- **Push** (dissatisfaction with the current situation):
- **Pull** (appeal of the new way):
- **Anxiety** (fear of the new — risk, competence, the unknown):
- **Habit** (attachment to what already works):

> Write `not probed` for any force the interview did not ask about.
> **Never infer a force from a transcript that did not probe it** — a fabricated anxiety is worse
> than a recorded gap.
```

**Survey / analytics** → `inputs/surveys/[name].md`
```markdown
<!-- artifact: product-context/research/studies/STU-NNN_<slug>/inputs/surveys/[name].md | mode: design-discovery | updated: [DATE] | evidence: — -->
---
study: STU-NNN
source_mode: discovery
sample_n: <number>
input_format: <survey / analytics report / NPS>
date_collected: [DATE]
---

## [Survey / Report Name] — [DATE] (n=[count])

### Quantitative summary
| Question / Metric | Result |
|-------------------|--------|

### Qualitative open-text themes
- [Theme]: [description] (n=[count])

### Signals extracted
- Behavioral patterns:
- Pain signals:
- Open questions surfaced:

### Hypothesis-relevant signals
- H1:
- H2:
```

**Project / client document** → `inputs/documents/[name].md`
```markdown
<!-- artifact: product-context/research/studies/STU-NNN_<slug>/inputs/documents/[name].md | mode: design-discovery | updated: [DATE] | evidence: — -->
---
study: STU-NNN
source_mode: discovery
document_type: <brief / requirements doc / regulatory / meeting notes / other>
date_collected: [DATE]
---

## [Document Name] — [Type]

### Extracted signals
- Problem framing:
- Constraints (regulatory / technical / org / timeline):
- Success criteria:
- Scope (in / out / ambiguous):
- People/roles mentioned:
- Terminology:
- Analogous systems mentioned:

### Hypothesis-relevant signals
- H1:
- H2:
```

> A pre-existing aggregated requirements document, meaning the buyer's own consolidated,
> UI-agnostic requirements, is cleaned here as a **document** input. It is *evidence*. The
> aggregated requirements **view** itself lives natively in `product-context/requirements/`,
> which is the Definition role's plane. Discovery never writes it.

#### Tier 2 — per-study synthesis (created into the study folder)

Aggregate across all cleaned inputs of the same type **within the study**. Each Tier 2 file's
`evidence:` header cites the cleaned inputs in this study only. Must note **contradictions**, not
just agreements.

- `studies/STU-NNN_<slug>/qualitative-synthesis.md` — themes (2+ source occurrences with evidence counts), key quotes, consolidated pain signals, mental models, open questions, hypothesis-relevant accumulation.
- `studies/STU-NNN_<slug>/quantitative-synthesis.md` — behavioral patterns, metrics, statistical signals, contradictions with qualitative, open questions, hypothesis-relevant accumulation.
- `studies/STU-NNN_<slug>/document-synthesis.md` — reconciled framing, constraints, success criteria, scope, inter-document contradictions.

#### Tier 2 — project-wide rollup (derived, created at `research/`)

Whenever any study's Tier 2 changes, regenerate at `product-context/research/`:

- `qualitative-synthesis.md` — themes across studies; sections tagged `[STU-NNN]` for provenance.
- `quantitative-synthesis.md` — metrics across studies.
- `document-synthesis.md` — framing across studies.

Rollups are **derived** artefacts. Edit the per-study synthesis; regenerate the rollups.

### Stage C — synthesis / wrap-up

Trigger: researcher signals done, all targeted inputs cleaned, `expected_end_date` passed and
confirmed at Step 0, or *"conclude STU-NNN"* invoked directly.

1. *"Ready to synthesise STU-NNN? You have [N] interviews, [M] documents, [K] survey responses. Anything missing?"*
2. **Resolve `pending_elicitation:`** — re-ask remaining items. Unresolved ones land in the outcome's "Gaps remaining" with one-line justifications.
3. Run study-scoped Tier 2 synthesis (or refresh).
4. Walk through each RQ: *"RQ1 was '<question>'. The answer appears to be '<draft>'. Confidence: <X>. Evidence: <citations>. Does that match your read?"*
5. Walk through each hypothesis: *"H1 was '<statement>'. Evidence supports / contradicts / is mixed. Verdict?"* Record in `study-objective.md`'s hypothesis table.
6. *"What did this study NOT answer that you'd hoped it would?"* (gaps) *"What new questions did this raise?"* (new questions).
7. **Comparative check.** If `continues:` or `series:` is set: *"In predecessor STU-NNM, H1 was confirmed. Here it's [verdict]. Flag as a longitudinal shift?"*
8. *"Based on the outcome, here's what needs updating downstream: <list>. Approve which propagations to flag as stale?"* (Discovery flags; the owning roles act.)
9. Copy the co-located template `templates/study-outcome.md` →
   `studies/STU-NNN_<slug>/study-outcome.md`. Fill in: headline, RQ verdicts, hypothesis verdicts,
   gaps, new questions, comparative deltas, downstream effects, decision-record entry.
10. The decision-record entry is **proposed** as an `ADR-<n>` for `product-context/decisions/`.
    The agent offers it and a human gates it. Discovery does not write `decisions/`.
11. Update `study-objective.md` frontmatter: `status: concluded`, `actual_end_date:`; re-stamp its provenance header.
12. Update the `studies/_registry.md` row.
13. Regenerate the project-wide Tier 2 rollups.
14. Regenerate Tier 3 artefacts (delta only: the affected sections). Cite `STU-NNN` in each
    `evidence:` header and "Source studies" section.
15. **Fan out the outcome (Stage C′).** The outcome's *Downstream effects* section names the roles
    this study informs. Naming them there is not enough, since none of them has a reason to open a
    study folder. File one handoff per constrained role:
    ```bash
    scripts/handoff file --to <role> --kind context \
      --what "STU-NNN concluded: <headline>" \
      --ref "STU-NNN" \
      --why "<what it rules in or out for that role> — EVIDENCE CEILING: <n, and any bias>" \
      --needs "<what it unblocks, revises, or retracts>"
    ```
    Design and Develop get `context`. A requirement that should now exist or be revised is
    `action` to Definition. A hypothesis verdict that overturns a decision already taken is an
    `ADR-<n>` proposal to the human.

    The **evidence ceiling** is the strongest claim the evidence can support.
    **Always carry the evidence ceiling**, meaning sample size and known bias. That stops anyone
    downstream reading an n=1 finding as a population fact.
    **Handoffs are also how a study retracts:** an outcome that overturns a hypothesis earlier work
    was built on is the most important thing a study produces. The roles that built on it will not
    discover it from a registry row.
16. If part of a series, `design-query` Phase A will refresh the series view on the ClawVault
    graph (`scripts/clawvault-index`) on its next run. There is no separate wiki tree to write.

### Tier 3 — cross-study assembly (project-level, created at `research/`)

Project-level artefacts that aggregate signals across all studies. Each carries `evidence:` citing
contributing studies, plus a "Source studies" section near the top. They are updated incrementally
as studies conclude. A new outcome triggers a delta update, not a rebuild.

- **Stakeholder map** → `product-context/research/stakeholder-map.md` — every person/role signal
  across studies. Primary user (daily) / secondary user (occasional) / stakeholder (shapes but
  doesn't use). Goal, pain point, influence, source.
- **Domain glossary** → `product-context/research/domain-glossary.md` — every terminology signal:
  full name, abbreviation, plain-language definition, UI implications, source studies.
- **Competitive analysis** → `product-context/research/competitive-analysis.md` — analogous
  systems referenced across studies + web research. What they do well, poorly, key patterns
  (information density, data hierarchy, role-based access).
- **Value framework** → `product-context/research/value-framework.md` — vision → driver → lever →
  metric hierarchy. The decision filter for downstream modes. Cites contributing studies.
- **Design brief** → `product-context/research/design-brief.md` — problem statement, design
  principles, constraints, users summary, success metrics, scope boundaries. Cites contributing
  studies and cross-references `value-framework.md`.

## Longitudinal studies — series and continuations

Connect same-topic studies across time:

| Field | Use when |
|-------|----------|
| `continues: [STU-NNN]` | Tight, sequential lineage. New study chases the predecessor's gaps; new objective lists carried / retired / new hypotheses. |
| `series: <series-id>` | Loose, recurring waves — annual reviews, quarterly check-ins. |
| `see_also: [STU-NNN, ...]` | Topical overlap, no formal lineage. |

Reverse pointers (set when a successor is created): `continued_by: [STU-NNM]`, shared `series:`.
Stage C step 7 compares verdicts against the predecessor and flags longitudinal shifts.
`design-query` Phase A surfaces a study-series view on the ClawVault graph when 2+ studies share a
`series:` value.

## Provenance & staleness protocol

Every output carries the workspace provenance header as its first line:

```text
<!-- artifact: product-context/research/stakeholder-map.md | mode: design-discovery | updated: 2026-07-01 | evidence: STU-001/qualitative-synthesis.md@v3, STU-002/document-synthesis.md@v1 -->
```

After producing or updating artefacts, run the workspace scripts and report:

```bash
scripts/sync-status          # provenance/version staleness sweep over product-context
scripts/sync-traceability    # validates the research → requirement → spec → code chain + study folder structure
scripts/sync-retirement      # retire-don't-delete pointer integrity (superseded studies keep incoming refs intact)
scripts/clawvault-index      # refresh the [[wikilink]] graph (STU-NNN / PER-NNN backlinks)
```

Then report which downstream consumers are now potentially stale. Two examples are user models
citing a revised `study-outcome.md`, and the Definition role's requirements citing a revised
brief. Discovery flags them; it does not edit downstream artefacts.

## Output checklist

**Per study** (under `product-context/research/studies/STU-NNN_<slug>/`)
- [ ] `study-objective.md` — created at Stage A
- [ ] `inputs/interviews/[name].md` — one per interview
- [ ] `inputs/surveys/[name].md` — one per survey
- [ ] `inputs/documents/[name].md` — one per document
- [ ] `qualitative-synthesis.md` — if qualitative inputs
- [ ] `quantitative-synthesis.md` — if quantitative inputs
- [ ] `document-synthesis.md` — if 2+ project documents
- [ ] `study-outcome.md` — created at Stage C

**Project-wide** (under `product-context/research/`)
- [ ] `studies/_registry.md` — index of all studies
- [ ] `qualitative-synthesis.md` — rollup
- [ ] `quantitative-synthesis.md` — rollup
- [ ] `document-synthesis.md` — rollup
- [ ] `value-framework.md`
- [ ] `stakeholder-map.md`
- [ ] `domain-glossary.md`
- [ ] `competitive-analysis.md`
- [ ] `design-brief.md`

## Rules

- **Write-scope: `product-context/research/` only.** Any step that wants `requirements/`,
  `specs/`, `design/`, or `decisions/` is a hand-off or a *proposal*, never a direct write. If you
  find yourself needing to write there, switch roles.
- **Every input belongs to exactly one study** (or sits in `product-context/inbox/` awaiting
  triage). No final input lives in a global pool.
- **No input has zero declared purpose.** Even a single meeting note triggers Stage A (light variant). RQ1 is the minimum.
- **Apply the routing gate before assigning to a study.** Reference test → Question test → if both inconclusive, ask one clarifying question. Log the decision as `source_mode:`.
- **Hypotheses are study-scoped (H1, H2…).** Never globally registered.
- **TBD answers are acceptable** for any Stage A question except RQ1. They go into `pending_elicitation:` and are re-asked one per session.
- **Concluded studies require `study-outcome.md`** before downstream modes may cite them.
- **A concluded study fans out.** File a `--kind context` handoff per constrained role (Stage C′),
  every one carrying the evidence ceiling. Naming consumers in the outcome is not reaching them.
- **A study never retires once concluded.** `superseded` only applies pre-conclusion or to abandoned studies (no outcome). Retire-don't-delete: a superseded study keeps its incoming references; it is never deleted or ID-reused.
- **Discovery is signal extraction and synthesis, not solution design.**
- **Per-input cleaning preserves source provenance.** Never skip Tier 1.
- **Code job episodes, not only themes.** A job needs a situation, a struggle, and a hire; a theme is
  a topic. Deriving jobs from themes afterwards produces design principles masquerading as jobs.
- **Never infer a force the interview did not probe.** Mark it `not probed`. A fabricated anxiety
  is worse than a recorded gap.
- **Per-type synthesis notes contradictions**, not just agreements.
- **Project-wide Tier 2 rollups are derived.** Edit the per-study synthesis; rollups regenerate.
- **Tier 3 artefacts cite source studies** in their `evidence:` header and "Source studies" section.
- **Design principles must be specific to this project** ("be user-friendly" is not a principle).
- **If a category of input is absent, note the gap**, and do not fabricate evidence.
- **Discovery does NOT produce**: personas (that's `design-user-models`), journey maps, user
  stories, voice & tone, visual rationale, or heuristic evaluation. It seeds them with evidence.

## Feeds into

- **`design-user-models`** (this role) — `study-outcome.md` is required evidence for
  `evidence-grounded` persona confidence; `qualitative-synthesis.md` (per-study and rollup) grounds
  personas; `stakeholder-map.md` identifies who needs personas.
- **Definition role (`requirements/`)** — the design brief, value framework, and concluded study
  outcomes are the evidence a requirement traces back to.
- **Design role** — `design-research` (Phase B validation) is the evaluative counterpart the
  routing gate separates discovery from; governance elevates recurring study signals to principles.
- **`design-query` / `design-lint`** (base) — query surfaces every `STU-NNN` on the ClawVault
  graph; lint surfaces stale studies, orphan inbox captures, and missing objectives/outcomes.
