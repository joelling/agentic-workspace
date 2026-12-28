# Discovery — method index

> **Discovery role** · the diverge half of the **problem** diamond. This index covers the modes,
> their order, where outputs land and the gates. Each mode's steps live in its skill under
> [`../skills/`](../skills/), the steps every mode shares (the routing gate among them) live in the
> role brain [`../CLAUDE.md`](../CLAUDE.md), which every session loads, and each chapter
> ([01-discovery](01-discovery.md), [01b-elicitation](01b-elicitation.md),
> [02-user-models](02-user-models.md)) explains why its mode is shaped that way. Change any of them
> through the `workflow-update` skill.

## Place in the double-diamond

Discovery is the **origin** of the artefact chain — it has no upstream design mode. It explores
the problem space and produces the evidence everything downstream traces back to:

```
research/ (you)  →  requirements/ (Definition)  →  specs/ (Design)  →  product-codebase/ (Develop)
```

**Write-scope: `product-context/research/` only.** `inbox/` is the human quick-capture intake —
you read it and clear items you have triaged, but triage outputs land in `research/`. Anything
touching `requirements/`, `specs/`, `design/`, `decisions/`, or `product-codebase/` is a
**hand-off, an agent proposal, or a cross-role write a human approves** (base rules, *Write-scope*).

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
> and a mixed input is **split** across both containers, never forced into one, by the routing gate
> in the role brain. Forcing a stakeholder session through `design-discovery` invents research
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

## Why the routing gate is shaped this way

Every input passes the three-way gate in the role brain before anything is filed, because the
container decides what can be built from it: a study can ground a persona, an elicitation session
can produce requirement candidates, and an evaluation belongs to Design.

**Speech acts, not room composition.** An earlier version of the gate asked who is in the room.
That is usually unobservable in the inputs we actually get: call transcripts arrive without speaker
labels, and attribution has to be inferred from argument position. Speech acts (requiring and
deciding, against recounting and describing) are observable in the text itself. Room composition
corroborates where labels exist; a session of named stakeholders is a strong prior for elicitation,
never the test.

**Classify the evidence as well as the content.** A confident-looking classification resting on a
single, unlabelled, corrupted source is the failure the low-confidence rule exists to prevent, so
weak evidence means split or ask, and the artefact states its confidence either way.

**Split is the default for mixed inputs, not the last resort.** Workshops routinely contain domain
education, which is genuine evidence, and requirement setting. That is the normal shape of a
stakeholder session, not an edge case, and forcing it into one container is what invents research
questions nobody asked.

**The failure modes are asymmetric.** Misfiling a workshop as a study invents research questions and
hypothesis verdicts: loud, and usually caught. Misfiling genuine user evidence as elicitation is
silent: elicitation can never ground a persona, so personas stay `evidence-thin` with nothing
announcing why. When the tests disagree, split or ask rather than guess.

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
| Upstream-staleness sweep | soft | `scripts/sync-status` before every mode (role brain); re-process the delta if upstream changed. |
| `decisions/` writes | hard (boundary) | Material amendments and study decision records are **proposed** as `ADR-<n>`; a human makes the decision, and only then may it be recorded (base rules, *Write-scope*). |
