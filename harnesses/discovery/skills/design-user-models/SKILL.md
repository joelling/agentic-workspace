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

# User models: personas, empathy maps, jobs and behavioral archetypes

> **Discovery role.** Writes under `product-context/research/user-models/`. Run **Before you
> write** and **Close out** in the Discovery role rules. Templates are in `templates/`. Why: chapter
> [`02-user-models.md`](../../process/02-user-models.md).

Each layer answers one question. A **persona** is who the user is; an **empathy map** is what they
think, feel, say and do; a **job** (`JOB-NNN`) is what they are trying to accomplish; a **behavioral
archetype** is how they behave under constraint, a pattern that cuts across roles. A **confidence
tier** on every model says how much evidence supports it. Models are living: they start as
hypotheses and gain confidence as studies conclude.

## Hard rules

- **Ground every claim in evidence** and in designer-provided context: each goal and frustration
  traces to a stakeholder need, a study or a brief finding. Without evidence, label the claim
  hypothetical. Personas are research artefacts, not requirements or specs.
- **This mode runs on study evidence only.** Elicitation never grounds a model: a stakeholder's
  description of a user is not evidence of that user.
- **Every model carries a confidence tier** (below), and a hypothetical one is never presented as
  grounded. `evidence-grounded` needs at least one concluded study.
- **One entry per job.** Functional, emotional and social are dimensions of one job, never three
  job lists: splitting them manufactures duplicates and orphans a feeling from its task.
- **Desired outcomes are measurable and solution-free** (the outcome rule).
- **Never fabricate an opportunity score**; record frequency, cost of the current solution and
  confidence instead.
- **Every job carries a `JOB-NNN`**, permanent and never reused; Definition's coverage gate
  resolves against it.
- **Every job carries its four forces**, or `not probed` for any the interview did not ask about.
  Never infer one.
- **Personas represent roles, not demographic stereotypes**, and stay to one page; detail goes in
  the empathy map.
- **Archetypes come from evidence** and complement personas; the mapping between them is
  many-to-many. At most five behavioral dimensions: more dilutes focus.
- **Re-process incrementally**: never discard prior work unless a structural change has
  invalidated it. Log every version change in the model's evolution log.
- **Retire, never delete**: a job or persona that falls away is retired with a pointer, and its ID
  is never reused.

## Confidence tiers

| Tier | Evidence base |
|---|---|
| **Hypothetical** | No discovery: the brief, domain knowledge or designer intuition only. Every claim flagged for validation. |
| **Evidence-thin** | Cleaned inputs from one or more studies, but no `study-outcome.md` yet. A persona citing only a `study-objective.md` caps here. |
| **Evidence-grounded** | At least one concluded study with a `study-outcome.md`; ideally qualitative, quantitative and document synthesis. Cites the contributing `[[STU-NNN]]`. |
| **Validated** | Validation feedback from users incorporated: Design's research findings (`RF-NNN`, arriving as handoffs) or real usage data. A stakeholder's review is not user evidence and never raises a tier. |

A persona names its grounding studies in frontmatter (`study_evidence: [STU-NNN]`) and states its
tier, evidence base and gaps:

```markdown
## PER-03 — <Role Title> [[PER-03]]
**Confidence:** Evidence-grounded
**Evidence base:** [[STU-001]] (<study name>, concluded [DATE]) — 3 interviews + survey Q12–Q18; stakeholder map role R-02
**Study evidence:** STU-001 concluded — RQ1 answered, H1 confirmed, H2 partial
**Evidence gaps:** No direct observation; usage frequency inferred from survey, not analytics
**Last updated:** [DATE] (v3, incorporated [[STU-001]] outcome)
```

## Step 0: what evidence there is

1. **Value alignment.** If `research/value-framework.md` exists, each model traces to a vision
   element, driver or lever; question any that connects to no documented need and no lever. With
   no value framework yet, proceed and flag any model whose purpose is unclear.
2. Note which of these exist, all soft inputs under `research/`: `stakeholder-map.md` (who the
   users are), `design-brief.md`, each concluded `studies/STU-NNN_<slug>/study-outcome.md`, the
   qualitative and quantitative syntheses (rollup and per study), and any requirement-level
   stories. Build at the tier the evidence allows.
3. On a re-run, work the delta (Incremental updates, below).

## Step 1: identify distinct roles

From the stakeholder map and any stories, list each role that differs in goals, permissions,
frequency of use or domain expertise. Three to five personas is usually enough; more stop being
memorable.

## Step 2: personas

One file per primary role, at least two, at `user-models/personas/<role-name>.md`, from
`templates/persona.md`, with a `PER-NNN` in the heading. Where a persona appears in stories or
findings, cite them with their IDs (`DS-017 [[DS-017]]`, `RF-011 [[RF-011]]`).

## Step 3: empathy maps

One per primary persona at `user-models/empathy-maps/<role-name>-empathy.md`, from
`templates/empathy-map.md`.

## Step 4: the jobs register

`user-models/jtbd.md`, from `templates/jtbd.md`: an index table, then one block per job.

- **Statement:** "When [situation], I want to [motivation], so I can [outcome]." Name the situation
  concretely, not as a category: it is what makes the job causal. The persona field scopes the
  evidence and does not segment the job; with one persona in the project it carries no
  discriminating information at all.
- **Dimensions:** mark the ones a job does not carry with `—`. Definition routes each one:
  functional → task flow, process flow, stories; emotional → the journey stage's emotional arc,
  then story AC; social → constraints (`BR-NN`, non-functional AC).
- **Current solution and its cost** in money, time, risk or effort, including "nothing".
- **Four forces**, carried from the interview coding (`design-discovery/coding-interviews.md`), or
  `not probed`.
- **Frequency**, observed or reported and marked as such, and a confidence tier.

**The outcome rule.** A desired outcome states how the user would measure success, in a form that
survives any solution: `<direction> the <metric> <object of control> <contextual clarifier>`.

- ✅ "Minimise the time it takes to confirm a deposit has arrived."
- ✅ "Minimise the monetary cost of confirming continued key control."
- ❌ "Show arrival as a state badge." (a solution)
- ❌ "Detect, don't ask." (a design principle)

Anything that cannot be stated as measurable is a design idea: route it to a value lever or a
`GP-NN` principle, never into this register.

**Prioritising without a survey.** Ranking importance against satisfaction needs a sample, so do
not compute an opportunity score from a handful of interviews. Record frequency, the cost of the
current solution and the confidence tier, and let Definition weigh them.

## Step 5: behavioral dimensions

From the discovery synthesis, find two to five opposing tensions whose poles call for different
designs, such as "Physical environment ↔ Platform" or "Information gap ↔ Process friction". For
each: the poles, the evidence, and what changes at each pole. Drop any dimension whose poles lead to
the same design response; if more than five survive, keep those with the most design impact. Write
`user-models/behavioral-dimensions.md` from `templates/behavioral-dimensions.md`.

## Step 6: behavioral archetypes

Plot participants and evidence clusters onto the dimension space and name only the clusters
evidence backs, such as "The Wayfinder" (navigates by situational awareness) or "The Synthesiser"
(draws meaning from fragmented signals): up to four from two dimensions, up to eight from three. Each gets a description,
coordinates, the participants behind it, persona cross-references and design implications. Write
`user-models/behavioral-archetypes.md` from `templates/behavioral-archetypes.md`.

## Step 7: edge cases

Users who fit no primary persona: someone holding several roles, new and power users of one role,
users with accessibility needs, unusual contexts (field work, an emergency), and participants
between clusters or whose archetype shifts by context. Add them at the end of `jtbd.md` or as
lightweight persona files: they often reveal the most important constraints.

## Incremental updates

On a re-run, never rebuild from scratch unless a structural change has invalidated the models:

1. Compare the current upstream versions with each model's `evidence:` header.
2. Extract signals from the changed artefacts only.
3. Revise the affected personas, empathy maps and jobs; leave the rest alone.
4. Promote a tier where new evidence supports it.
5. Re-check the dimensions: poles may shift, a dimension may appear, participants may move.
6. Add an evolution-log entry to each changed model (date, evidence, what changed). `jtbd.md` keeps
   one log for the whole register.
7. Re-stamp the provenance headers.

A challenge from Design (`--ref PER-NNN,RF-NNN`) is handled the same way: weigh the finding, revise
or record why not, and close the ticket.

*Done when* every primary role has a persona and an empathy map at an honest tier, every job has a
`JOB-NNN`, measurable outcomes and its forces or `not probed`, the dimensions and archetypes are
evidence-backed, and every changed model has an evolution-log entry.
