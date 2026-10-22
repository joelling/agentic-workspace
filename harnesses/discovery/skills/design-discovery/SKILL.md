---
name: design-discovery
description: >
  Processes raw project inputs (interviews, surveys, analytics, briefs, specs, regulatory docs)
  into structured research, organised by study. Each study is a bounded research effort with a
  stated objective; inputs are routed via the three-way routing gate (elicitation / discovery /
  research), cleaned per study,
  synthesised per type and rolled up across studies, then concluded with an outcome that reports
  verdicts on research questions and hypotheses. Creates into product-context/research/studies/.
  Triggers on: "discovery", "design brief", "stakeholder map", "competitive analysis", "problem
  framing", "start discovery", "understand the problem", "design principles", "domain glossary",
  "interview transcripts", "research synthesis", "process inputs", "clean up transcripts",
  "new study", "study objective", "conclude study", "synthesise study", "STU-", or when beginning
  upstream problem-framing work for a new project. not for stakeholder sessions: a workshop,
  working-session, meeting or client-walkthrough transcript is design-elicitation, even when it
  looks like domain discovery — apply the routing gate before processing, and split a mixed input
  across both containers rather than forcing it into a study. This mode handles evidence about the
  world (users, domain, market); user models and everything downstream build on its outputs.
---

# Discovery: evidence about the world, organised by study

> **Discovery role.** Writes under `product-context/research/`: study folders in `studies/`, the
> project rollups and the Tier 3 project artefacts. Run **Before you write** (the routing gate
> first) and **Close out** in the Discovery role rules. Templates are in `templates/`; interview
> coding is [`coding-interviews.md`](coding-interviews.md). Why: chapter
> [`01-discovery.md`](../../process/01-discovery.md).

A **study** (`STU-NNN`) is a bounded research effort with a declared objective at the start and an
outcome at the end. Every input belongs to one, so every signal is read against the question it
was collected to answer.

## Hard rules

- **Every input belongs to exactly one study**, or waits in `product-context/inbox/` for triage. No
  input has zero declared purpose: even a single meeting note gets a study, with RQ1 at minimum.
- **Hypotheses are study-scoped** (H1, H2…), never registered globally.
- **Never skip Tier 1.** Each raw input is cleaned into its own artefact, keeping its provenance.
- **Synthesis notes contradictions** as well as agreements.
- **Rollups are derived.** Edit the per-study synthesis; regenerate the project rollups.
- **A concluded study needs `study-outcome.md`** before anything downstream cites it, and it fans
  out (Stage C, step 15).
- **A study never retires once concluded.** `superseded` applies only before conclusion, or to an
  abandoned study; the misfiling case is in the role rules.
- **Design principles are specific to this project.** "Be user-friendly" is not a principle.
- **A missing category of input is a gap**, noted in the design brief, never filled with invented
  evidence.
- **Discovery seeds, it does not produce,** personas (`design-user-models`), journeys, stories,
  voice and tone, visual rationale or heuristic evaluation.

## Extraction radar

Scan every input for these signal types before cleaning it. All destinations are under
`product-context/research/`.

| Signal type | Example | Routes to |
|---|---|---|
| People / roles | "the compliance officer approves all changes" | `stakeholder-map.md` |
| Pain signals | "we always have to work around this" | study `qualitative-synthesis.md`, then the rollup |
| Goals / intentions | "I need to", "so that I can" | study `qualitative-synthesis.md` |
| Behavioral observations | what they do against what they say | study `qualitative-synthesis.md` |
| Numeric patterns | completion rates, drop-off, NPS | study `quantitative-synthesis.md` |
| Terminology / jargon | domain words, abbreviations | `domain-glossary.md` |
| Constraints | must / must-not, regulatory limits | `design-brief.md`, constraints |
| Success criteria | KPIs, acceptance thresholds | `design-brief.md`, success metrics |
| Scope signals | what is in or out, what is being replaced | `design-brief.md`, scope |
| Analogous systems | "similar to X", competitor mentions | `competitive-analysis.md` |
| Strategic value / commercial drivers | quantified KPIs, ROI claims | `value-framework.md` |
| Hypothesis-relevant signal | content confirming or contradicting H1/H2 | study synthesis, plus the verdict slot in `study-objective.md` |
| Forces of progress | push · pull · anxiety · habit | study `qualitative-synthesis.md`, seeding `user-models/jtbd.md` |

## Project-relevance filter

Apply after the radar, before a signal goes into an artefact. First match wins.

| # | Question | If yes | If no |
|---|---|---|---|
| 1 | Advances a stated capability in `design-brief.md` or `value-framework.md`? | Capture against that capability | Q2 |
| 2 | Describes a documented user's workflow, pain point or need? | Capture toward a persona or job (seeds `user-models/`) | Q3 |
| 3 | Connects to a value lever in `value-framework.md`? | Capture with the value linkage | Q4 |
| 4 | Could signal scope expansion for a future capability? | Flag it in `design-brief.md` as scope expansion; do not act on it | Q5 |
| 5 | About the vendor's delivery process (sprint planning, environment setup)? | Not a design input: note it as project context only | Q6 |
| 6 | About technical implementation (architecture, database, API)? | Capture only if it creates an end-user constraint | Discard |

When borderline, ask: "Does this help documented users do their jobs better through this product?"

## Step 0: session start

1. Read `research/studies/_registry.md` and surface what is actionable: an `active` study past its
   `expected_end_date` with no outcome, or one whose targeted inputs are all cleaned (propose
   Stage C); unresolved `pending_elicitation:` items (re-ask one this session).
2. Check `product-context/inbox/` for captures awaiting triage (`/triage-inbox`).
3. Ask what the session is for: new input, a study to wrap up, or a follow-up. "Conclude STU-NNN"
   or "synthesise the X study" jumps straight to Stage C.

With no inputs and no documentation at all, ask the researcher to describe the project context and
capture it as a document input under a new study.

## Stage A: start a study

Runs when an input fits no active study, when discovery starts with none, or when triage produces
an input that fits none. Ask in order; any answer may be "TBD" except RQ1, and a TBD becomes an
entry in `pending_elicitation:`, re-asked one per session.

1. "Is this part of a study you've already planned?" (Check `_registry.md`; if so, go to Stage B.)
2. "What is the single research question this work is trying to answer?" (RQ1, required.)
3. "What are you assuming the answer will be? One or two short hypotheses."
4. "Who are you planning to talk to, or what documents are you analysing?"
5. "What's in scope, and what's explicitly out?"
6. "How will you know you've answered the question?"
7. "When do you expect fieldwork to end and synthesis to start?"
8. "Does this connect to a capability, value lever or persona we already have?" (Only if they
   exist.)
9. "Is this a continuation of an earlier study, or part of a series?" (Sets `continues:` or
   `series:`.)

Then assign the next `STU-NNN` from `_registry.md`, copy `templates/study-objective.md` to
`research/studies/STU-NNN_<slug>/study-objective.md` and fill it (`_TBD_` in the body for TBDs),
add a registry row (from `templates/registry.md` on first use; the status lives in the objective's
frontmatter and the row mirrors it), and move any matched inbox captures into the study's `inputs/<type>/`, clearing
them from the inbox.

**Light variant**, for a single meeting note, hallway chat or one document: ask only questions 1–3
and "Was this a one-off, or do you expect more inputs?" Everything else defaults to TBD and gates
nothing. The study
still gets a real `STU-NNN`; a one-off can run Stage C straight away with a one-paragraph outcome,
and the rest of Stage A is asked if it grows.

**Lineage.** `continues: [STU-NNN]` is a tight sequence that chases the predecessor's gaps, and its
objective lists carried, retired and new hypotheses. `series: <id>` groups recurring waves, such as
quarterly check-ins. `see_also:` marks topical overlap with no lineage. Set the reverse pointer on
the predecessor (`continued_by:`, or the shared `series:`).

## Stage B: each new input

1. The routing gate has sent it here. Confirm the study: "This new [interview/survey/document]
   arrived. Does it belong to STU-NNN (<name>) or another study?"
2. Apply the radar and the relevance filter.
3. Clean it into `research/studies/STU-NNN_<slug>/inputs/<type>/<name>.md` from the matching
   template: `templates/interview.md` (read [`coding-interviews.md`](coding-interviews.md) first),
   `templates/survey.md` or `templates/document.md`.

   | Type folder and template | Raw inputs |
   |---|---|
   | `interviews/` | interview and call transcripts, handwritten or audio notes, focus groups, field notes, diary entries, usability notes |
   | `surveys/` | survey results, analytics reports, usage metrics, NPS scores, A/B test data, heatmaps |
   | `documents/` | briefs, requirements docs, technical specs, regulatory docs, meeting notes, org charts, OKR/KPI docs, system audits, brand guidelines, RFPs |
 Frontmatter carries `source_mode: discovery`
   and `study: STU-NNN`. A buyer's own consolidated requirements document is cleaned here as a
   document input; the requirements view itself is Definition's.
4. **Hypothesis check:** "This input has [N] signals tied to H1 and [M] to H2; H1 is leaning
   [confirmed / overturned / partial]. Capture them in the synthesis with citations?"
5. Re-ask one `pending_elicitation:` item, framed by what has been learned.
6. **Drift check**, every second or third input: "Has anything here made you want to change RQ1 or
   the hypotheses?" An amendment re-stamps `study-objective.md`'s provenance header and appends to
   its Amendments log; a material one is also an `ADR-<n>` proposal. A supersede opens a new `STU`
   with `supersedes:`, and the old one takes `status: superseded` and `superseded_by:`.

### Tier 2 synthesis

Per study, aggregate the cleaned inputs of one type, citing only this study's inputs in the
`evidence:` header:

- `qualitative-synthesis.md`: themes (two or more sources, with counts), key quotes, pain signals,
  mental models, open questions, hypothesis-relevant evidence.
- `quantitative-synthesis.md`: behavioral patterns, metrics, statistical signals, contradictions
  with the qualitative, open questions, hypothesis-relevant evidence.
- `document-synthesis.md` (two or more documents): reconciled framing, constraints, success
  criteria, scope, contradictions between documents.

Whenever a study's synthesis changes, regenerate the project rollups at `research/`
(`qualitative-`, `quantitative-`, `document-synthesis.md`), tagging each section `[STU-NNN]`.

## Stage C: conclude the study

Runs when the researcher signals done, all targeted inputs are cleaned, `expected_end_date` has
passed and is confirmed, or "conclude STU-NNN" is asked.

1. "Ready to synthesise STU-NNN? You have [N] interviews, [M] documents, [K] survey responses.
   Anything missing?"
2. Re-ask the remaining `pending_elicitation:` items; unresolved ones go to the outcome's "Gaps
   remaining" with a one-line reason.
3. Run or refresh the study's Tier 2 synthesis.
4. Walk each RQ: "RQ1 was '<question>'. The answer appears to be '<draft>', confidence <X>, on
   <citations>. Does that match your read?"
5. Walk each hypothesis to a verdict (confirmed / overturned / partial / unresolved) and record it
   in `study-objective.md`'s table.
6. Ask what the study did not answer (gaps) and what new questions it raised.
7. For a `continues:` or `series:` study, compare verdicts with the predecessor: "In STU-NNM, H1
   was confirmed; here it is [verdict]. Flag a longitudinal shift?"
8. List the downstream artefacts the outcome affects and agree which to flag.
9. Copy `templates/study-outcome.md` to the study folder and fill it: headline, RQ and hypothesis
   verdicts, gaps, new questions, comparative deltas, downstream effects, decision-record entry.
10. Offer the decision-record entry as an `ADR-<n>` proposal for a human.
11. Set `status: concluded` and `actual_end_date:` on the objective, and re-stamp it.
12. Update the registry row.
13. Regenerate the project rollups.
14. Update the affected sections of the Tier 3 artefacts (below), citing `STU-NNN`.
15. **Fan out** the outcome as the role rules' close-out describes: one handoff per constrained
    role, each carrying the evidence ceiling. An outcome that overturns a hypothesis earlier work
    was built on is the most important thing a study produces.

## Tier 3: project artefacts

Each cites its contributing studies in its `evidence:` header and a "Source studies" section near
the top, and is updated by delta as studies conclude, never rebuilt. The stakeholder map and the
glossary always draw on every study, never one.

| File (under `research/`) | Holds |
|---|---|
| `stakeholder-map.md` | Every person or role: primary user (daily), secondary user (occasional), stakeholder (shapes but does not use); goal, pain point, influence, source |
| `domain-glossary.md` | Every term: full name, abbreviation, plain-language definition, UI implications, source studies |
| `competitive-analysis.md` | Analogous systems from studies and web research: what they do well and poorly, key patterns (information density, data hierarchy, role-based access) |
| `value-framework.md` | Vision → driver → lever → metric: the decision filter for downstream modes |
| `design-brief.md` | Problem statement, design principles, constraints, users summary, success metrics, scope; cross-references the value framework |

*Done when* every input is cleaned into its study, the synthesis notes contradictions, a concluded
study has its outcome, registry row, regenerated rollups and Tier 3 deltas, and its fan-out
handoffs are filed.
