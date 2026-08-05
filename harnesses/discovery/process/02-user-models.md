# User Models

> **Discovery role** · Mode: `design-user-models` · Method SSOT for this chapter.
> Writes only under `product-context/research/user-models/`. Change this chapter through the
> `workflow-update` skill, which propagates to the SKILL.md.

## Why this matters

Personas, empathy maps, and jobs-to-be-done transform abstract "user roles" into concrete people
with goals, frustrations, and contexts. Without them, designers optimise for an imaginary average
user who doesn't exist. Every design decision should be answerable with: "This serves [persona]'s
need to [goal] in the context of [situation]."

User models are **living artefacts** — they start as hypotheses and evolve as evidence accumulates.
A persona built from a project brief alone is still useful; it just carries lower confidence than one
grounded in three interviews and survey data. The goal is progressive refinement, not
perfection-at-first-pass.

## The mental model

You are building empathy artefacts. The goal is to internalise who each user is deeply enough that
when you are designing an interaction later, you instinctively know: "this persona would find this
confusing because they are under time pressure and multitasking."

Think in four layers:

- **Persona** = who they are (demographics, goals, frustrations, context of use).
- **Empathy map** = what they think, feel, say, and do (internal experience).
- **JTBD** = what they're trying to accomplish — one job at a time, each carrying functional, emotional, and social **dimensions**.
- **Behavioral archetype** = how they behave under constraint (cross-role clusters derived from tension dimensions).

And one meta-layer:

- **Confidence** = how much evidence supports each model (see tiers below) — applies to behavioral archetypes too.

## Inputs

All under `product-context/research/`:

- `stakeholder-map.md` — identifies who needs personas.
- `qualitative-synthesis.md` — **project-wide rollup** evidence base (pain signals, goals, mental models across all concluded studies).
- `quantitative-synthesis.md` — project-wide rollup of behavioral patterns and metrics.
- `design-brief.md` — provides problem context.
- `studies/STU-NNN_<slug>/study-outcome.md` — **bounded research outcomes** per concluded study (RQ verdicts, hypothesis verdicts, gaps). **Required for `evidence-grounded` confidence** — a persona grounded in inputs from no concluded study stays at `evidence-thin`.
- `studies/STU-NNN_<slug>/qualitative-synthesis.md` — study-scoped evidence; cite per study when persona evidence comes from a specific bounded effort.
- Requirement-level user stories, if any exist — ground personas in documented needs, not imagination.

Not all inputs may be available. See **Progressive confidence model** for how to proceed at each
evidence level.

## Upstream sync

**On entry:** before starting, compare the `evidence:` headers on existing user-model files against
the current versions of the discovery artefacts they cite (run `scripts/sync-status` for the
staleness sweep). If upstream has changed, classify the severity and ask whether to re-process:

- **Additive** — new artefacts exist upstream that weren't consumed (e.g. a new interview cleaned).
- **Corrective** — existing upstream artefacts were revised (e.g. a pain signal updated).
- **Structural** — upstream fundamentals shifted (e.g. a new user role discovered, the problem reframed).

If re-processing, follow the **incremental update process** (process the delta, not a full rebuild).

**On completion:** re-stamp the `evidence:` provenance header on every changed file and report which
downstream consumers are now potentially stale (the Definition role's journeys and stories; the
Design role's content, visual, and canvas briefs).

## Progressive confidence model

User models carry an explicit confidence tier based on the evidence behind them. Confidence
determines how much weight downstream modes place on the model and how aggressively it is revised
when new evidence arrives.

| Tier | Evidence base | How the model is built |
|---|---|---|
| **Hypothetical** | No discovery artefacts — only project brief, domain knowledge, or designer intuition | Clearly labelled as assumed. Every claim flagged for validation. A starting hypothesis, not a fact. |
| **Evidence-thin** | Partial discovery (raw inputs cleaned but no study concluded; cleaned inputs from a study still `active`) | Built on available evidence, gaps noted per persona. Useful for direction, not final decisions. A persona referencing only `study-objective.md` caps here. |
| **Evidence-grounded** | At least one concluded study with `study-outcome.md`. Ideally full synthesis (qual + quant + docs) across one or more concluded studies. | Grounded in cross-referenced data with closed-loop evidence. Goals, frustrations, behaviors triangulated. Persona cites contributing `[[STU-NNN]]`. |
| **Validated** | Post-validation feedback incorporated (usability testing via the Design role's `design-research` Phase B, stakeholder review, or real usage data) | Updated after real-world validation. Highest confidence — but still revisable. |

Each persona, empathy map, and **job** carries its tier and evidence trace. Personas and archetypes
carry their own evolution log; `jtbd.md` carries one for the whole register. Example:

```markdown
## PER-03 — <Role Title> [[PER-03]]
**Confidence:** Evidence-grounded
**Evidence base:** [[STU-001]] (<study name>, concluded [DATE]) — 3 interviews + survey Q12–Q18; stakeholder map role R-02
**Study evidence:** STU-001 concluded — RQ1 answered, H1 confirmed, H2 partial
**Evidence gaps:** No direct observation data; usage frequency inferred from survey, not analytics
**Last updated:** [DATE] (v3, incorporated [[STU-001]] outcome)
```

Persona frontmatter gains a `study_evidence:` list naming the concluded studies that ground it:

```yaml
evidence:
  - product-context/research/studies/STU-001_<slug>/study-outcome.md@v1
  - product-context/research/studies/STU-001_<slug>/qualitative-synthesis.md@v3
study_evidence: [STU-001]
```

## Process

**0. Check upstream sync.** Run the entry check above. On a first run (no prior outputs), note which
discovery artefacts are available and which are absent; proceed at the appropriate confidence tier.

**1. Identify distinct user roles.** A role is distinct if it differs in goals, permissions, usage
frequency, or domain expertise. Don't over-segment — 3–5 personas is usually enough; more and they
stop being memorable.

**2. Build personas.** For each primary role, document demographics, goals (primary→tertiary),
frustrations (slows them down / causes errors / requires workarounds), context of use (environment,
time pressure, multitasking, data sensitivity), key behaviors, and a representative quote. Include
the confidence tier and evidence trace. Persona heading carries a `PER-NNN` stable ID. Write to
`personas/[role-name].md`.

**3. Create empathy maps.** For each primary persona, map what they think, feel, say, and do — the
emotional dimension personas alone miss. Write to `empathy-maps/[role-name]-empathy.md`.

**4. Build the jobs register.** **One entry per job — functional, emotional and social are
*dimensions of the same job*, not three separate job lists.** Someone confirming a deposit arrived is
making functional progress *and* wanting to feel a thesis is working; splitting that across two
tables manufactures two jobs and orphans the feeling from the task it belongs to. A job may carry
one, two, or all three dimensions — mark the ones it does not carry.

Statement format: "When [situation], I want to [motivation], so I can [outcome]." The **situation**
clause is what makes a job causal — name it concretely, not as a category.

**Every job carries a stable `JOB-NNN` ID**, plain FK plus `[[JOB-NNN]]` wikilink on the same line.
Definition routes each job by dimension and declares coverage against these IDs — a job without an
ID cannot be consumed downstream. IDs are permanent and never reused (retire, don't delete). Every
job also carries a **confidence tier**, on the same scale as personas. Write to `jtbd.md`.

#### The outcome rule

A desired outcome states how the user would *measure* success, in a form that survives any solution:
`<direction of improvement> the <metric> <object of control> <contextual clarifier>`.

- ✅ "Minimise the time it takes to confirm a deposit has arrived."
- ✅ "Minimise the monetary cost of confirming continued key control."
- ❌ "Show arrival as a state badge." — a solution.
- ❌ "Detect, don't ask." — a design principle.

If it cannot be stated as something measurable, it is not an outcome — it is a design idea, and it
belongs downstream (a value lever, a `GP-NN` principle), never in a research artefact. Solution
leakage here is expensive: Definition inherits it as evidence and never re-examines it.

#### Prioritisation without a survey

Outcome-Driven Innovation ranks outcomes by importance against satisfaction, which needs a sample.
**Do not fabricate an opportunity score from a handful of interviews.** Record instead what
qualitative evidence genuinely supports, and let Definition weigh it:

- **Frequency** — how often the situation arises (observed, or reported and marked as such).
- **Cost of the current solution** — the money, time, risk, or effort the workaround actually costs.
- **Confidence tier** — the same scale as personas.

A job that recurs weekly and costs real money today outranks one mentioned once, and both facts are
defensible at any sample size.

#### Forces decide adoption; outcomes only decide value

Each job also carries the **four forces** coded during discovery — `push + pull > anxiety + habit`
([01-discovery](01-discovery.md), *Coding an interview*). Outcomes say what a good solution would
achieve; forces say whether the person would actually switch to it. A product replacing something
that already works is decided by **anxiety and habit**, which oppose progress and therefore never
arrive as feature requests.

Where the interview did not probe a force, record `not probed`. **Never infer a force from a
transcript that did not ask** — forces are collected, not derived, and a fabricated anxiety is worse
than a recorded gap because nothing downstream will question it.

**5. Map behavioral dimensions.** From discovery synthesis, identify 2–5 sets of opposing tensions
that produce different design implications at each pole. For each: the two poles, evidence from
discovery, and why the tension matters. Discard any dimension where both poles lead to the same
design response; cap at 5. Write to `behavioral-dimensions.md`.

**6. Derive behavioral archetypes.** Plot participants / evidence clusters onto the dimension space.
Name the clusters that emerge — e.g. "The Wayfinder" (navigates by situational awareness), "The
Synthesiser" (draws meaning from fragmented signals). Each archetype gets a name, a one-line
description, dimension coordinates, persona cross-references (many-to-many), and design implications.
Only name clusters backed by evidence. 2 dimensions → up to 4 archetypes; 3 → up to 8. Write to
`behavioral-archetypes.md`.

**7. Document edge cases.** Multiple roles at once; new vs. power users; accessibility needs; unusual
contexts (field, emergency); participants between clusters or whose archetype shifts by context.
These often reveal the most important design constraints. Add as a section at the bottom of `jtbd.md`
or as separate lightweight persona files.

**8. Re-stamp provenance.** Bump the `evidence:` header on all produced/updated files; report stale
downstream consumers.

## Incremental update process

When re-invoked after upstream changes, do **not** rebuild from scratch:

1. **Detect delta** — compare current upstream versions to the `evidence:` headers.
2. **Process the delta** — extract new signals from changed artefacts only; note which models are affected.
3. **Revise affected models** — update impacted personas, empathy maps, and JTBDs; leave the rest unchanged.
4. **Promote confidence** — if new evidence strengthens a model, promote its tier.
5. **Re-evaluate dimensions** — new data may shift poles, add dimensions, or redistribute participants across archetypes; update mappings.
6. **Log the evolution** — add a revision entry to each updated model's evolution log.
7. **Re-stamp provenance** — bump version headers on changed outputs.

## Model evolution tracking

Each persona file includes an evolution log:

```markdown
### Evolution log
- v1 ([DATE]): Created from project brief. Hypothetical.
- v2 ([DATE]): Grounded with interviews I-01, I-03. Discovered time pressure is the primary frustration (was assumed to be data complexity). Promoted to evidence-thin.
- v3 ([DATE]): Incorporated I-07 + survey data. Confirmed time pressure. Added multitasking context from survey Q14. Promoted to evidence-grounded.
```

The log serves two purposes: **traceability** (any downstream decision can trace back to when and
why a persona changed) and **learning** (reveals which assumptions were wrong, calibrating intuition).

## Outputs

| File (under `product-context/research/user-models/`) | What it contains |
|------|-----------------|
| `personas/[role-name].md` | One per primary user role (minimum 2), with `PER-NNN`, confidence tier, evidence trace, and evolution log |
| `empathy-maps/[role-name]-empathy.md` | One per primary persona |
| `jtbd.md` | Jobs register — one `JOB-NNN` entry per job (dimensions, current solution + its cost, four forces, measurable desired outcomes, frequency, confidence tier) + edge cases |
| `behavioral-dimensions.md` | 2–5 tension axes with poles, evidence, and design relevance per dimension |
| `behavioral-archetypes.md` | Named archetypes with dimension coordinates, participant mapping, persona cross-reference, and design implications |

### Provenance header

Every output file carries the workspace provenance header as its first line:

```text
<!-- artifact: product-context/research/user-models/personas/reviewer.md | mode: design-user-models | updated: 2026-07-01 | evidence: stakeholder-map.md@v2, qualitative-synthesis.md@v3 -->
```

## ClawVault graph overlay

Persona files emit stable IDs (`PER-NNN`) and reference stories (`DS-NNN`) and research findings
(`RF-NNN`); `jtbd.md` emits jobs (`JOB-NNN`), the FK Definition's coverage gate resolves against.
Per the workspace overlay convention, every stable-ID reference appears in both plain and
`[[wikilink]]` form on the same line — the plain ID is the foreign-key for scripts; the wikilink is
the traversable graph edge:

- Persona ID in the heading: `## PER-03 — <Role Title> [[PER-03]]`.
- In prose and "Where they appear" tables: `DS-017 [[DS-017]]`, `RF-011 [[RF-011]]`.
- In evidence bullets: `- Grounded in RF-011 [[RF-011]]`.

`design-query` Phase A (base) builds the per-entity persona view on the ClawVault graph via
`scripts/clawvault-index`; source persona files never write a separate wiki tree — the artefacts
*are* the graph nodes (no parallel wiki, no separate reverse-index file).

## Rules

- **Write-scope: `product-context/research/user-models/` only.** Personas are research artefacts, not requirements or specs.
- Personas must be **grounded in available evidence**, not invented. Every goal and frustration traces to a documented source; when evidence is absent, label the claim hypothetical.
- Avoid stereotyping. Personas represent role archetypes, not demographic stereotypes.
- JTBD statements use the format "When [situation], I want to [motivation], so I can [outcome]."
- **One entry per job.** Functional, emotional and social are *dimensions of one job*, never three
  parallel job lists — splitting them manufactures duplicates and orphans a feeling from its task.
- **Desired outcomes are measurable and solution-free.** A statement naming a mechanism, a screen,
  or a principle is a design idea in a research artefact — route it to a value lever or a `GP-NN`.
- **Never fabricate an opportunity score.** Importance against satisfaction needs a sample; record
  frequency, cost of the current solution, and confidence tier instead.
- **Every job carries a `JOB-NNN` stable ID** — permanent, never reused. Definition's coverage gate
  is declared against these IDs; an un-IDed job is invisible to the graph and to every gate.
- **Every job carries a confidence tier**, on the same scale as personas.
- **Every job carries its four forces** (push · pull · anxiety · habit), or `not probed`. Never infer
  a force from an interview that did not probe it.
- Keep personas concise — one page each. Detail goes into empathy maps.
- Every persona carries a confidence tier. Do not present hypothetical models as grounded.
- Re-process **incrementally** — don't discard prior work unless structurally invalidated.
- The **evolution log is mandatory** — every version change recorded with date, evidence source, and what changed.
- Behavioral archetypes are **evidence-derived**, not invented. Each dimension must produce different design implications at each pole.
- Archetypes **complement** personas, not replace them. Personas = roles; archetypes = cross-role behavioral patterns.
- Cap behavioral dimensions at 5. If more emerge, prioritise by design impact.
- Do not force 1:1 mapping between archetypes and personas — the relationship is many-to-many.

## Feeds into

- **Definition role** — journeys are persona-specific; stories reference personas; archetype tensions inform process-flow priorities. **Jobs route by dimension:** *functional* → task flow → process flow → stories; *emotional* → the journey stage's emotional arc, then story AC; *social* → constraints (`BR-NN`, non-functional AC). A job's emotional dimension reaches requirements **only** through the journey, so an emotional job with no journey stage is dropped silently — see `harnesses/definition/process/00-overview.md`, *Routing a job*.
- **Design role** — content adapts to audience expertise; archetype tensions inform interaction state priorities and error strategy; each canvas brief (spec-shaped, `SPEC-<area>-<n>`) names its primary persona and serving archetype(s); validation scenario scripts cover archetype-specific paths.
- **`design-lint`** (base) — checks each persona's confidence tier against its cited evidence (a persona claiming `evidence-grounded` must cite ≥1 concluded study).
