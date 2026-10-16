# Process Flows

> **Definition role** | Mode: `design-process-flows`
>
> Write-scope is `product-context/requirements/` only.

## Why this matters

Journey mapping captures what users experience. Process flows capture how the underlying process
actually works — the decision branches, business rules, system boundaries, and exception paths
that govern what happens at each step.

Without a logic layer, designers discover constraints late — during interaction design or
development — when the cost of rework is highest. Process flows surface those constraints in the
Definition phase, before any screen structure is committed.

## The mental model

A process flow is the **logical twin of a task flow** — the same single activity, seen from the
delivery side rather than the person's. Four layers, narrowing:

- **User journey** (`design-journeys`) — what the user experiences across the whole arc (emotional
  arc, touchpoints, pain)
- **Task flow** (`design-journeys`) — the happy-path procedure for one activity, plus pointers to
  where it forks or can fail
- **Process flow** (here) — how that activity actually works: decision logic, rules, actor
  responsibilities, and the failure behaviour the task flow only pointed at
- **Interaction model** (later, in Design) — how screens behave (states, transitions, errors)

Full 2×2: [00-overview](00-overview.md), *The four shapes*.

The journey provides the happy-path spine, and the task flow names where that spine forks or fails.
Process flows add the logic layer on top — parallel system actions, decision branches,
business-rule constraints, and the exception paths invisible in a journey map. Each flow is
composed of three layers:

1. **Actor lanes** — who or what performs each step (User, System, External, Admin/Operator)
2. **Decision nodes** — branching logic with explicit conditions for each branch
3. **Business-rules register** — the rules governing each decision, with source traceability

## Inputs (read-only, under `product-context/`)

- `requirements/journeys/` — the happy path becomes the flow spine
- `research/user-models/jtbd.md` — a job's **functional** dimension scopes a flow; its emotional and
  social dimensions route elsewhere (see [00-overview](00-overview.md), *Routing a job*)
- `research/domain-glossary.md` — canonical terms for entities, states, and rules
- `research/design-brief.md` — business constraints, regulatory requirements, scope boundaries

## Process

### Step 0 — Align and check staleness

If `research/value-framework.md` exists, verify each flow traces to a vision element, driver, or
value lever; flag anything unclear. Run `scripts/sync-status`; if journeys or user models changed,
report severity and ask whether to re-process the delta or continue.

### Step 1 — Identify flows

From the journeys and their task flows, identify distinct end-to-end processes. Scope each flow to
**one activity serving one job's functional dimension**, and declare it with a
`**Serves job:** JOB-NNN [[JOB-NNN]]` line. One job may need several flows; one flow never spans two
jobs. Name flows `[Actor] [verb]` ("User submits request", "Admin reviews application"). Present the
flow list for confirmation before mapping.

### Step 2 — Map the happy path

For each confirmed flow, trace the linear happy-path steps from the journey. Keep every step
technology- and UI-agnostic — describe what happens, not how a screen implements it.

### Step 3 — Assign actor lanes

| Lane | What it represents |
|---|---|
| **User** | Steps the user initiates or performs |
| **System** | Automated system actions triggered by user or time |
| **External** | Third-party services, APIs, or integrations |
| **Admin / Operator** | Internal staff actions required to advance the process |

Steps in the System, External, or Admin lanes are invisible to the user but must be designed for —
they generate states, delays, and failure modes.

### Step 4 — Identify decision nodes

Walk the flow and mark every point where the process branches. For each node, write the decision
question (yes/no or enumerated), list every branch, and name the condition that triggers each. Do
not collapse or simplify — every branch in the real process must be mapped, including the ones
nobody wants to talk about.

### Step 5 — Map exception paths

For every decision node, map what happens when the non-happy-path branch is taken. Exception paths
reveal missing screens or states in the IA, error/recovery flows needed in content, states that
interaction design must handle, and edge cases needing release-scope decisions in stories.

### Step 6 — Write the business-rules register

For every decision node, add a rule entry to the single canonical register at
`requirements/process-flows/business-rules-register.md`:

- **Rule ID** — unique, stable (BR-01, BR-02…)
- **Flow / Step** — where it applies
- **Condition** — the logic statement (domain-glossary terms)
- **Outcome** — what happens when the condition is met
- **Source** — stakeholder, document, regulatory requirement, or technical constraint
- **Cited by** — the stories (DS-NNN) that reference it

Rules without a source are flagged as assumptions and must be validated before IA begins.

### Step 6b — Write the exception register (twin of the business-rules register)

The business-rules register says what happens on a *decision*; the **exception register** says what
happens when a step **fails, is refused, or cannot complete** — the non-happy-path behaviour the
exception paths (Step 5) imply. It is a single canonical, flat, foreign-keyed register — same
discipline as the business-rules register — at
`requirements/process-flows/exception-register.md`, one row per exception:

- **Exception** — unique, stable ID (`EXC-01`, `EXC-02`…)
- **Flow · node** — the flow and decision node that raises it (distinguishes rows in the flat table)
- **Trigger** — the condition that raises the exception (domain-glossary terms)
- **Kind** — `business` (a rule refuses) · `security` (an authorisation boundary trips) ·
  `integration` (an `[INT-NN]` dependency fails) · `system` (transient/internal failure)
- **User-visible outcome → AC** — the outcome the user sees, which becomes a story acceptance
  criterion foreign-keyed `[EXC-NN]` (see the cardinality rule below)
- **Recovery / mechanics** — retry, idempotency, lock behaviour; these stay **here**, never in the story
- **Governs / raised-by** — the flow node and/or `[INT-NN]` that raises it
- **Renders-on** — the screen (`SCR-NNN`) that surfaces it, or a `gap:screen` flag
- **Cited by** — the stories (`DS-NNN`) that own its user-visible outcome
- **Status** — `handled` (behaviour + screen both defined) · `gap:screen` (behaviour defined, no
  render surface yet) · `gap:spec` (handling unspecified)

**Cardinality rule (keeps the story spine tech-agnostic).** An exception's
**user-visible outcome → a story acceptance criterion**, foreign-keyed `[EXC-NN]`
(`when <exception> → <outcome> [EXC-NN]`);
its **mechanics stay in the register**, never in the story. This is the exception twin of the
`[BR-NN]` AC rule — an integration is a *dependency edge* not an AC, and a data-flow an *entity
reference* not an AC (both owned by `design-ia`); an exception is the one that lands as AC.

**Open items (`OH-N`).** An exception whose handling is unspecified (`gap:spec`) is logged as an
open handling item `OH-N`, each **routed to the SSOT that must resolve it** (an `architecture/<concern>.md §`,
`design-content`, `design-interaction`, …) with a recommended default — flag, don't silently invent.

`EXC-NN` IDs are stable and retired in place, never deleted or reused (same as `BR-NN`); apply the
ClawVault `[[wikilink]]` overlay to every `EXC-NN`.
**Per-flow verticals extend the one shared register** — a new flow appends `EXC-NN` rows; it never
forks a second register.

### Step 7 — Validate upstream coverage

Before completing, cross-reference: every journey pain point addressable within the process logic;
every `JOB-NNN` with a functional dimension has **≥ 1 flow** declaring `Serves job:` (emotional- and
social-only jobs are covered by the journey arc and by constraints — do not invent a flow for
them); every entity and state name in the domain glossary. Flag gaps — route them back to the
upstream mode; do not resolve them here.

## Outputs

| File | What it contains |
|---|---|
| `requirements/process-flows/<flow-slug>.md` | One per flow: a `**Serves job:** JOB-NNN [[JOB-NNN]]` line under the provenance header, then the Mermaid swimlane (actor lanes, decision nodes, exception paths) + narrative. The diagram is the artifact; the narrative carries only what the notation cannot — branch rationale and exception behaviour, one line per branch — and never re-describes a drawn step |
| `requirements/process-flows/business-rules-register.md` | Single canonical register — the SSOT for business rules |
| `requirements/process-flows/exception-register.md` | Single canonical register — the SSOT for non-happy-path behaviour (`EXC-NN`); twin of the business-rules register |
| `requirements/process-flows/index.md` | Flow inventory: description, primary actor, `JOB-NNN` served, rule count |

Every file opens with a provenance header. Diagram template:

```mermaid
flowchart TD
    subgraph User
        A[Step 1] --> B{Decision question?}
        B -->|Condition A| C[Step 2 — happy path]
        B -->|Condition B| D[Step 2b — exception path]
    end
    subgraph System
        C --> E[Automated system action]
        D --> F[System error handling]
    end
    subgraph External
        E --> G[Third-party service call]
    end
```

## Downstream

| Mode | What process flows provides |
|---|---|
| `design-stories` | Business rules and exception paths reveal hidden backbone activities and scope constraints; stories cite rules by `[BR-NN]` and exception outcomes by `[EXC-NN]` |
| `design-ia` | Every exception path requiring user action needs a screen; rule outcomes define content types and notification triggers |
| Design (interaction) | Decision nodes become state-inventory items; each branch is a behavioural-spec trigger |
| Design (content) | Rule outcomes drive error messages, confirmation copy, conditional label logic |

## The aggregated requirements view (no BRD, no spreadsheet)

There is **no generated BRD spreadsheet** in this workspace. The aggregated, UI-agnostic
requirements view lives natively in `product-context/requirements/`: the story files, this business-
rules register, the exception register, and the IA files together are the source of truth.
Acceptance criteria are enriched in place on each story — for a rule, `design-stories` appends
`<condition> → <outcome> [BR-NN] [[BR-NN]]`; for an exception,
`when <exception> → <outcome> [EXC-NN] [[EXC-NN]]`. Both are **foreign keys, not copies** — the rule
text lives only in the
business-rules register, the exception mechanics only in the exception register. Record the citing
stories in each rule's / each exception's `Cited by` line so the link is walkable both ways.

## Cross-role handoffs

**Definition → Design (`action`).** File an `action` handoff to Design when you change a `BR-NN` or
`EXC-NN` row that Design has already built on. A row has been built on when a spec cites it, which
`grep -rl '<ID>' product-context/specs/` shows, or when its `Renders-on` screen has
`figma-readiness` past `not-started`.

A change is one that alters meaning: a changed condition, outcome, trigger or user-visible outcome,
or a retirement. A wording fix or a wikilink overlay is not.

File it as you make the change, with `scripts/handoff file --to design`. Cite in `--ref` the
`SPEC-<area>-<n>` or `SCR-NNN` that is now stale, plus the row you changed. `--what` states what
changed and what it makes wrong in the spec or frame.

Do not file for a new row that no spec or frame uses yet: the graph surfaces it to Design unprompted.
This is the base deciding rule ([`base/process/01-handoff.md`](../../base/process/01-handoff.md)).

**Design → Definition, the receiving side.** Design files an `action` handoff when a spec or a composed
screen needs a rule or exception the registers lack, and states the interim design choice it made.
Author the missing row, confirm or overturn that choice in the row, then close the ticket with
`--resolved-by <new ID>`.

## Rules

- **UI- and tech-agnostic.** Flows describe what happens and why, not how a screen implements it.
- **Every decision node is exhaustive.** All branches documented, including exception paths. An
  undocumented branch is a design gap — a blind spot, not a scope decision.
- **Business rules have sources.** Every rule traces to a stakeholder input, document, or known
  constraint. Sourceless rules are flagged as assumptions.
- **One flow per functional job dimension.** A flow serves exactly one job — declare it with
  `**Serves job:**`; if a flow spans two jobs, split it. One job may legitimately need several
  flows. Emotional- and social-only jobs get no flow at all.
- **Domain-glossary terms only.** No new terminology without a glossary update (a gap for Discovery).
- **Exception paths are first-class.** They belong in the main diagram, the business-rules register,
  and the exception register, at happy-path fidelity.
- **The exception register is the twin of the business-rules register.** Every non-happy-path
  behaviour gets an `EXC-NN` row; its user-visible outcome becomes a story AC `[EXC-NN]`, its
  mechanics stay in the register, and any unspecified handling is logged as an `OH-N` open item
  routed to the SSOT that must resolve it. Per-flow verticals **extend the one shared register**,
  never fork it.
- **BR-NN / EXC-NN IDs are stable.** Once assigned, permanent. Split → retire the original with a
  pointer to successors; merge → keep the survivor and note the retired one. Stories, the
  notifications catalog, and `scripts/sync-traceability` depend on stable rule and exception IDs.
- **Retire, don't delete.** A superseded rule is marked retired in place; its ID is never reused.
- **A change to a row Design has built on is an `action` handoff to Design.** Cite the stale
  `SPEC`/`SCR`; a new row nothing uses yet needs none. See [Cross-role handoffs](#cross-role-handoffs).
- Apply the **ClawVault `[[wikilink]]` overlay** to every `BR-NN`/`DS-NNN` mention.

Downstream of Definition, this register and these flows are requirements that Design's
`SPEC-<area>-<n>` specs cite. Keep the chain walkable backward.
