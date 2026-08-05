---
name: design-user-models
description: >
  Creates detailed user representations — personas, empathy maps, jobs-to-be-done, and behavioral
  archetypes — to drive empathy-informed design decisions, grounded in discovery evidence. Use
  when you need to understand who the users are, what they care about, what drives their behavior,
  or how they behave under constraint. Creates into product-context/research/user-models/.
  Triggers on: "personas", "empathy map", "user models", "jobs to be done", "JTBD", "who are the
  users", "user profiles", "user needs", "user goals", "behavioral archetypes", "behavioral
  dimensions", "tension mapping", "archetype matrix", or when any design decision requires
  understanding the user's perspective. Upstream dependency: design-discovery.
---

# User Models — personas, empathy maps, JTBD & behavioral archetypes

> **Scope.** This is the **Discovery** role's mode. It writes **only** under
> `product-context/research/user-models/`. Personas must be grounded in discovery evidence, not
> invented; where evidence is absent the model is labelled hypothetical, not faked.

## Purpose

Build detailed representations of each user type so every downstream design decision can be
validated against real user needs, not assumptions. Personas answer "who"; empathy maps answer
"what do they think and feel"; JTBD answers "what are they trying to accomplish"; behavioral
archetypes answer "how do they behave under constraint" — cross-role patterns derived from tension
dimensions. User models are **living artefacts**: they start as hypotheses and gain confidence as
evidence accumulates. Progressive refinement, not perfection-at-first-pass.

## The four layers (+ one meta-layer)

- **Persona** = who they are (demographics, goals, frustrations, context of use).
- **Empathy map** = what they think, feel, say, and do.
- **JTBD** = what they're trying to accomplish — one job at a time, each carrying functional, emotional, and social **dimensions**.
- **Behavioral archetype** = how they behave under constraint (cross-role clusters from tension dimensions).
- **Confidence** (meta) = how much evidence supports each model — applies to archetypes too.

## Dependency check

**Soft dependencies** (warn if missing, don't block) — all under `product-context/research/`:

- `stakeholder-map.md` — identifies who the users are.
- `design-brief.md` — provides problem context.
- `studies/STU-NNN_<slug>/study-outcome.md` — **required for `evidence-grounded` confidence**. A
  persona grounded only in a `study-objective.md` (no concluded outcome) caps at `evidence-thin`.
- `qualitative-synthesis.md` (project rollup) and `studies/STU-NNN_<slug>/qualitative-synthesis.md`
  (per study) — the evidence base for personas.
- `quantitative-synthesis.md` — behavioral patterns and metrics.

Not all inputs may be available. See **Progressive confidence** for how to proceed at each level.

## Step 0 — upstream sync (staleness)

Before the workflow:

1. **Value alignment check.** If `value-framework.md` exists, verify each output can be traced to a
   vision element, driver, or lever. If an output can't connect to a documented user need or value
   lever, question whether it belongs. If no value framework exists yet, proceed — but flag any
   output whose purpose is unclear.
2. Compare the `evidence:` headers on existing user-model files against the current versions of the
   discovery artefacts they cite (run `scripts/sync-status` for the staleness sweep).
3. If upstream has changed, report what changed — **additive** (new artefacts), **corrective**
   (revised artefacts), or **structural** (new role, problem reframed) — and ask: re-process, or proceed?
4. If re-processing, update **incrementally** — process the delta, don't rebuild from scratch.

## Progressive confidence

Each user model carries a confidence tier reflecting evidence strength:

| Tier | Evidence base |
|---|---|
| **Hypothetical** | No discovery — project brief or domain knowledge only. Every claim flagged for validation. |
| **Evidence-thin** | Partial discovery — cleaned inputs from one or more studies, but no `study-outcome.md` yet. A persona citing only `study-objective.md` caps here. |
| **Evidence-grounded** | At least one **concluded study** (`study-outcome.md` exists). Ideally full synthesis across qual + quant + docs from one or more concluded studies. Persona cites contributing `[[STU-NNN]]`. |
| **Validated** | Post-validation feedback incorporated (via the Design role's `design-research` Phase B, or real usage data). |

Each persona, archetype, **and job** carries a confidence tier and evidence base (personas name
`study_evidence: [STU-NNN]` in frontmatter). Personas and archetypes also carry evidence gaps and
their own evolution log; `jtbd.md` carries one evolution log for the whole register. Example trace:

```markdown
## PER-03 — <Role Title> [[PER-03]]
**Confidence:** Evidence-grounded
**Evidence base:** [[STU-001]] (<study name>, concluded [DATE]) — 3 interviews + survey Q12–Q18; stakeholder map role R-02
**Study evidence:** STU-001 concluded — RQ1 answered, H1 confirmed, H2 partial
**Evidence gaps:** No direct observation; usage frequency inferred from survey, not analytics
**Last updated:** [DATE] (v3, incorporated [[STU-001]] outcome)
```

Persona frontmatter gains a `study_evidence:` list naming the concluded studies that ground it:

```yaml
evidence:
  - product-context/research/studies/STU-001_<slug>/study-outcome.md@v1
  - product-context/research/studies/STU-001_<slug>/qualitative-synthesis.md@v3
study_evidence: [STU-001]
```

## Workflow

### Step 1 — identify distinct user roles

From `stakeholder-map.md` (and any requirement-level user stories that exist), list every distinct
user role. A role is distinct if it differs in **goals**, **permissions**, **frequency of use**, or
**domain expertise**. Don't over-segment — 3–5 personas is usually enough to stay memorable.

### Step 2 — build personas

For each primary role, **create** a persona at
`product-context/research/user-models/personas/[role-name].md`:

```markdown
<!-- artifact: product-context/research/user-models/personas/[role-name].md | mode: design-user-models | updated: [DATE] | evidence: stakeholder-map.md@vN, qualitative-synthesis.md@vN -->

## PER-NNN — [Role Title] [[PER-NNN]]

### Demographics
- Role: [formal title]
- Organization: [where they sit]
- Experience: [years in role, tech comfort level]
- Frequency: [how often they use this system]

### Goals
1. [Primary goal — the #1 thing they need from this system]
2. [Secondary goal]
3. [Tertiary goal]

### Frustrations
1. [What slows them down today]
2. [What causes errors]
3. [What they work around]

### Context of use
- Environment: [office, field, mobile?]
- Time pressure: [high/medium/low]
- Multitasking: [doing other things simultaneously?]
- Data sensitivity: [how careful must they be?]

### Key behaviors
- [How they currently accomplish their goals]
- [Workarounds they've developed]
- [Information they look for first]

### Quote (fictional but representative)
> "[A sentence that captures their mindset]"

### Confidence & evidence
**Confidence:** <tier> · **Evidence base:** <[[STU-NNN]], synthesis citations> · **Gaps:** <…>

### Evolution log
- v1 ([DATE]): Created from <source>. <tier>.
```

### Step 3 — create empathy maps

For each primary persona, **create**
`product-context/research/user-models/empathy-maps/[role-name]-empathy.md`:

```markdown
<!-- artifact: product-context/research/user-models/empathy-maps/[role-name]-empathy.md | mode: design-user-models | updated: [DATE] | evidence: personas/[role-name].md@vN -->

## Empathy Map — [Role Title] [[PER-NNN]]

### Thinks
- [Internal thoughts during key tasks]

### Feels
- [Emotional state — confident? anxious? pressured?]

### Says
- [What they say to colleagues about the system/process]

### Does
- [Observable actions and behaviors]

### Pain points
- [Specific frustrations mapped to touchpoints]

### Gains
- [What would delight them or ease their job]
```

### Step 4 — jobs register

**One entry per job.** Functional, emotional and social are **dimensions of the same job**, not three
separate job lists — splitting them manufactures duplicate jobs and orphans a feeling from the task
it belongs to. A job may carry one, two, or all three; mark the ones it does not.

**Create** `product-context/research/user-models/jtbd.md` — an index table, then one block per job:

```markdown
<!-- artifact: product-context/research/user-models/jtbd.md | mode: design-user-models | updated: [DATE] | evidence: … -->

## Jobs-to-be-Done

| Job | Name | Dimensions | Frequency | Confidence |
|---|---|---|---|---|
| JOB-001 [[JOB-001]] | <short name> | F · E · — | <how often the situation arises> | <tier> |

### JOB-001 — <short name> [[JOB-001]]

**Statement:** When [situation], I want to [motivation], so I can [outcome].
**Persona(s):** PER-NNN [[PER-NNN]]
**Confidence:** <tier> · **Evidence:** [[STU-NNN]] — <themes / passages>
**Frequency:** <observed, or reported and marked as such>

| Dimension | What this job carries |
|---|---|
| **Functional** | <the progress to be made — or `—`> |
| **Emotional** | <how they want to feel — or `—`> |
| **Social** | <how they want to be perceived — or `—`> |

**Current solution:** <what they do today — including "nothing">
**Cost of the current solution:** <money · time · risk · effort it actually costs>

| Force | What decides the switch (`push + pull > anxiety + habit`) |
|---|---|
| **Push** | <dissatisfaction with the current solution — or `not probed`> |
| **Pull** | <appeal of the new way — or `not probed`> |
| **Anxiety** | <fear of switching: risk, competence, the unknown — or `not probed`> |
| **Habit** | <attachment to what already works — or `not probed`> |

**Desired outcomes** (measurable, solution-free — see the outcome rule):
- <direction of improvement> the <metric> <object of control> <contextual clarifier>
```

Statement format: **"When [situation], I want to [motivation], so I can [outcome]."** The
**situation** clause is what makes a job causal — name it concretely, not as a category. The
persona field scopes the evidence; it does not segment the job (the situation already carries the
context). With one persona in the project it carries no discriminating information — do not read
it as segmentation.

**Every job carries a `JOB-NNN` stable ID** — plain FK plus `[[JOB-NNN]]` wikilink on the same line,
one ID space, no reuse, retire don't delete. Definition routes each job **by dimension**: *functional*
→ task flow → process flow → stories; *emotional* → the journey stage's emotional arc, then story AC;
*social* → constraints (`BR-NN`, non-functional AC). An un-IDed job is invisible to the graph and to
every downstream gate.

**The outcome rule.** A desired outcome states how the user would *measure* success, in a form that
survives any solution:

- ✅ "Minimise the time it takes to confirm a deposit has arrived."
- ❌ "Show arrival as a state badge." — a solution.
- ❌ "Detect, don't ask." — a design principle.

If it cannot be stated as something measurable it is not an outcome — it is a design idea, and it
belongs downstream (a value lever, a `GP-NN` principle), never in a research artefact.

**Prioritisation without a survey.** ODI ranks outcomes by importance against satisfaction, which
needs a sample. **Do not fabricate an opportunity score from a handful of interviews** — record
frequency, cost of the current solution, and confidence tier, and let Definition weigh them.

**Forces decide adoption; outcomes only decide value.** Carry push / pull / anxiety / habit across
from the interview coding (`design-discovery`). Anxiety and habit oppose progress, so they never
arrive as feature requests — and a product replacing something that already works is decided by
them. Where the interview did not probe a force, write `not probed`; **never infer one from a
transcript that did not ask.**

### Step 5 — map behavioral dimensions

From discovery synthesis (qualitative pain signals, behavioral patterns, contextual observations),
identify **2–5** sets of opposing tensions that produce different design implications at each pole.
Each dimension is an axis — e.g. "Physical environment ↔ Platform/system" or "Information gap ↔
Process friction." For each, document the two poles, the discovery evidence, and why the tension
matters (what changes at each pole). Discard any dimension where both poles lead to the same design
response; cap at 5 — more dilutes focus.

**Create** `product-context/research/user-models/behavioral-dimensions.md`:

```markdown
<!-- artifact: product-context/research/user-models/behavioral-dimensions.md | mode: design-user-models | updated: [DATE] | evidence: qualitative-synthesis.md@vN -->

## Behavioral Dimensions

### Dimension 1: [Pole A] ↔ [Pole B]
**Evidence:** [discovery sources]
**Design relevance:** [what changes at each pole — e.g. "Pole A needs offline-first; Pole B needs batch operations"]

### Dimension 2: [Pole A] ↔ [Pole B]
...
```

### Step 6 — derive behavioral archetypes

Plot research participants / evidence clusters onto the dimension space. Name the clusters that
emerge at intersections — only name clusters backed by evidence. With 2 dimensions you get up to 4
archetypes; with 3, up to 8. **Create**
`product-context/research/user-models/behavioral-archetypes.md`:

```markdown
<!-- artifact: product-context/research/user-models/behavioral-archetypes.md | mode: design-user-models | updated: [DATE] | evidence: behavioral-dimensions.md@vN -->

## [Archetype Name] — e.g. "The Wayfinder"
**Description:** [one-line behavioral description]
**Dimension coordinates:** [which quadrant/intersection it occupies]
**Participants/evidence:** [who maps here]
**Persona cross-reference:** [which personas appear here — many-to-many] [[PER-NNN]]
**Design implications:** [what this archetype needs that others don't]
**Confidence:** [tier, same scheme as personas]
```

### Step 7 — edge cases & composite users

Document users who don't fit a primary persona: multiple roles at once; new vs. power users of the
same role; users with accessibility needs; unusual contexts (field, emergency); participants who
sit between archetype clusters or whose archetype shifts by context. Add as a section at the bottom
of `jtbd.md` or as separate lightweight persona files. These often reveal the most important design
constraints.

## Incremental updates

When re-invoked with new upstream data, do **not** rebuild from scratch:

1. **Detect delta** — compare current upstream versions to the `evidence:` headers.
2. **Process the delta** — extract signals from changed artefacts only.
3. **Revise affected models** — update impacted personas / empathy maps / JTBDs; leave the rest.
4. **Promote confidence** — if new evidence strengthens a model, promote its tier.
5. **Re-evaluate dimensions** — new data may shift poles, add dimensions, or redistribute participants across archetypes; update mappings.
6. **Log evolution** — add a revision entry to each updated model's evolution log.
7. **Re-stamp provenance** — bump the `evidence:` header on changed outputs; report which downstream consumers are now potentially stale.

The evolution log is mandatory — every version change records date, evidence source, and what
changed. It gives traceability (any downstream decision can trace back to when/why a persona
changed) and learning (reveals which assumptions were wrong).

## ClawVault graph overlay

Persona files emit stable IDs (`PER-NNN`) and reference stories (`DS-NNN`) and research findings
(`RF-NNN`); `jtbd.md` emits jobs (`JOB-NNN`), the FK Definition's coverage gate resolves against.
Per the workspace overlay convention, **every** stable-ID reference appears in both
plain and `[[wikilink]]` form on the same line — the plain ID is the foreign-key for scripts, the
wikilink is the traversable graph edge:

- Persona ID in the heading: `## PER-03 — <Role Title> [[PER-03]]`.
- In prose and "Where they appear" tables: `DS-017 [[DS-017]]`, `RF-011 [[RF-011]]`.
- In evidence bullets: `- Grounded in RF-011 [[RF-011]]`.

`design-query` Phase A (base) builds the per-entity persona view on the ClawVault graph via
`scripts/clawvault-index`; source persona files never write a separate wiki tree. Use
`[[target|alias]]` for readable labels.

## Output checklist

All under `product-context/research/user-models/`:

- [ ] `personas/[role].md` — one per primary user role (minimum 2)
- [ ] `empathy-maps/[role]-empathy.md` — one per primary persona
- [ ] `jtbd.md` — jobs register: one `JOB-NNN` entry per job (dimensions, current solution + cost,
      four forces, measurable outcomes, frequency, tier) + edge cases
- [ ] `behavioral-dimensions.md` — 2–5 tension axes with poles, evidence, design relevance
- [ ] `behavioral-archetypes.md` — named archetypes with coordinates, participant mapping, persona cross-reference, design implications

## Rules

- **Write-scope: `product-context/research/user-models/` only.** Personas are research artefacts, not requirements or specs.
- Personas must be **grounded in discovery evidence and designer-provided context**, not invented. Every goal and frustration traces to a stakeholder need or brief finding; when evidence is absent, label the claim hypothetical.
- Avoid stereotyping. Personas represent role archetypes, not demographic stereotypes.
- JTBD statements use the format "When [situation], I want to [motivation], so I can [outcome]."
- **One entry per job.** Functional, emotional and social are *dimensions of one job*, never three
  parallel job lists — splitting them manufactures duplicates and orphans a feeling from its task.
- **Desired outcomes are measurable and solution-free.** A statement naming a mechanism, a screen,
  or a principle is a design idea in a research artefact — route it to a value lever or a `GP-NN`.
- **Never fabricate an opportunity score.** Importance against satisfaction needs a sample; record
  frequency, cost of the current solution, and confidence tier instead.
- **Every job carries a `JOB-NNN` stable ID**, unique and never reused. Definition's coverage gate
  resolves against it; an un-IDed job cannot be consumed.
- **Every job carries a confidence tier**, on the same scale as personas.
- **Every job carries its four forces** (push · pull · anxiety · habit), or `not probed`. Never infer
  a force from an interview that did not probe it.
- Keep personas concise — one page each. Detail goes into empathy maps.
- Every persona carries a confidence tier. Do not present hypothetical models as grounded.
- Re-process **incrementally** — don't discard prior work unless structurally invalidated.
- The **evolution log is mandatory** — every version change recorded with date, evidence, and what changed.
- Behavioral archetypes are **evidence-derived**, not invented. Each dimension must produce different design implications at each pole.
- Archetypes **complement** personas, not replace them. Personas = roles; archetypes = cross-role behavioral patterns.
- Cap behavioral dimensions at 5. If more emerge, prioritise by design impact.
- Do not force 1:1 mapping between archetypes and personas — the relationship is many-to-many.

## Feeds into

- **Definition role** — journeys are persona-specific; stories reference personas; archetype
  tensions inform process-flow priorities. **Jobs route by dimension** — functional → task flow →
  process flow → stories; emotional → the journey stage's emotional arc; social → constraints. An
  emotional job with no journey stage is dropped silently (`definition/process/00-overview.md`,
  *Routing a job*).
- **Design role** — content adapts to audience expertise; archetype tensions inform interaction
  state priorities and error strategy; a canvas brief (spec-shaped, `SPEC-<area>-<n>`) names its
  primary persona and serving archetype(s); validation scenario scripts cover archetype-specific paths.
- **`design-lint`** (base) — checks each persona's confidence tier against its cited evidence (a
  persona claiming `evidence-grounded` must cite ≥1 concluded study).
