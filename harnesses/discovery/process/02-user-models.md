# User models

> **Discovery role** | Skill: [`design-user-models`](../skills/design-user-models/SKILL.md) | Write-scope: `product-context/research/user-models/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps all Discovery modes share live in the
role brain, [`CLAUDE.md`](../CLAUDE.md), which every Discovery session loads.

## Why this matters

Personas, empathy maps and jobs-to-be-done turn abstract "user roles" into concrete people with
goals, frustrations and contexts. Without them, designers optimise for an imaginary average user who
does not exist. Every design decision should be answerable with: "This serves [persona]'s need to
[goal] in the context of [situation]."

User models are **living artefacts**. A persona built from a project brief alone is still useful;
it just carries lower confidence than one grounded in three interviews and survey data. The goal is
progressive refinement, not perfection at the first pass.

## The mental model

You are building empathy artefacts: internalising who each user is deeply enough that, when you
design an interaction later, you know "this persona would find this confusing because they are under
time pressure and multitasking."

Each layer answers a different question, and none can stand in for another. A persona says who; an
empathy map, what they think and feel; a job, what they are trying to accomplish; a behavioral
archetype, how they behave under constraint, across roles.

## Why confidence tiers

Confidence decides how much weight downstream modes place on a model and how readily it is revised.
Without an explicit tier, a persona invented from a brief reads exactly like one grounded in a
concluded study, and every decision built on it inherits a certainty it never had. The line between
`evidence-thin` and `evidence-grounded` is a concluded study because only an outcome has closed the
loop on what the evidence means; cleaned inputs from an active study have not.

Elicitation can never raise a tier. A stakeholder's description of a user is an opinion about that
user, and treating it as evidence is the quiet failure the routing gate's split rule exists to
prevent.

## Why one entry per job

Someone confirming a deposit arrived is making functional progress and also wanting to feel their
decision is working. Splitting that across a functional table and an emotional table manufactures
two jobs and orphans the feeling from the task it belongs to. So functional, emotional and social
are dimensions of one entry, and Definition routes each dimension on its own path. An emotional
dimension reaches requirements only through a journey stage, so an emotional job with no journey
stage is dropped silently; that is why the routing is spelled out.

Every job carries a stable `JOB-NNN` because Definition declares coverage against these IDs. A job
without an ID is invisible to the graph and to every gate.

## Why outcomes are measurable and solution-free

A desired outcome states how the user would measure success in a form that survives any solution.
"Show arrival as a state badge" is a solution and "detect, don't ask" is a principle; recorded as
outcomes, they arrive in Definition as evidence and are never re-examined. Solution leakage here is
expensive precisely because it looks like research.

## Why no opportunity score

Outcome-Driven Innovation ranks outcomes by importance against satisfaction, which needs a survey
sample. A score computed from a handful of interviews is false precision. Frequency, the cost of the
current solution and the confidence tier are defensible at any sample size: a job that recurs weekly
and costs real money today outranks one mentioned once.

## Why forces sit beside outcomes

Outcomes say what a good solution would achieve; the four forces say whether the person would
actually switch to it. A product replacing something that already works is decided by anxiety and
habit, which never arrive as feature requests. Forces are collected during discovery coding and
carried across, never derived here, because a fabricated force is one nothing downstream will
question.

## Why archetypes as well as personas

Personas are roles. Two people in one role can behave very differently under the same constraint,
and two roles can behave alike. Archetypes capture those cross-role patterns from tension
dimensions whose poles call for different designs; a dimension where both poles lead to the same
design teaches nothing and is dropped. The mapping to personas is many-to-many, so neither replaces
the other.

## Why incremental updates and an evolution log

Rebuilding from scratch on every new study discards what was learned about which assumptions were
wrong. Processing only the delta keeps the work proportional, and the evolution log records when and
why each model changed. That gives traceability, since any downstream decision can find the version
it relied on, and learning, since the log shows which early guesses failed.

## Feeds into

- **Definition:** journeys are persona-specific, stories reference personas, and archetype tensions
  inform process-flow priorities. Jobs route by dimension: functional to task flow, process flow and
  stories; emotional to the journey stage's emotional arc; social to constraints (`BR-NN`,
  non-functional AC). See [`definition/process/00-overview.md`](../../definition/process/00-overview.md),
  *Routing a job*.
- **Design:** content adapts to audience expertise; archetype tensions inform interaction-state
  priorities and error strategy; each canvas brief (spec-shaped, with a `SPEC-<area>-<n>` ID) names
  its primary persona and serving archetypes;
  validation scenario scripts cover archetype-specific paths. Design's research findings come back as
  handoffs that can raise a model to `validated` or challenge it.
- **`design-lint`** (base) checks each persona's tier against its cited evidence.
