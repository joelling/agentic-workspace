# Discovery

> **Discovery role** | Skill: [`design-discovery`](../skills/design-discovery/SKILL.md) | Write-scope: `product-context/research/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps all Discovery modes share, the routing
gate among them, live in the role brain, [`CLAUDE.md`](../CLAUDE.md), which every Discovery session
loads.

## Why this matters

Every design decision downstream is shaped by how well the problem space is understood. Without
discovery, designers make assumptions about who the users are, what constraints exist, and what
success looks like. Those assumptions compound: a misunderstood constraint in discovery becomes a
broken interaction model in the Design role and a redesigned screen in Figma.

Discovery is not about generating solutions. It is about processing raw inputs into structured
research, so that everything downstream is built on evidence, not guesswork.

## The mental model

Think of yourself as a signal processor, not a journalist. Raw inputs arrive in many formats and
qualities: a call transcript, a handwritten interview note, a regulatory PDF, a survey CSV. The job
is not to read and summarise. It is to route the input to the right study, extract its signals,
synthesise per type within the study, then assemble project context across studies.

Three tiers, scoped by study:

1. **Per-input cleaning (Tier 1):** each raw file becomes one consistent artefact inside its study.
2. **Per-type synthesis (Tier 2):** cleaned inputs of one type aggregate into a study view, and a
   project rollup aggregates across studies.
3. **Cross-study assembly (Tier 3):** signals from every study combine into the project artefacts:
   stakeholder map, glossary, competitive analysis, value framework, design brief.

The same extraction applies whatever the format. A transcript and a handwritten note are processed
identically: the format is noise, and the signals are what matter.

## Why the study is the unit

Inputs do not arrive in isolation. Each interview, survey or document was collected to answer a
question. Synthesising without knowing that question is signal loss: nothing says which signals
matter, and nothing closes the loop at the end. So a study declares an objective at the start and
reports an outcome at the end, and every input belongs to one.

That is why even a fifteen-minute meeting note gets a study with at least a research question. The
light variant keeps the cost of that low, and the inbox holds a capture only until the next session
gives it a purpose.

Hypotheses stay inside their study because they are instruments, not findings. A pattern that
survives synthesis becomes a finding a persona cites, or a principle the Design role elevates;
registering hypotheses globally would turn guesses into apparent facts.

A study's lineage fields (`continues:`, `series:`) exist so a later wave can compare its verdicts
with an earlier one. A hypothesis that flips between waves is a longitudinal shift worth naming,
and it is invisible if each study stands alone.

## Why code episodes, not only themes

Themes answer what was discussed. A job needs what happened: a situation, a struggle, and something
the person hired to make progress. Coding straight to themes and deriving jobs afterwards produces
"jobs" that are really design principles, and the theme structure cannot tell the two apart, so
nothing downstream catches it.

The switch timeline and the four forces (push, pull, anxiety, habit) are coded because they decide
whether anyone adopts a new solution. Anxiety and habit oppose progress, so they never arrive as
feature requests, and they decide adoption more often than pull does. This is a collection change,
not a synthesis one: a force the interview never probed cannot be recovered later, and a fabricated
anxiety is worse than a recorded gap because nothing downstream will question it.

## Why the relevance filter

A client's documents are full of signal that is true but not a design input: sprint planning,
environment setup, a database choice. Captured indiscriminately, it buries the user's needs under
the vendor's process. The filter asks, in order, whether a signal advances a stated capability,
describes a documented user, or connects to a value lever, and keeps technical detail only when it
creates a constraint the end user will feel.

## Why rollups are derived and the outcome fans out

The project rollups are regenerated from per-study synthesis rather than edited, so there is one
place to change a finding and the rollup never drifts from its sources.

An outcome names the artefacts and roles it affects, but naming them is not reaching them: no other
role has a reason to open a study folder. So a concluded study files a handoff to each role it
constrains, carrying the **evidence ceiling** so an n=1 finding is not read as a population fact.
Handoffs are also how a study retracts. An outcome that overturns a hypothesis earlier work was
built on is the most important thing a study produces, and the roles that built on it will not
learn of it from a registry row.

A concluded study never retires: it is a record of what was learned at the time. The one exception
is a study that should never have existed, an input misfiled under the wrong mode, whose conclusions
are withdrawn as invalid rather than superseded by better evidence.

## Feeds into

- **[User models](02-user-models.md):** a concluded `study-outcome.md` is what lets a persona claim
  `evidence-grounded`; the synthesis grounds personas and jobs; the stakeholder map says who needs a
  persona.
- **Definition (`requirements/`):** the design brief, the value framework and concluded outcomes are
  the evidence a requirement traces back to.
- **Design:** `design-research` is the evaluative counterpart the routing gate separates discovery
  from; governance elevates recurring study signals to principles; the glossary is the terminology
  source of truth.
- **`design-query`** (base) surfaces every `STU-NNN` on the graph.
- **`design-lint`** (base) checks study hygiene: an objective for every study, an outcome for every
  concluded one, overdue studies, registry rows and lineage pointers.
