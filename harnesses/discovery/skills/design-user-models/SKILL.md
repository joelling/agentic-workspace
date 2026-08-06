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

> **Scope.** This is the Discovery role's mode. It writes only under
> `product-context/research/user-models/`. Ground every persona in discovery evidence rather than
> inventing it. Where the evidence is absent, label the model hypothetical. Do not fake it.

## Purpose

Build a detailed representation of each user type, so that every downstream design decision can be
validated against a real user need rather than against an assumption.

Each layer answers a different question. Personas answer "who". Empathy maps answer
"what do they think and feel". JTBD answers "what are they trying to accomplish". Behavioral
archetypes answer "how do they behave under constraint", and they are cross-role patterns derived
from tension dimensions.

User models are **living artefacts**. That means they start as hypotheses and gain confidence as
evidence accumulates. Aim for progressive refinement rather than for perfection at the first pass.

## The four layers (+ one meta-layer)

| Layer | What it captures |
|---|---|
| **Persona** | Who they are: demographics, goals, frustrations, context of use. |
| **Empathy map** | What they think, feel, say, and do. |
| **JTBD** | What they are trying to accomplish, one job at a time. |
| **Behavioral archetype** | How they behave under constraint. |
| **Confidence** (meta) | How much evidence supports each model. |

Each job carries functional, emotional and social **dimensions**, which are three aspects of that
single job. Behavioral archetypes are cross-role clusters drawn from the tension dimensions in step
5. Confidence is the meta-layer, and it applies to personas, jobs and archetypes alike.

## Dependency check

These inputs are **soft dependencies**. A soft dependency is one whose absence produces a warning
rather than a block, so the mode still runs without it. All of them sit under
`product-context/research/`:

- `stakeholder-map.md` — identifies who the users are.
- `design-brief.md` — provides problem context.
- `studies/STU-NNN_<slug>/study-outcome.md` — required for `evidence-grounded` confidence. A
  persona grounded only in a `study-objective.md`, with no concluded outcome, caps at
  `evidence-thin`.
- `qualitative-synthesis.md` (project rollup) and `studies/STU-NNN_<slug>/qualitative-synthesis.md`
  (per study) — the evidence base for personas.
- `quantitative-synthesis.md` — behavioral patterns and metrics.

Not all of these inputs will be available. Progressive confidence, below, says how to proceed at
each level.

## Step 0 — upstream sync (staleness)

Run these four checks before starting the workflow.

1. **Value alignment check.** If `value-framework.md` exists, verify that each output traces to a
   vision element, a driver, or a lever. Where an output connects to no documented user need and to
   no value lever, question whether it belongs. If no value framework exists yet, proceed anyway,
   and flag any output whose purpose is unclear.
2. Compare the `evidence:` headers on existing user-model files against the current versions of the
   discovery artefacts they cite. Run `scripts/sync-status` for the staleness sweep.
3. If upstream has changed, report what changed and classify it. **Additive** means new artefacts
   have appeared. **Corrective** means existing artefacts were revised. **Structural** means a new
   role emerged or the problem was reframed. Then ask whether to re-process or to proceed.
4. If re-processing, update incrementally. Process the delta rather than rebuilding from scratch.

## Progressive confidence

Each user model carries a confidence tier reflecting evidence strength:

| Tier | Evidence base |
|---|---|
| **Hypothetical** | No discovery. Project brief or domain knowledge only. Every claim is flagged for validation. |
| **Evidence-thin** | Partial discovery: cleaned inputs from one or more studies, but no `study-outcome.md` yet. A persona citing only `study-objective.md` caps here. |
| **Evidence-grounded** | At least one concluded study, meaning a `study-outcome.md` exists. Ideally full synthesis across qual, quant and docs from one or more concluded studies. The persona cites the contributing `[[STU-NNN]]`. |
| **Validated** | Post-validation feedback incorporated, either through the Design role's `design-research` Phase B or from real usage data. |

Each persona, each archetype and each job carries a confidence tier and an evidence base. Personas
name their grounding studies as `study_evidence: [STU-NNN]` in frontmatter.

Personas and archetypes also carry evidence gaps and their own evolution log. `jtbd.md` carries a
single evolution log for the whole register. Example trace:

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

List every distinct user role, working from `stakeholder-map.md` and from any requirement-level user
stories that exist.

A role is distinct if it differs in goals, in permissions, in frequency of use, or in domain
expertise. Avoid over-segmenting. 3–5 personas is usually enough, and a larger set stops being
memorable.

### Step 2 — build personas

For each primary role, create a persona at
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

For each primary persona, create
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

Write one entry per job. Functional, emotional and social are **dimensions of the same job**, which
means they are three aspects of one entry rather than three separate job lists. Splitting them
manufactures duplicate jobs, and it orphans a feeling from the task it belongs to.

A job may carry one dimension, two, or all three. Mark the ones it does not carry.

Create `product-context/research/user-models/jtbd.md`. It holds an index table, then one block per
job:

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

The statement format is "When [situation], I want to [motivation], so I can [outcome]."

The **situation** clause is what makes a job causal, so name it concretely rather than as a
category. The persona field scopes the evidence; it does not segment the job, because the situation
already carries the context. With one persona in the project the field carries no discriminating
information, so do not read it as segmentation.

Every job carries a `JOB-NNN` stable ID. Write it twice on the same line: the plain ID, which is the
foreign key that scripts resolve against, and the `[[JOB-NNN]]` wikilink, which is the traversable
graph edge. There is one ID space, IDs are not reused, and a job that falls away is retired rather
than deleted. An un-IDed job is invisible to the graph and to every downstream gate.

Definition routes each job by dimension:

| Dimension | Where it routes |
|---|---|
| *Functional* | task flow → process flow → stories |
| *Emotional* | the journey stage's emotional arc, then story AC |
| *Social* | constraints (`BR-NN`, non-functional AC) |

#### The outcome rule

A desired outcome states how the user would *measure* success, in a form that survives any
solution:

- ✅ "Minimise the time it takes to confirm a deposit has arrived."
- ❌ "Show arrival as a state badge." — a solution.
- ❌ "Detect, don't ask." — a design principle.

If it cannot be stated as something measurable then it is not an outcome. It is a design idea, and
it belongs downstream, as a value lever or as a `GP-NN` principle. It never belongs in a research
artefact.

#### Prioritisation without a survey

Outcome-Driven Innovation, usually abbreviated to ODI, ranks outcomes by importance against
satisfaction. That ranking needs a sample. Do not fabricate an opportunity score from a handful of
interviews. Record the frequency, the cost of the current solution, and the confidence tier
instead, and let Definition weigh them.

#### The four forces

The **four forces** are `push + pull > anxiety + habit`. Push and pull move the person toward a new
solution, while anxiety and habit hold them to the old one. Forces decide adoption, and outcomes
only decide value.

Carry push, pull, anxiety and habit across from the interview coding in `design-discovery`. Anxiety
and habit oppose progress, so they never arrive as feature requests. A product that replaces
something already working is decided by those two.

Where the interview did not probe a force, write `not probed`. Never infer one from a transcript
that did not ask.

### Step 5 — map behavioral dimensions

Work from the discovery synthesis: qualitative pain signals, behavioral patterns, and contextual
observations. Identify 2–5 sets of opposing tensions that produce different design implications at
each pole.

Each dimension is an axis with a pole at either end. For example, "Physical environment ↔ Platform/system"
or "Information gap ↔ Process friction."

For each dimension, document the two poles, the discovery evidence behind it, and why the tension
matters, meaning what changes at each pole. Discard any dimension where both poles lead to the same
design response. Cap the set at 5, because more than that dilutes focus.

Create `product-context/research/user-models/behavioral-dimensions.md`:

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

Plot research participants and evidence clusters onto the dimension space. Name the clusters that
emerge at the intersections, and name only those clusters that evidence backs.

With 2 dimensions you get up to 4 archetypes. With 3 dimensions you get up to 8. Create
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

Document the users who do not fit a primary persona:

- someone holding multiple roles at once;
- new users and power users of the same role;
- users with accessibility needs;
- unusual contexts, such as field work or an emergency;
- participants who sit between archetype clusters, or whose archetype shifts by context.

Add them as a section at the bottom of `jtbd.md`, or as separate lightweight persona files. These
users often reveal the most important design constraints.

## Incremental updates

When re-invoked with new upstream data, do not rebuild from scratch:

1. **Detect delta** — compare current upstream versions to the `evidence:` headers.
2. **Process the delta** — extract signals from changed artefacts only.
3. **Revise affected models** — update the impacted personas, empathy maps and JTBDs; leave the
   rest alone.
4. **Promote confidence** — if new evidence strengthens a model, promote its tier.
5. **Re-evaluate dimensions** — new data may shift poles, add dimensions, or redistribute
   participants across archetypes. Update the mappings.
6. **Log evolution** — add a revision entry to each updated model's evolution log.
7. **Re-stamp provenance** — bump the `evidence:` header on changed outputs, then report which
   downstream consumers are now potentially stale.

The evolution log is mandatory. Every version change records the date, the evidence source, and what
changed. It serves two purposes. It gives traceability, so any downstream decision can trace back to
when a persona changed and why. It also gives learning, because it reveals which assumptions were
wrong.

## ClawVault graph overlay

Persona files emit stable IDs (`PER-NNN`), and they reference stories (`DS-NNN`) and research
findings (`RF-NNN`). `jtbd.md` emits jobs (`JOB-NNN`), which is the foreign key that Definition's
coverage gate resolves against.

The workspace overlay convention is that every stable-ID reference appears twice on the same line,
once in plain form and once in `[[wikilink]]` form. The plain ID is the foreign key for scripts, and
the wikilink is the traversable graph edge:

- Persona ID in the heading: `## PER-03 — <Role Title> [[PER-03]]`.
- In prose and "Where they appear" tables: `DS-017 [[DS-017]]`, `RF-011 [[RF-011]]`.
- In evidence bullets: `- Grounded in RF-011 [[RF-011]]`.

`design-query` Phase A, inherited from base, builds the per-entity persona view on the ClawVault
graph via `scripts/clawvault-index`. Source persona files never write a separate wiki tree. Use
`[[target|alias]]` where you want a readable label.

## Output checklist

All under `product-context/research/user-models/`:

- [ ] `personas/[role].md` — one per primary user role (minimum 2)
- [ ] `empathy-maps/[role]-empathy.md` — one per primary persona
- [ ] `jtbd.md` — jobs register: one `JOB-NNN` entry per job (dimensions, current solution + cost,
      four forces, measurable outcomes, frequency, tier) + edge cases
- [ ] `behavioral-dimensions.md` — 2–5 tension axes with poles, evidence, design relevance
- [ ] `behavioral-archetypes.md` — named archetypes with coordinates, participant mapping, persona cross-reference, design implications

## Rules

- Write-scope is `product-context/research/user-models/` only. Personas are research artefacts,
  rather than requirements or specs.
- Ground every persona in discovery evidence and in designer-provided context, rather than inventing
  it. Every goal and every frustration traces to a stakeholder need or to a brief finding. When
  evidence is absent, label the claim hypothetical.
- Avoid stereotyping. A persona represents a role archetype, rather than a demographic stereotype.
- JTBD statements use the format "When [situation], I want to [motivation], so I can [outcome]."
- Write one entry per job. Functional, emotional and social are *dimensions of one job*, never three
  parallel job lists. Splitting them manufactures duplicates and orphans a feeling from its task.
- Desired outcomes are measurable and solution-free. A statement naming a mechanism, a screen, or a
  principle is a design idea sitting in a research artefact. Route it to a value lever or to a
  `GP-NN`.
- Never fabricate an opportunity score. Ranking importance against satisfaction needs a sample.
  Record the frequency, the cost of the current solution, and the confidence tier instead.
- Every job carries a `JOB-NNN` stable ID, unique and never reused. Definition's coverage gate
  resolves against it, and an un-IDed job cannot be consumed.
- Every job carries a confidence tier, on the same scale as personas.
- Every job carries its four forces (push · pull · anxiety · habit), or `not probed`. Never infer a
  force from an interview that did not probe it.
- Keep personas concise, one page each. Detail goes into empathy maps.
- Every persona carries a confidence tier. Do not present hypothetical models as grounded.
- Re-process incrementally. Do not discard prior work unless it has been structurally invalidated.
- The evolution log is mandatory. Every version change is recorded with its date, its evidence, and
  what changed.
- Derive behavioral archetypes from evidence, rather than inventing them. Each dimension must
  produce different design implications at each pole.
- Archetypes complement personas rather than replacing them. A persona is a role. An archetype is a
  cross-role behavioral pattern.
- Cap behavioral dimensions at 5. If more emerge, prioritise by design impact.
- Do not force a 1:1 mapping between archetypes and personas. The relationship is many-to-many.

## Feeds into

- **Definition role** — journeys are persona-specific, stories reference personas, and archetype
  tensions inform process-flow priorities. Jobs route by dimension: *functional* → task flow →
  process flow → stories; *emotional* → the journey stage's emotional arc; *social* → constraints.
  An emotional job with no journey stage is dropped silently. See
  `definition/process/00-overview.md`, *Routing a job*.
- **Design role** — content adapts to audience expertise, and archetype tensions inform interaction
  state priorities and error strategy. A canvas brief is spec-shaped, carries a `SPEC-<area>-<n>`
  ID, and names its primary persona and serving archetype(s). Validation scenario scripts cover
  archetype-specific paths.
- **`design-lint`** (base) — checks each persona's confidence tier against its cited evidence. A
  persona claiming `evidence-grounded` must cite ≥1 concluded study.
