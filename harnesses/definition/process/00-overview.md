# Definition — method index

> **Definition role** · the converge half of the **problem** diamond. This index covers the modes,
> how to tell their outputs apart, how a job routes through them, their order, and the gates
> between them. Each mode's steps live in its skill under [`../skills/`](../skills/), the steps all
> four share in the role brain [`../CLAUDE.md`](../CLAUDE.md), which every session loads, and each chapter explains
> why its mode is shaped that way. Change any of them through the `workflow-update` skill.

## Place in the double-diamond

Definition **converges** the problem space: it turns Discovery's research into the requirements that
any solution must satisfy, then hands a structured, UI-aware requirements view to Design.

```
research/ (Discovery)  →  requirements/ (you)  →  specs/ (Design)  →  product-codebase/ (Develop)
```

**Write-scope: `product-context/requirements/` only.** You derive from
`research/`. It, `specs/`, `design/`, `inbox/` and `product-codebase/` belong to other roles. A requirement with no upstream research is a **gap to flag**, not a blank to
fill. Where a deeper change is needed (a new persona, a journey stage), that is a hand-off to the
owning role. A small amendment the task needs can be a cross-role write (base rules, *Write-scope*).

## Modes

| Mode | Produces |
|---|---|
| `design-journeys` | Tech/UI-agnostic user journey maps, service blueprints, and task flows — how a persona experiences a process front-stage and back-stage. |
| `design-process-flows` | Business-process logic (swimlane flows) + the **business-rules register** (`BR-NN`) and its twin the **exception register** (`EXC-NN`) — the canonical SSOTs for decision logic and non-happy-path behaviour. |
| `design-stories` | Per-story **SSOT files** (`DS-NNN`; statement, AC, edges, INVEST audit) indexed by the **story map** — backbone, walking skeleton, release slices. |
| `design-ia` | Information architecture — **screen inventory** (`SCR-NNN`, the SSOT for the screen list), sitemap, navigation model, RBAC, data dictionary, notification catalogue (`NOTIF-NNN`), **integration register** (`INT-NN`), **data-flows** (`DF-NN`). |

## The four shapes (and telling them apart)

Definition produces four flow-shaped artefacts. They differ on two axes — **whose viewpoint** and
**how much span** — and confusing them is the most common failure in this role.

|  | **Person's view** (experiential) | **System's view** (logical) |
|---|---|---|
| **Whole arc** | **Journey map** — stages, emotion, pain; includes moments outside the product | **Service blueprint** — frontstage / backstage / support / physical-evidence lanes |
| **One activity** | **Task flow** — trigger, steps, success criteria | **Process flow** — actor lanes, decision nodes, `BR-NN` rules, `EXC-NN` exceptions |

**A service blueprint is to a journey what a process flow is to a task flow** — same span, flipped
to the delivery side. If you can name which cell you are in, you are in the right mode.

- **Journey is descriptive; process flow is normative.** A journey records *"checks, feels
  uncertain, checks again."* A process flow states *"if confirmations < N then state = pending; no
  match after T → `EXC-04`."*
- **Decision logic and failure behaviour belong to `design-process-flows`.** A task flow may mark
  *that* a decision point or failure exists — as a pointer — but never enumerates branches, rules,
  or recovery behaviour. Those become `BR-NN` / `EXC-NN` register rows, or they stay invisible to
  `graph-compile`, to the `[EXC-NN]` → AC cardinality rule, and to every coverage gate.
- **"Flow" alone is ambiguous — always qualify it.** *Task flow* (procedure, `design-journeys`),
  *process flow* (logic, `design-process-flows`), *per-flow vertical* (the unit of work — one job
  carried through process-flows → stories → IA).

## Routing a job into requirements

`research/user-models/jtbd.md` is Discovery's output and Definition's scoping input. A job
(`JOB-NNN`) is **not a layer in this chain** — it is the unit that decides which journey is worth
mapping and why a flow deserves to exist. A job is stable and solution-free; journeys and flows
describe one particular way of working, and are replaced when the solution is. Each **dimension** of
a job routes differently:

| Job dimension | Routes to | Becomes |
|---|---|---|
| **Functional** | `design-journeys` → `design-process-flows` | a task flow, then its process flow, then stories |
| **Emotional** | `design-journeys` | the emotional-arc entry on each journey stage; downstream, story AC and `GP-NN` principles |
| **Social** | `design-process-flows` · `design-ia` | constraints — `BR-NN` rules and non-functional AC (privacy, disclosure, visibility) |

### Cardinalities

| Edge | Cardinality |
|---|---|
| job → journey | **many-to-many** — one journey serves several jobs; one job recurs across journeys |
| job → task flow | **1:n** — only the functional dimension decomposes into procedures |
| task flow → process flow | 1:1, or 1:n where one procedure spans several rule contexts |
| process flow → story | 1:n |
| story → screen | n:m (via `Stories served`) |

A process flow declares the job it serves with a `**Serves job:** JOB-NNN [[JOB-NNN]]` line — the
`serves-job` edge `scripts/graph-compile` indexes.

### Coverage

Every `JOB-NNN` carrying a **functional** dimension has ≥ 1 process flow. Emotional- and social-only
jobs are satisfied by **journey-arc coverage** and **constraint coverage** respectively — assert
those; never invent a flow for them. A job with no dimension routed anywhere is a gap to flag back
to Discovery, not a flow to author.

## Order of work

The natural order is journeys → process flows → stories → IA, and any mode is re-entered when its
inputs change. In practice, work one job at a time: a **per-flow vertical** takes one flow through
process flows, stories and IA. Each vertical appends rows to the shared registers (`BR`, `EXC`,
`INT`, `DF`) and never forks them. Tracing one flow's side-effects across the flow, the IA and the
architecture family is what surfaces the bugs a mode-at-a-time pass misses.

Stakeholder requirement candidates (`RC-NNN`) from Discovery's elicitation sessions enter the same
order by their type; the intake step and the type-to-mode table are in the shared steps.

A sprint spec, a frozen closure over the foreign-key graph from a release slice, is Design's to
build. Definition's job is to keep every story's edges complete so that closure can be walked.

## Gates between modes

| Gate | Kind | Rule | Owner |
|---|---|---|---|
| Agnostic language | hard | Journeys, flows and stories name no screens, buttons or UI patterns. | all modes but IA |
| Rules have sources | hard | A rule with no source is an assumption, validated before IA begins. | `design-process-flows` |
| Functional jobs covered | hard | Every `JOB-NNN` with a functional dimension has at least one flow declaring `Serves job:`. | `design-process-flows` |
| Exceptions registered | hard | Every non-happy-path branch has an `EXC-NN` row; its user-visible outcome becomes a story AC. | `design-process-flows` → `design-stories` |
| INVEST per story | hard | Every story file has an INVEST audit; a story failing Estimable or Testable is not build-ready. | `design-stories` |
| Walking skeleton coverage | hard | The skeleton touches every backbone activity. | `design-stories` |
| Edges, not AC | hard | Integrations and data-flows are story edges, never acceptance criteria. | `design-stories`, `design-ia` |
| Every screen traces back | hard | Each screen serves at least one story or task flow, recorded in `Stories served`. | `design-ia` |
| Stable IDs | hard | IDs are permanent; superseded entries are retired in place. | all modes |
| Value alignment, staleness | soft | Checked before each mode; missing inputs warn, never block. | all modes |
