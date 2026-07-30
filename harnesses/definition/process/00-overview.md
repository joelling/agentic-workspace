# Definition — method index

> **Definition role** · the converge half of the **problem** diamond. Method index for this role.
> Read-only reference; the per-mode chapters ([03-journeys](03-journeys.md),
> [04-process-flows](04-process-flows.md), [05-stories](05-stories.md), [06-ia](06-ia.md)) are the
> deep SSOTs. Change any chapter through the `workflow-update` skill, which propagates to the SKILL.md.

## Place in the double-diamond

Definition **converges** the problem space: it turns Discovery's research into the requirements that
any solution must satisfy, then hands a structured, UI-aware requirements view to Design.

```
research/ (Discovery)  →  requirements/ (you)  →  specs/ (Design)  →  product-codebase/ (Develop)
```

**Write-scope: `product-context/requirements/` only.** `research/` is **read-only** — you derive
from it, you never edit it. You do not touch `specs/`, `design/`, `decisions/`, `inbox/`, or
`product-codebase/`. A requirement with no upstream research is a **gap to flag**, not a blank to
fill. Where a deeper change is needed (a new persona, a journey stage), that is a hand-off to the
owning role — propose it; don't cross scope.

## Modes

| Mode | Produces |
|---|---|
| `design-journeys` | Tech/UI-agnostic user journey maps, service blueprints, and task flows — how a persona experiences a process front-stage and back-stage. |
| `design-process-flows` | Business-process logic (swimlane flows) + the **business-rules register** (`BR-NN`) and its twin the **exception register** (`EXC-NN`) — the canonical SSOTs for decision logic and non-happy-path behaviour. |
| `design-stories` | Per-story **SSOT files** (`DS-NNN`; statement, AC, edges, INVEST audit) indexed by the **story map** — backbone, walking skeleton, release slices. |
| `design-ia` | Information architecture — **screen inventory** (`SCR-NNN`, the SSOT for the screen list), sitemap, navigation model, RBAC, data dictionary, notification catalogue (`NOTIF-NNN`), **integration register** (`INT-NN`), **data-flows** (`DF-NN`). |

Cross-cutting modes (`design-lint`, `design-conformance`, `design-query`, `grilling`, `quality-loop`,
`workflow-update`, plus the `handoff` queue) ride above the role split —
see [base/process/00-cross-cutting.md](../../base/process/00-cross-cutting.md).

## Operational lens — Ingest / Query / Lint

All four Definition modes are **Ingest**: they produce authoritative requirements artefacts from
upstream research. There is **no BRD** in this workspace — the aggregated, UI-agnostic requirements
*view* lives natively across these files (per-story `stories/<DS-NNN>.md` files as the story SSOT
indexed by `story-map.md`; `business-rules-register.md` for rules and `exception-register.md` for
non-happy-path behaviour; `ia/{rbac,notifications,data-dictionary,integration-register,data-flows}.md`),
read directly. `[BR-NN]`/`[EXC-NN]`/`[NOTIF-NNN]`/`[INT-NN]`/`[DF-NN]` are **foreign keys resolved by
reading the owning file**, never a spreadsheet join.

## Pipeline & ordering

The natural flow, though modes are re-enterable as research changes:

1. **`design-journeys`** — map how each persona experiences the end-to-end process (no screens, no
   buttons). Service blueprints expose the back-stage; task flows decompose a single JTBD.
2. **`design-process-flows`** — capture the decision logic and exceptions the journeys imply;
   register every business rule with a source.
3. **`design-stories`** — slice the journeys + flows into a story map; the **walking skeleton** must
   touch every backbone activity; release slices set the MVP boundary.
4. **`design-ia`** — give the stories structure: the screen inventory, sitemap, navigation, RBAC,
   data dictionary, notification catalogue, integration register, and data-flows. Every screen
   traces back to ≥1 story or task flow.

### Per-flow verticals (how the modes are re-entered in practice)

Rather than completing each mode across the whole product before the next, work **one JTBD/flow at a
time**: take a flow through process-flows → stories → IA as a vertical slice. Each vertical
**extends the shared registers** (`BR-NN`/`EXC-NN`/`INT-NN`/`DF-NN`) by appending rows — it never
forks a parallel register — and produces the flow's story file(s) plus any architecture feedback.
Tracing one flow's side-effects across the flow, the IA, and the architecture family is what surfaces
latent bugs a mode-at-a-time pass misses. **Clarify & question first** (base house rule): when a
choice creates a new edge, exception, or consequence, **name it and recommend a default** rather than
implementing silently. A **sprint spec is a frozen transitive closure over the FK graph from a
release slice** — a Design/synthesis concern; Definition's job is to keep every story's FK edges
complete so the closure can be walked and can audit coverage (a story lacking EXC/INT/DF analysis is
flagged not build-ready).

### Key trigger rules (distilled)

- **Mapping how users experience a process** → `design-journeys` (tech/UI-agnostic).
- **Capturing decision logic, business rules, exception paths** → `design-process-flows`. Every
  rule needs a **source**; a sourceless rule is an assumption to validate before IA begins. Every
  non-happy-path branch also gets an `EXC-NN` row in the exception register (the rules register's twin).
- **Structuring what to build** → `design-stories`. Stories describe goals/outcomes, never screens
  or interactions; each story is a rich SSOT file (AC, edges, INVEST audit) indexed by the story map.
- **Determining screen structure + system/data dependencies** → `design-ia`. The screen inventory's
  `Stories served` column is mandatory — the junction `scripts/sync-traceability` walks; IA also owns
  the integration register (`INT-NN`) and data-flows (`DF-NN`), where tech dependencies first appear.
- **Upstream research updated** → re-process the affected mode **incrementally** (process the
  delta), bump provenance, and flag stale downstream consumers (Design specs).
- **A gap surfaces with no upstream research** → flag it; do not invent the requirement.

### AC tag vocabulary (shared with Design)

One vocabulary, agreed across the Definition↔Design seam. Story-origin AC bullets in each story file
stay **untagged**. Bullets that reference downstream artefacts **append** an origin tag. **Cardinality:
an exception → an AC (`[EXC-NN]`); an integration → a `depends-on` edge (`[INT-NN]`), never AC; a
data-flow → a `moves-data` edge (`[DF-NN]`), never AC** — this keeps the story spine tech-agnostic:

| Tag | Appended by | Owning file | Where it attaches |
|---|---|---|---|
| `[BR-NN]` | Definition (`design-stories`) | `requirements/process-flows/business-rules-register.md` | AC |
| `[EXC-NN]` | Definition (`design-stories`) | `requirements/process-flows/exception-register.md` | AC (user-visible outcome; mechanics stay in the register) |
| `[NOTIF-NNN]` | Definition (`design-stories` / `design-ia`) | `requirements/ia/notifications.md` | AC |
| `[INT-NN]` | Definition (`design-stories`) | `requirements/ia/integration-register.md` | `depends-on` edge, not AC |
| `[DF-NN]` | Definition (`design-stories`) | `requirements/ia/data-flows.md` | `moves-data` edge, not AC |
| `[STATE]`, `[BEHAVIOR]`, `[A11Y]`, `[SPEC]`, `[CANVAS]` | Design (`design-canvas`, interaction, a11y) | the Design artefact / spec | AC / spec |

Tags are **in-line references resolved by reading the owning file**, never copies of its text. (The
source toolchain's `[CANVAS]` is `[SPEC]` here, aligned to the `SPEC-<area>-<n>` chain; `[CANVAS]`
is reserved for decisions captured during a Design canvas-first sketch.)

## Where outputs land

Every create-path sits inside `product-context/requirements/` (Definition's write-scope).

| Mode | Output | Create-path |
|---|---|---|
| `design-journeys` | Journey map | `requirements/journeys/<journey-slug>-journey.md` |
| `design-journeys` | Service blueprint | `requirements/service-blueprints/<process-slug>-blueprint.md` |
| `design-journeys` | Task flow | `requirements/journeys/task-flows/<task-slug>.md` |
| `design-process-flows` | Process flow | `requirements/process-flows/<flow-slug>.md` |
| `design-process-flows` | Flow index | `requirements/process-flows/index.md` |
| `design-process-flows` | Business-rules register (SSOT) | `requirements/process-flows/business-rules-register.md` |
| `design-process-flows` | Exception register (SSOT — `EXC-NN`) | `requirements/process-flows/exception-register.md` |
| `design-stories` | Story files (SSOT per story — AC, edges, INVEST) | `requirements/stories/<DS-NNN>.md` |
| `design-stories` | Story map (index of the story files) | `requirements/stories/story-map.md` |
| `design-stories` | Walking skeleton | `requirements/stories/walking-skeleton.md` |
| `design-stories` | Release slices | `requirements/stories/release-slices.md` |
| `design-ia` | Screen inventory (SSOT for screen list) | `requirements/ia/screen-inventory.md` |
| `design-ia` | Sitemap | `requirements/ia/sitemap.md` |
| `design-ia` | Navigation model | `requirements/ia/navigation-model.md` |
| `design-ia` | RBAC matrix | `requirements/ia/rbac.md` |
| `design-ia` | Data dictionary (data at rest) | `requirements/ia/data-dictionary.md` |
| `design-ia` | Notification catalogue | `requirements/ia/notifications.md` |
| `design-ia` | Integration register (`INT-NN`) | `requirements/ia/integration-register.md` |
| `design-ia` | Data-flows (`DF-NN`; data in motion) | `requirements/ia/data-flows.md` |

> **Inputs (read-only):** `research/user-models/personas/` (directory), `research/user-models/behavioral-archetypes.md`,
> `research/{design-brief,value-framework,domain-glossary}.md`. **Hands off to:** Design's
> `design-canvas`, which aggregates these into `SPEC-<area>-<n>` specs.

## Gates

| Gate | Kind | Rule |
|---|---|---|
| Tech/UI-agnostic | hard | Journeys and stories name no screens, buttons, or UI patterns — the most important rule. |
| Every screen traces back | hard | No orphan screens in `screen-inventory.md`; each cites ≥1 story or task flow. |
| `Stories served` mandatory | hard | Required on every screen-inventory entry — the traceability junction. |
| Business rules have sources | hard | A sourceless rule is flagged as an assumption and validated before IA begins. |
| Exceptions registered + routed | hard | Every non-happy-path branch has an `EXC-NN` row; its user-visible outcome is a story AC `[EXC-NN]`, its mechanics stay in the register, and any `gap:spec` handling is an `OH-N` routed to an SSOT. |
| INVEST audit per story | hard | Every story file carries an INVEST audit; one failing Estimable/Testable is flagged not-build-ready, not passed through. |
| Cardinality (edges vs AC) | hard | Exception → AC; integration → `depends-on` edge; data-flow → `moves-data` edge. `[INT-NN]`/`[DF-NN]` never appear as AC — that would break the tech-agnostic rule. |
| Stable IDs + retire-don't-delete | hard | `DS-/BR-/EXC-/SCR-/NOTIF-/INT-/DF-` IDs are permanent; superseded artefacts are marked retired in place, never deleted or ID-reused. |
| Walking skeleton coverage | hard | Must touch every backbone activity; if it doesn't, it is a slice, not a skeleton. |
| Value-alignment check | soft | If `value-framework.md` exists, each journey/story/screen traces to a vision element / driver / lever. |
| Dependency / staleness | soft | Warn (don't block) on missing upstream; `scripts/sync-status` before each mode; re-process the delta. |

After producing or updating requirements, run the workspace scripts and flag stale downstream specs:

```bash
scripts/sync-status         # provenance/version staleness sweep over product-context
scripts/sync-traceability   # research → requirement → spec → code chain integrity
scripts/clawvault-index     # refresh the [[wikilink]] graph (DS-/BR-/EXC-/SCR-/NOTIF-/INT-/DF- backlinks)
```
