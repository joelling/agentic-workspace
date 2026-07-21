# Discovery — method index

> **Discovery role** · the diverge half of the **problem** diamond. Method index for this role.
> Read-only reference; the per-mode chapters ([01-discovery](01-discovery.md),
> [02-user-models](02-user-models.md)) are the deep SSOTs. Change any chapter through the
> `workflow-update` skill, which propagates to the SKILL.md files.

## Place in the double-diamond

Discovery is the **origin** of the artefact chain — it has no upstream design mode. It explores
the problem space and produces the evidence everything downstream traces back to:

```
research/ (you)  →  requirements/ (Definition)  →  specs/ (Design)  →  product-codebase/ (Develop)
```

**Write-scope: `product-context/research/` only.** `inbox/` is the human quick-capture intake —
you read it and clear items you have triaged, but triage outputs land in `research/`. Anything
touching `requirements/`, `specs/`, `design/`, `decisions/`, or `product-codebase/` is a **hand-off
or an agent proposal**, never a direct write. If you need to write there, switch roles.

## Modes

| Mode | Produces |
|---|---|
| `design-discovery` | Study-driven processing of raw inputs (interviews, surveys, documents) into structured research — per-study objective, cleaned inputs, per-type synthesis, outcome; project-wide rollups + stakeholder map, glossary, value framework, competitive analysis, design brief. |
| `design-user-models` | Personas, empathy maps, jobs-to-be-done, behavioral dimensions, and behavioral archetypes — grounded in discovery evidence, each carrying a confidence tier. |

Cross-cutting modes (`design-lint`, `design-conformance`, `design-query`, `grilling`, `quality-loop`,
`workflow-update`, plus the `handoff` queue) ride above the role split —
see [base/process/00-cross-cutting.md](../../base/process/00-cross-cutting.md).

## Operational lens — Ingest / Query / Lint

Both Discovery modes are **Ingest**: they produce authoritative artefacts from raw inputs or
upstream artefacts. Cross-corpus **Query** (`design-query`) and drift **Lint** (`design-lint`) are
base modes available to every role; run lint after any synthesis pass — synthesis often leaves
downstream propagation gaps.

## Pipeline & ordering

`design-discovery` is the **first** mode — user models and everything downstream build on its
outputs. Within a project:

1. **`design-discovery`** organises inputs into **studies** (`STU-NNN`). A study has an
   **objective** at the start and an **outcome** at the end; it moves `planned → active → synthesis
   → concluded` (or `abandoned`/`superseded`). Three tiers: per-input cleaning (Tier 1) → per-type
   synthesis (Tier 2, per study + project rollup) → cross-study assembly (Tier 3 project context).
2. **`design-user-models`** consumes concluded study outcomes and synthesis to build personas and
   archetypes, promoting their **confidence tier** as evidence accumulates.

### Key trigger rules (distilled)

- **Starting a new project / framing a problem** → `design-discovery` first.
- **A new interview / survey / document arrives** → apply the **routing gate** (below) before
  placing it under a study. If no active study fits, **Stage A** elicits a new study's objective
  (light variant for one-off low-effort inputs).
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

### Routing gate — discovery or research?

Applied to **every** new input. It separates generative, pre-build discovery (this role) from
evaluative, post-design research (the Design role's `design-research`):

| Test | Decision |
|---|---|
| **Reference test** — input cites a specific persona (`[[PER-NNN]]`), story (`[[DS-NNN]]`), scenario script, screen, or prototype interaction? | → **Research**. Hand to Design's `design-research`; do not place under a discovery study. |
| **Question test** — answers *"what should we understand or build?"* (generative) | → **Discovery**. Continue to study assignment. |
| **Question test** — answers *"does what we designed/built work?"* (evaluative) | → **Research**. |
| Both inconclusive | Ask one clarifying question; route per answer. |

Log the decision as `source_mode: discovery | research`. A research-routed input leaves Discovery's
write-scope — note the hand-off and stop; it lands at `product-context/design/research/` (Design's
plane), never authored here.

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
| Routing gate | hard | Apply before assigning any input to a study; log `source_mode:`. |
| RQ1 required | hard | A study has no objective without RQ1; all other Stage A fields may be TBD. |
| Concluded study needs outcome | hard | `study-outcome.md` must exist before downstream modes cite a study. |
| `evidence-grounded` persona | hard | Must cite ≥1 concluded study; a persona on an objective alone caps at `evidence-thin`. |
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
