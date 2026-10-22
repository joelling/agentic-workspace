---
name: design-process-flows
description: >
  Maps the logic under a process: swimlane flows with every decision branch, the business-rules
  register (BR-NN) and the exception register (EXC-NN) for non-happy-path behaviour. Also authors
  business-rule and exception requirement candidates (RC-NNN). Triggers on: "business rules",
  "exception paths", "process mapping", "decision logic", "what happens when it fails".
---

# Process Flows — the logic layer under the experience

> **Definition role.** Writes `requirements/process-flows/`. Run **Before you write** and
> **Close out** from `harnesses/definition/skills/_definition-steps.md`. Why this layer exists:
> chapter [`04-process-flows.md`](../../process/04-process-flows.md).

A process flow is the logical twin of a task flow: the same single activity, seen from the delivery
side. It holds the decision branches, business rules, actor responsibilities and failure behaviour
that the task flow only pointed at.

## Hard rules

- **One flow serves one job's functional dimension**, declared on a `**Serves job:** JOB-NNN
  [[JOB-NNN]]` line under the provenance header (the `serves-job` edge the graph indexes). One job
  may need several flows; a flow spanning two jobs is split. Emotional- and social-only jobs get no
  flow.
- **Every decision node is exhaustive.** Write every branch the real process has, including the
  ones nobody wants to discuss, each with a one-line condition. An undocumented branch is a design
  gap, not a scope decision. Exhaustive means complete, not verbose.
- **Every rule has a source:** a stakeholder, a document, a regulation or a technical constraint,
  or a requirement candidate (`RC-NNN`). A rule with no source is an assumption, flagged for
  validation before IA starts.
- **Every non-happy-path behaviour gets an `EXC-NN` row.** Its user-visible outcome becomes a story
  acceptance criterion; its mechanics (retry, idempotency, locks) stay in the register.
- **One shared register of each kind.** Every flow appends to the single rules register and the
  single exception register; none forks its own.
- **Domain-glossary terms only** (`research/domain-glossary.md`). A missing term is a gap to hand
  back to Discovery.
- Steps stay agnostic: no screens, buttons or implementation patterns.

## Inputs (read-only)

`requirements/journeys/` and its task flows (the happy-path spine and the fork pointers),
`research/user-models/jtbd.md`, `research/domain-glossary.md`.

## Workflow

1. **Identify flows** from the task flows, one per activity serving one job. Name them
   `<Actor> <verb>` ("User submits request"). Confirm the list before mapping.
2. **Map each flow** at `requirements/process-flows/<flow-slug>.md`, from
   [`templates/flow.md`](templates/flow.md):
   - the happy path from the task flow, kept agnostic;
   - an actor lane for every step: User, System, External, or Admin/Operator. Steps outside the
     User lane are invisible to the user and still generate states, delays and failures;
   - every decision node with all its branches;
   - every non-happy-path branch, at the same fidelity as the happy path.
3. **Register the rules** in `requirements/process-flows/business-rules-register.md`, one block per
   rule. Stories and IA cite rules by ID and never copy their text.

   ```markdown
   ### BR-14 — <rule name>
   BR-14 [[BR-14]] · Flow: <flow> · Step: <step>
   - **Condition:** <logic statement, in domain-glossary terms>
   - **Outcome:** <what happens when the condition is met>
   - **Source:** <stakeholder | document | regulation | technical constraint | RC-NNN [[RC-NNN]]>
   - **Cited by:** DS-017 [[DS-017]]
   ```
4. **Register the exceptions** in `requirements/process-flows/exception-register.md`: one row per
   exception, in a flat table with these columns:

   | Column | Contents |
   |---|---|
   | Exception | `EXC-NN` |
   | Flow · node | the flow and decision node that raises it |
   | Trigger | the condition, in domain-glossary terms |
   | Kind | `business` · `security` · `integration` (an `[INT-NN]` fails) · `system` |
   | User-visible outcome → AC | what the user sees, which becomes a story AC tagged `[EXC-NN]` |
   | Recovery / mechanics | retry, idempotency, locks; these stay here, never in a story |
   | Governs / raised-by | the flow node and/or `[INT-NN]` |
   | Renders-on | `SCR-NNN`, or `gap:screen` |
   | Cited by | the stories (`DS-NNN`) that own the outcome |
   | Status | `handled` · `gap:screen` · `gap:spec` |

   An exception whose handling is not yet specified (`gap:spec`) is also logged as an open item
   `OH-N`, routed to the source of truth that must settle it (an `architecture/<concern>.md §`,
   `design-content`, `design-interaction`, …) with your recommended default.
5. **Index the flows** in `requirements/process-flows/index.md`: each flow with a one-line
   description, its primary actor, its `JOB-NNN` and its rule count.
6. **Check upstream coverage.** Every journey pain point is addressable in the logic; every
   `JOB-NNN` with a functional dimension has at least one flow declaring `Serves job:`; every entity
   and state name is in the glossary; every exception that needs user action is flagged for IA.
   Route each gap back upstream rather than resolving it here.

*Done when* every flow has its diagram with all branches, every rule has a source or an assumption
flag, every non-happy-path branch has an `EXC-NN` row, and the index lists every flow.
