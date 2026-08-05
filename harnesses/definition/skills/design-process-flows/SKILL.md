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

# Process Flows — the business-logic layer

> **Definition role · write-scope `product-context/requirements/**` only.** Surfaces constraints in
> the Definition phase, before any screen structure is committed.

## Purpose

Map how processes actually work — the decision branches, business rules, system boundaries, and
exception paths that sit underneath the user experience. This is the logic layer between user
journeys (experiential) and information architecture (structural).

## The mental model

A process flow is the **logical twin of a task flow** — the same single activity, seen from the
delivery side rather than the person's. Four layers, narrowing:

- **User journey** (`design-journeys`) — the whole arc as experienced (emotion, touchpoints, pain)
- **Task flow** (`design-journeys`) — one activity's happy path, plus pointers to where it forks or fails
- **Process flow** (here) — that activity's decision logic, rules, actor responsibilities, and the
  failure behaviour the task flow only pointed at
- **Interaction model** (later, in Design) — how screens behave (states, transitions, errors)

The journey provides the happy-path spine and the task flow names where it forks or fails. Process
flows add the logic on top — parallel system actions, decision branches, business-rule constraints,
and the exception paths invisible in a journey map. Each flow has three layers: **actor lanes** (who performs each step), **decision
nodes** (branching logic with explicit conditions), and the **business-rules register** (the rules
governing each decision, with source traceability).

## Dependency check (warn if missing, ask before proceeding)

All inputs read-only under `product-context/`:

- [ ] `requirements/journeys/` — journey outputs exist (the happy-path spine)
- [ ] `research/user-models/jtbd.md` — a job's **functional** dimension scopes a flow; emotional and
      social dimensions route elsewhere (00-overview, *Routing a job*)
- [ ] `research/domain-glossary.md` — canonical terms for entities and states

## Workflow

### Step 0 — alignment & staleness

1. **Value alignment.** If `research/value-framework.md` exists, verify each flow traces to a
   vision element, driver, or value lever. Flag any output whose purpose is unclear.
2. **Staleness.** Run `scripts/sync-status`. If journeys or user models changed since the last
   run, report the change class and ask: re-process the delta, or continue?

### Step 1 — Identify flows

From the journeys and their task flows, identify distinct end-to-end processes. Scope each flow to
**one activity serving one job's functional dimension**, declared with a
`**Serves job:** JOB-NNN [[JOB-NNN]]` line. One job may need several flows; one flow never spans two
jobs. Name flows `[Actor] [verb]` ("User submits request", "Admin reviews application"). Present the
confirmed list before mapping.

### Step 2 — Map each flow

Produce one file per flow at `product-context/requirements/process-flows/<flow-slug>.md` (provenance
header first), containing:

- **2a — Serves job.** A `**Serves job:** JOB-NNN [[JOB-NNN]]` line directly under the provenance
  header — the `serves-job` edge `graph-compile` indexes and the coverage gate resolves against.
- **2b — Happy path.** Trace the linear happy-path steps from the journey's task flow. Keep steps
  UI/tech-agnostic.
- **2c — Actor lanes.** Assign each step to **User | System | External | Admin/Operator**. Steps in
  the System / External / Admin lanes are invisible to the user but must be designed for — they
  generate states, delays, and failure modes.
- **2d — Decision nodes.** For every branch: write the decision question (yes/no or enumerated),
  list **all** branches, name the condition for each. Do not collapse or simplify — every branch in
  the real process must be mapped, including the ones nobody wants to talk about.
- **2e — Exception paths.** For every decision node, map every non-happy-path branch. Exception
  paths reveal missing screens, states, error/recovery flows, and scope decisions downstream.
- **2f — Mermaid swimlane** (see Diagram format).

### Step 3 — Business-rules register (canonical, SSOT)

Append every decision node's rules to the single canonical register at
`product-context/requirements/process-flows/business-rules-register.md` (provenance header first).
This file is the **source of truth** for business rules across the whole `requirements/` view —
stories and IA cite it by ID; nothing copies its text.

```markdown
### BR-14 — <rule name>
BR-14 [[BR-14]] · Flow: <flow> · Step: <step>
- **Condition:** <logic statement, in domain-glossary terms>
- **Outcome:** <what happens when the condition is met>
- **Source:** <stakeholder | document | regulatory requirement | technical constraint>
- **Cited by:** DS-017 [[DS-017]]
```

Rules **without a Source** are flagged as assumptions and must be validated before IA begins.

### Step 3b — Exception register (canonical, SSOT — twin of the rules register)

The business-rules register says what happens on a *decision*; the **exception register** says what
happens when a step **fails, is refused, or cannot complete** (the non-happy-path behaviour Step 2e
surfaced). One flat, foreign-keyed register — same discipline as the rules register — at
`product-context/requirements/process-flows/exception-register.md` (provenance header first), one
row per exception:

| Column | Contents |
|---|---|
| **Exception** | stable `EXC-NN` |
| **Flow · node** | the flow + decision node that raises it |
| **Trigger** | the condition (domain-glossary terms) |
| **Kind** | `business` \| `security` \| `integration` (an `[INT-NN]` fails) \| `system` |
| **User-visible outcome → AC** | the outcome the user sees → a story AC `[EXC-NN]` |
| **Recovery / mechanics** | retry, idempotency, locks — stay **here**, never in the story |
| **Governs / raised-by** | the flow node and/or `[INT-NN]` |
| **Renders-on** | `SCR-NNN`, or a `gap:screen` flag |
| **Cited by** | the stories (`DS-NNN`) owning the outcome |
| **Status** | `handled` \| `gap:screen` \| `gap:spec` |

**Cardinality rule (keeps the story spine tech-agnostic):** an exception's **user-visible outcome →
a story acceptance criterion** foreign-keyed `[EXC-NN]` (`when <exception> → <outcome> [EXC-NN]`);
its **mechanics stay in the register**. (An integration is a *dependency edge*, a data-flow an
*entity reference* — never AC; only an exception lands as AC.)

**Open items (`OH-N`):** an exception with `gap:spec` handling is logged as an open item `OH-N` and
**routed to the SSOT that must resolve it** (an `architecture/<concern>.md §`, `design-content`,
`design-interaction`, …) with a recommended default — flag, don't invent.

`EXC-NN` IDs are stable, retired in place, never reused (same as `BR-NN`). **Per-flow verticals
extend the one shared register**, never fork it.

### Step 4 — Flow index

Create `product-context/requirements/process-flows/index.md` (provenance header first) listing every
flow with: brief description, primary actor, JTBD reference, and rule count.

### Step 5 — Validate upstream coverage

Cross-reference before closing out:

- Every journey pain point addressable within the process logic?
- Every `JOB-NNN` with a functional dimension has ≥ 1 flow declaring `Serves job:`? (Emotional- and
  social-only jobs are covered by the journey arc and by constraints — never by an invented flow.)
- Every entity and state name present in the domain glossary?
- Exception paths requiring user action flagged for IA?

Flag gaps and route back to the upstream mode — **do not resolve them here**.

### Step 6 — close out

1. Stamp/refresh provenance headers on every changed file.
2. Run `scripts/sync-traceability` (chain integrity) and report downstream staleness (stories, IA).
3. Apply the ClawVault `[[wikilink]]` overlay to every `BR-NN`/`EXC-NN`; `scripts/clawvault-index`
   indexes the new edges.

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
| Per-flow diagram + narrative | `requirements/process-flows/<flow-slug>.md` |
| Business-rules register (single canonical file) | `requirements/process-flows/business-rules-register.md` |
| Exception register (single canonical file — `EXC-NN`) | `requirements/process-flows/exception-register.md` |
| Flow index | `requirements/process-flows/index.md` |

Create parent dirs on first write. Never write outside `product-context/requirements/`.

## Acceptance-criteria enrichment (downstream, no BRD)

There is **no generated BRD spreadsheet** in this workspace. The aggregated, UI-agnostic
requirements view lives natively in `product-context/requirements/`: the story files, this register,
the exception register, and the IA files together are the SSOT.

So instead of enriching a spreadsheet: for each story affected by a business rule, the
**`design-stories`** mode appends one AC bullet of the form `<condition> → <outcome> [BR-NN]
[[BR-NN]]`; for each user-visible exception it appends `when <exception> → <outcome> [EXC-NN]
[[EXC-NN]]`. Both are **foreign keys, not copies** — the rule text lives only in this register, the
exception mechanics only in the exception register. Record in each register's `Cited by:` line which
stories reference each entry, so the link is walkable in both directions.

## Output checklist

- [ ] `requirements/process-flows/index.md` — flow inventory with JTBD references
- [ ] One `requirements/process-flows/<flow-slug>.md` per flow, each with:
  - [ ] Mermaid flowchart with actor swimlanes
  - [ ] All decision nodes with explicit branch conditions
  - [ ] Exception paths at the same fidelity as the happy path
- [ ] `requirements/process-flows/business-rules-register.md` — all rules (BR-NN, condition,
      outcome, source, cited-by); assumptions (no source) flagged
- [ ] `requirements/process-flows/exception-register.md` — every non-happy-path behaviour (EXC-NN:
      trigger, kind, user-visible-outcome→AC, mechanics, raised-by, renders-on, cited-by, status);
      `gap:spec` items logged as `OH-N` routed to an SSOT
- [ ] Upstream validation complete, gaps flagged
- [ ] Provenance headers and ClawVault overlay applied

## Rules

- **UI- and tech-agnostic** — no button names, screen names, or implementation patterns. Describe
  what happens, not how a screen does it.
- **Every decision node is exhaustive** — all branches documented. An undocumented branch is a
  design gap, not a scope decision.
- **Business rules have sources** — every rule traces to a stakeholder input, document, or known
  constraint. Sourceless rules are assumptions, flagged for validation.
- **One flow per functional job dimension** — a flow serves exactly one job, declared with
  `**Serves job:**`; if it spans two, split it. One job may need several flows. Emotional- and
  social-only jobs get no flow.
- **Domain-glossary terms only** — canonical terms for all entities and states; no new terminology
  without a glossary update (a gap to hand back to Discovery).
- **Exception paths are first-class** — diagram them, and register their behaviour in the exception
  register (`EXC-NN`) at happy-path fidelity.
- **The exception register is the rules register's twin.** Non-happy-path behaviour → `EXC-NN` rows;
  user-visible outcome → a story AC `[EXC-NN]`; mechanics stay in the register; unspecified handling
  → an `OH-N` open item routed to its SSOT with a recommended default. Per-flow verticals **extend
  the one shared register**, never fork it.
- **BR-NN / EXC-NN IDs are stable.** Once assigned, permanent. Split → retire the original with a
  note pointing to its successors; merge → keep the surviving ID and note the retired one. Stories,
  the IA notifications catalog, and `scripts/sync-traceability` depend on stable rule and exception IDs.
- **Retire, don't delete** — a superseded rule or exception is marked retired in place (heading keeps
  the ID with a `[retired — see BR-NN]` / `[retired — see EXC-NN]` note); its ID is never reused.
- **Traceability chain** — this register and these flows are requirements Design's
  `SPEC-<area>-<n>` specs cite; keep the research → requirement → spec chain walkable.

## Coupling note

Process flows and the business-rules register are tightly coupled artefacts consumed together
downstream — they stay one mode. Only consider splitting if designers routinely revise rules
without re-mapping flows (independent re-invocation); see the base/Design skill-architecture
reference for the split/merge criteria.
