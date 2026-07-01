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

A process flow sits between a user journey and an interaction model:

- **User journey** — what the user experiences (emotional arc, touchpoints, pain)
- **Process flow** — how the process works (decision logic, rules, actor responsibilities)
- **Interaction model** (later, in Design) — how screens behave (states, transitions, errors)

The journey provides the happy-path spine. Process flows add the logic layer on top — parallel
system actions, decision branches, business-rule constraints, and the exception paths invisible in
a journey map. Each flow is composed of three layers:

1. **Actor lanes** — who or what performs each step (User, System, External, Admin/Operator)
2. **Decision nodes** — branching logic with explicit conditions for each branch
3. **Business-rules register** — the rules governing each decision, with source traceability

## Inputs (read-only, under `product-context/`)

- `requirements/journeys/` — the happy path becomes the flow spine
- `research/user-models/jtbd.md` — each job-to-be-done scopes one flow
- `research/domain-glossary.md` — canonical terms for entities, states, and rules
- `research/design-brief.md` — business constraints, regulatory requirements, scope boundaries

## Process

### Step 0 — Align and check staleness

If `research/value-framework.md` exists, verify each flow traces to a vision element, driver, or
value lever; flag anything unclear. Run `scripts/sync-status`; if journeys or user models changed,
report severity and ask whether to re-process the delta or continue.

### Step 1 — Identify flows

From the journeys, identify distinct end-to-end processes. Scope each flow to a single JTBD — one
job, one flow. Name flows `[Actor] [verb]` ("User submits request", "Admin reviews application").
Present the flow list for confirmation before mapping.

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

### Step 7 — Validate upstream coverage

Before completing, cross-reference: every journey pain point addressable within the process logic;
every JTBD has a flow; every entity and state name in the domain glossary. Flag gaps — route them
back to the upstream mode; do not resolve them here.

## Outputs

| File | What it contains |
|---|---|
| `requirements/process-flows/<flow-slug>.md` | One per flow: Mermaid swimlane (actor lanes, decision nodes, exception paths) + narrative |
| `requirements/process-flows/business-rules-register.md` | Single canonical register — the SSOT for business rules |
| `requirements/process-flows/index.md` | Flow inventory: description, primary actor, JTBD reference, rule count |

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
| `design-stories` | Business rules and exception paths reveal hidden backbone activities and scope constraints; stories cite rules by `[BR-NN]` |
| `design-ia` | Every exception path requiring user action needs a screen; rule outcomes define content types and notification triggers |
| Design (interaction) | Decision nodes become state-inventory items; each branch is a behavioural-spec trigger |
| Design (content) | Rule outcomes drive error messages, confirmation copy, conditional label logic |

## The aggregated requirements view (no BRD, no spreadsheet)

There is **no generated BRD spreadsheet** in this workspace. The aggregated, UI-agnostic
requirements view lives natively in `product-context/requirements/`: the story map, this business-
rules register, and the IA files together are the source of truth. Acceptance criteria are enriched
in place in `requirements/stories/story-map.md` — for each story a rule affects, `design-stories`
appends an AC bullet `<condition> → <outcome> [BR-NN] [[BR-NN]]`. `[BR-NN]` is a **foreign key, not
a copy** — the rule text lives only in this register. Record the citing stories in each rule's
`Cited by` line so the link is walkable both ways.

## Rules

- **UI- and tech-agnostic.** Flows describe what happens and why, not how a screen implements it.
- **Every decision node is exhaustive.** All branches documented, including exception paths. An
  undocumented branch is a design gap — a blind spot, not a scope decision.
- **Business rules have sources.** Every rule traces to a stakeholder input, document, or known
  constraint. Sourceless rules are flagged as assumptions.
- **One flow per JTBD.** If a flow spans multiple jobs, split it.
- **Domain-glossary terms only.** No new terminology without a glossary update (a gap for Discovery).
- **Exception paths are first-class.** They belong in the main diagram and the register, at happy-
  path fidelity.
- **BR-NN IDs are stable.** Once assigned, permanent. Split → retire the original with a pointer to
  successors; merge → keep the survivor and note the retired one. Stories, the notifications catalog,
  and `scripts/sync-traceability` depend on stable rule IDs.
- **Retire, don't delete.** A superseded rule is marked retired in place; its ID is never reused.
- Apply the **ClawVault `[[wikilink]]` overlay** to every `BR-NN`/`DS-NNN` mention.

Downstream of Definition, this register and these flows are requirements that Design's
`SPEC-<area>-<n>` specs cite. Keep the chain walkable backward.
