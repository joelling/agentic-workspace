---
name: design-process-flows
description: >
  Maps business-process logic — decision branches, business rules, system boundaries, and
  exception paths — as UI-agnostic swimlane diagrams plus a structured business-rules register and
  its twin, the exception register (EXC-NN). Sits between journey mapping (experiential) and story
  mapping + IA (structural); run it after journeys and user models exist, before stories and IA.
  Creates into product-context/requirements/process-flows/ and the canonical
  business-rules-register.md + exception-register.md. Triggers on: "process flows", "business
  logic", "decision tree", "branching logic", "business rules", "exception paths", "exception
  register", "non-happy-path", "error and recovery behaviour", "failure modes", "process mapping",
  "swimlane", "workflow diagram", "flow diagram", "logic layer", "rules register", "conditional
  logic", "system boundaries", or when complex conditional logic or exception behaviour must be
  captured before IA or interaction design begins.
---

# Process flows

> **Definition role · write-scope `product-context/requirements/**` only.** Surfaces constraints in
> the Definition phase, before any screen structure is committed.

## Purpose

Map how processes actually work. That means the decision branches, the business rules, the system
boundaries, and the exception paths that sit underneath the user experience.

This is the logic layer. It sits between user journeys, which are experiential, and information
architecture, which is structural.

## The mental model

A process flow is the **logical twin of a task flow**. It covers the same single activity, seen
from the delivery side rather than from the person's side.

Four layers, narrowing:

| Layer | Produced by | What it holds |
|---|---|---|
| **User journey** | `design-journeys` | the whole arc as experienced: emotion, touchpoints, pain |
| **Task flow** | `design-journeys` | one activity's happy path, plus pointers to where it forks or fails |
| **Process flow** | this mode | that activity's decision logic, rules, actor responsibilities, and the failure behaviour the task flow only pointed at |
| **Interaction model** | the Design role, later | how screens behave: states, transitions, errors |

The journey provides the happy-path spine, and the task flow names where that spine forks or fails.
Process flows add the logic on top. That logic covers parallel system actions, decision branches,
business-rule constraints, and the exception paths a journey map leaves invisible.

Each flow has three layers of its own:

1. **Actor lanes** name who performs each step.
2. **Decision nodes** carry the branching logic, with an explicit condition on each branch.
3. The **business-rules register** holds the rules governing each decision, with source
   traceability.

## Dependency check (warn if missing, ask before proceeding)

All inputs read-only under `product-context/`:

- [ ] `requirements/journeys/`: journey outputs exist (the happy-path spine)
- [ ] `research/user-models/jtbd.md`: a job's functional dimension scopes a flow. Its emotional
      and social dimensions route elsewhere, per 00-overview, *Routing a job*.
- [ ] `research/domain-glossary.md`: canonical terms for entities and states

## Workflow

### Step 0: alignment and staleness

1. **Value alignment.** If `research/value-framework.md` exists, verify each flow traces to a
   vision element, driver, or value lever. Flag any output whose purpose is unclear.
2. **Staleness.** Run `scripts/sync-status`. If journeys or user models changed since the last
   run, report the change class and ask: re-process the delta, or continue?

### Step 1: Identify flows

From the journeys and their task flows, identify distinct end-to-end processes.

Scope each flow to one activity serving one job's functional dimension. Declare that scope with
a `**Serves job:** JOB-NNN [[JOB-NNN]]` line. One job may need several flows. One flow never spans
two jobs.

Name flows `[Actor] [verb]`, as in "User submits request" or "Admin reviews application". Present
the confirmed list before mapping.

### Step 2: Map each flow

Produce one file per flow at `product-context/requirements/process-flows/<flow-slug>.md`, with the
provenance header first, containing:

- **2a: Serves job.** A `**Serves job:** JOB-NNN [[JOB-NNN]]` line sits directly under the
  provenance header. It is the `serves-job` edge that `graph-compile` indexes and the coverage gate
  resolves against.
- **2b: Happy path.** Trace the linear happy-path steps from the journey's task flow. Keep steps
  UI/tech-agnostic.
- **2c: Actor lanes.** Assign each step to User | System | External | Admin/Operator. Steps in
  the System, External, and Admin lanes are invisible to the user, and must still be designed for.
  They generate states, delays, and failure modes.
- **2d: Decision nodes.** For every branch, write the decision question, which is either yes/no or
  enumerated. List **all** branches, and name the condition for each in one line. Do not collapse or
  simplify the branch set: every branch in the real process must be mapped, including the ones
  nobody wants to talk about. That completeness rule governs coverage; it is no licence for prose.
- **2e: Exception paths.** For every decision node, map every non-happy-path branch. Exception
  paths reveal missing screens, states, error/recovery flows, and scope decisions downstream.
- **2f: Mermaid swimlane** (see Diagram format).

### Step 3: Business-rules register (canonical, SSOT)

Append every decision node's rules to the single canonical register at
`product-context/requirements/process-flows/business-rules-register.md`, provenance header first.
This file is the source of truth for business rules across the whole `requirements/` view.
Stories and IA cite it by ID, and nothing copies its text.

```markdown
### BR-14 — <rule name>
BR-14 [[BR-14]] · Flow: <flow> · Step: <step>
- **Condition:** <logic statement, in domain-glossary terms>
- **Outcome:** <what happens when the condition is met>
- **Source:** <stakeholder | document | regulatory requirement | technical constraint>
- **Cited by:** DS-017 [[DS-017]]
```

Rules without a Source are flagged as assumptions and must be validated before IA begins.

### Step 3b: Exception register (canonical, SSOT, twin of the rules register)

The business-rules register says what happens on a *decision*. The **exception register** says what
happens when a step fails, is refused, or cannot complete. That is the non-happy-path behaviour
Step 2e surfaced.

It is one flat, foreign-keyed register, held to the same discipline as the rules register, at
`product-context/requirements/process-flows/exception-register.md`, provenance header first. One
row per exception:

| Column | Contents |
|---|---|
| **Exception** | stable `EXC-NN` |
| **Flow · node** | the flow + decision node that raises it |
| **Trigger** | the condition (domain-glossary terms) |
| **Kind** | `business` \| `security` \| `integration` (an `[INT-NN]` fails) \| `system` |
| **User-visible outcome → AC** | the outcome the user sees → a story AC `[EXC-NN]` |
| **Recovery / mechanics** | retry, idempotency, locks: stay here, never in the story |
| **Governs / raised-by** | the flow node and/or `[INT-NN]` |
| **Renders-on** | `SCR-NNN`, or a `gap:screen` flag |
| **Cited by** | the stories (`DS-NNN`) owning the outcome |
| **Status** | `handled` \| `gap:screen` \| `gap:spec` |

**Cardinality rule.** This is the rule that keeps the story spine independent of technology. An
exception's user-visible outcome becomes a story acceptance criterion, foreign-keyed
`[EXC-NN]` and written `when <exception> → <outcome> [EXC-NN]`. Its
mechanics stay in the register.

An integration is a *dependency edge*, and a data-flow is an *entity reference*. Those two are
never AC. Only an exception lands as AC.

**Open items.** An open item is an exception whose handling is not yet specified. An exception with
`gap:spec` handling is logged as an open item `OH-N`, and
routed to the SSOT that must resolve it: an `architecture/<concern>.md §`, `design-content`,
`design-interaction`, and so on. Give each
one a recommended default. Flag the gap rather than inventing an answer.

`EXC-NN` IDs are stable. They are retired in place and never reused, the same as `BR-NN`.

A per-flow vertical is one job carried all the way through: process flows, then stories, then
information architecture. Per-flow verticals extend the one shared register, and never fork it.

### Step 4: Flow index

Create `product-context/requirements/process-flows/index.md`, provenance header first. List every
flow with a brief description, its primary actor, its JTBD reference, and its rule count.

### Step 5: Validate upstream coverage

Cross-reference before closing out:

- Is every journey pain point addressable within the process logic?
- Does every `JOB-NNN` with a functional dimension have ≥ 1 flow declaring `Serves job:`?
  Emotional- and social-only jobs are covered by the journey arc and by constraints, never by an
  invented flow.
- Is every entity and state name present in the domain glossary?
- Are the exception paths requiring user action flagged for IA?

Flag gaps and route them back to the upstream mode. Do not resolve them here.

### Step 6: close out

1. Stamp or refresh provenance headers on every changed file.
2. Run `scripts/sync-traceability` to check chain integrity, then report downstream staleness in
   stories and IA.
3. Apply the ClawVault `[[wikilink]]` overlay to every `BR-NN` and every `EXC-NN`.
   `scripts/clawvault-index` indexes the new edges.
4. Confirm every changed `BR` or `EXC` row that a spec or a composed frame already uses has an
   `action` handoff to Design citing the stale `SPEC` or `SCR` (see Cross-role handoffs).

## Cross-role handoffs

**Definition → Design (`action`).** File an `action` handoff to Design when you change a `BR-NN` or `EXC-NN` row that
Design has already built on. Design has built on a row when a spec cites it (`grep -rl '<ID>' product-context/specs/` finds one), or the row's `Renders-on` screen has `figma-readiness` past `not-started`.

A change is one that alters meaning: a changed condition, outcome, trigger or user-visible outcome, or a retirement. A wording fix or a wikilink overlay
is not.

File it as you make the change: `scripts/handoff file --to design --ref <stale SPEC or SCR>,<changed ID> --what "<what changed; what it makes wrong>"`.
The stale `SPEC-<area>-<n>` or `SCR-NNN` is what tells Design where to look.

Do not file for a new row that no spec or frame uses yet. The graph and the readiness gate surface it
to Design unprompted. This is the base deciding rule in `harnesses/base/process/01-handoff.md`: file
when the other role's existing work becomes wrong, and not when the graph would surface the change
anyway.

**The receiving side.** Design files an `action` handoff when a spec or a composed screen needs
a rule or exception the registers lack, and states the interim design choice it made. Author the missing row,
confirm or overturn that choice in the row, then run `scripts/handoff close <id> --resolved-by <new ID>`.

## Diagram format

```mermaid
flowchart TD
    subgraph User
        A[Action step] --> B{Decision question?}
        B -->|Condition A| C[Next step — happy path]
        B -->|Condition B| D[Exception path step]
    end
    subgraph System
        C --> E[Automated system action]
        D --> F[System error handling]
    end
    subgraph External
        E --> G[Third-party service call]
    end
```

## Routing gate (where each output lands)

| Output | Create-path (inside Definition write-scope) |
|---|---|
| Per-flow diagram + narrative (the diagram is the artifact; the narrative carries only what the notation cannot: the reason behind each branch condition and the exception behaviour, one line per branch, never re-describing a drawn step) | `requirements/process-flows/<flow-slug>.md` |
| Business-rules register (single canonical file) | `requirements/process-flows/business-rules-register.md` |
| Exception register (single canonical file — `EXC-NN`) | `requirements/process-flows/exception-register.md` |
| Flow index | `requirements/process-flows/index.md` |

Create parent dirs on first write. Never write outside `product-context/requirements/`.

## Acceptance-criteria enrichment (downstream, no BRD)

There is no generated BRD spreadsheet in this workspace. The aggregated, UI-agnostic
requirements view lives natively in `product-context/requirements/`. The story files, this register,
the exception register, and the IA files together are the SSOT.

So instead of enriching a spreadsheet, the `design-stories` mode enriches the acceptance
criteria in place:

- For each story affected by a business rule, it appends one AC bullet of the form
  `<condition> → <outcome> [BR-NN] [[BR-NN]]`.
- For each user-visible exception, it appends
  `when <exception> → <outcome> [EXC-NN] [[EXC-NN]]`.

Both are **foreign keys, not copies**. The rule text lives only in this register, and the exception
mechanics only in the exception register. Record in each register's `Cited by:` line which stories
reference each entry, so the link is walkable in both directions.

## Output checklist

- [ ] `requirements/process-flows/index.md`: flow inventory with JTBD references
- [ ] One `requirements/process-flows/<flow-slug>.md` per flow, each with:
  - [ ] Mermaid flowchart with actor swimlanes
  - [ ] All decision nodes with explicit branch conditions
  - [ ] Exception paths at the same fidelity as the happy path
- [ ] `requirements/process-flows/business-rules-register.md`: all rules, each carrying BR-NN,
      condition, outcome, source, and cited-by
  - [ ] assumptions, meaning rules with no source, flagged
- [ ] `requirements/process-flows/exception-register.md`: every non-happy-path behaviour, one
      EXC-NN row each, carrying trigger, kind, user-visible-outcome→AC, mechanics, raised-by,
      renders-on, cited-by, and status
  - [ ] `gap:spec` items logged as `OH-N` and routed to an SSOT
- [ ] Upstream validation complete, gaps flagged
- [ ] Provenance headers and ClawVault overlay applied

## Rules

- **A change to a `BR` or `EXC` row Design has built on is an `action` handoff to Design.** Cite the
  stale `SPEC` or `SCR`. A new row that nothing uses yet needs no handoff.
- **UI- and tech-agnostic.** No button names, no screen names, and no implementation patterns.
- **Every decision node is exhaustive.** All branches are documented. An undocumented branch is a
  design gap, not a scope decision.
- **Business rules have sources.** Every rule traces to a stakeholder input, a document, or a known
  constraint. Sourceless rules are assumptions, flagged for validation.
- **One flow per functional job dimension.** A flow serves exactly one job, declared with
  `**Serves job:**`. If a flow spans two jobs, split it. One job may need several flows.
  Emotional- and social-only jobs get no flow.
- **Domain-glossary terms only.** Use canonical terms for all entities and states. Introduce no new
  terminology without a glossary update, which is a gap to hand back to Discovery.
- **Exception paths are first-class.** Diagram them, and register their behaviour in the exception
  register (`EXC-NN`) at happy-path fidelity.
- **The exception register is the rules register's twin.** Four mappings follow from that:
  - Non-happy-path behaviour becomes an `EXC-NN` row.
  - A user-visible outcome becomes a story AC `[EXC-NN]`.
  - Mechanics stay in the register.
  - Unspecified handling becomes an `OH-N` open item, routed to its SSOT with a recommended
    default.

  Per-flow verticals extend the one shared register, never fork it.
- **BR-NN / EXC-NN IDs are stable.** Once assigned, an ID is permanent.
  - On a split, retire the original with a note pointing to its successors.
  - On a merge, keep the surviving ID and note the retired one.

  Stories, the IA notifications catalog, and `scripts/sync-traceability` depend on stable rule and
  exception IDs.
- **Retire, don't delete.** A superseded rule or exception is marked retired in place. Its heading
  keeps the ID and carries a `[retired — see BR-NN]` or `[retired — see EXC-NN]` note. Its ID is
  never reused.
- **Traceability chain.** This register and these flows are requirements that Design's
  `SPEC-<area>-<n>` specs cite. Keep the research → requirement → spec chain walkable.

## Coupling note

Process flows and the business-rules register are tightly coupled artefacts, consumed together
downstream. They stay one mode. Only consider splitting them if designers routinely revise rules
without re-mapping flows, which is the test for independent re-invocation. The split and merge
criteria are in the base/Design skill-architecture reference.
