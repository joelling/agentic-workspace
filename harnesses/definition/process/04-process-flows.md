# Process flows

> **Definition role** | Skill: [`design-process-flows`](../skills/design-process-flows/SKILL.md) | Write-scope: `product-context/requirements/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps all Definition modes share live in
the role brain, [`CLAUDE.md`](../CLAUDE.md), which every Definition session loads.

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

## Why process flows and the rules register stay one mode

Flows and the rules register change together and are read together downstream. Split them only if
designers start revising rules without re-mapping flows, which is the test for whether either needs
to be invoked on its own.
