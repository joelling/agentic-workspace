# Design — method index

> **Design role** · spans the **solution** diamond (diverge → converge). Method index for this role.
> Read-only reference; the per-mode chapters ([07-interaction](07-interaction.md) …
> [17-foundation-library](17-foundation-library.md)) are the deep SSOTs. Change any chapter through
> the `workflow-update` skill, which propagates to the SKILL.md files.

## Place in the double-diamond

Design **turns requirements into specs** — the per-screen contracts that drive code — and the design
artefacts that accompany them. It diverges (interaction, visual, content, a11y exploration) then
converges (the canvas brief / spec), and runs the Figma library + composition execution.

```
research/ (Discovery)  →  requirements/ (Definition)  →  specs/ + design/ (you)  →  product-codebase/ (Develop)
```

**Write-scope: `product-context/specs/` and `product-context/design/`.** `research/` and
`requirements/` are **read-only**. You do not write `product-codebase/` — Develop does, once a spec
is approved.

> **The traceability rule (enforced).** A spec must cite its upstream requirement(s). If you cannot
> trace a spec to a requirement, **flag the gap rather than inventing one.**

## Modes

Grouped by the work they do; all write inside the Design write-scope unless noted.

**Craft layer — design exploration (→ `product-context/design/`):**

| Mode | Produces |
|---|---|
| `design-interaction` | Interaction model, state inventory, behavioural specs (given/when/then), error strategy. |
| `design-visual` | Foundation **style guidance** — colour/typography/spacing rationale (value-free; the visual truth is Figma, the values are code). |
| `design-content` | Content strategy — voice & tone, terminology, microcopy patterns, content templates. |
| `design-accessibility` | Accessibility requirements, WCAG AA patterns, ARIA application, keyboard-nav plan, contrast audit. |
| `design-research` | **Evaluative** research: Phase A scenario scripts + test plan; Phase B findings (`RF-NNN`), persona/story increment flags, governance input. |
| `design-validation` | Heuristic evaluation (the classic 10 usability heuristics), cognitive walkthroughs, usability test plans, post-build review checklists. |
| `design-governance` | Design principles (`GP-NNN`) and patterns (`PA-NNN`), versioning, contribution + deprecation policy. |

**System architecture (spec-plane, skill-carried):**

| Mode | Produces |
|---|---|
| `design-architecture` | Governs the **architecture family** — `specs/architecture/`: `INDEX.md` + **stack · data · runtime · security · operations · quality** — as the **concrete technical layer**, **sharded by concern from day 0** and grown, never a single file that must later be split (`scaffold-context` seeds the family whole at project birth). Owns the concrete provider bindings the `INT-NN` register points at (`Binds to: architecture/<concern>.md §INT-NN`), the offline-write + idempotency contracts, a one-screen topology map, `ADR-` references, and **designed-but-unshipped subsystem design** (status-tagged — the SSOT until the code lands). Mirrors of a richer SSOT evict via `/handoff`. **Anchors never encode position.** `snapshot-slice` pins every `.md` under `specs/architecture/` per freeze. Its **decompose** path (Mode B) is **legacy only** — a one-time migration for an inherited monolith. **Skill-carried:** its [SKILL.md](../skills/design-architecture/SKILL.md) is the SSOT — no `process/` chapter, like the base coordination modes. |

**Synthesis & the Develop loop:**

| Mode | Produces |
|---|---|
| `design-canvas` | The per-screen **spec** (`SPEC-<area>-<n>`, → `product-context/specs/`) — a thin, Figma-*referencing* contract (behaviour/AC/a11y/offline; visual points to the frame); maintains the `figma-readiness` index; also the per-slice **sprint manifest** (a frozen transitive closure over the requirement FK graph). Heads the Develop loop; Figma-first (human designs) and AI-compose are **peer paths**. |
| `design-wireframe` | Clickable ASCII/HTML wireframes for structural validation before Figma. |
| `design-screen-compose` | Umbrella for the per-sprint Figma pipeline — composes screens from published components per spec; writes append-only composition logs. |
| `design-prototype` | The coded/interactive prototype + manifest + drift log. |

**Figma library (continuous):**

| Mode | Produces |
|---|---|
| `design-foundation-library` | Umbrella for the continuous Figma design system (the 3-file DLS) — tokens, components, inventory, docs, audits, library migration. |

Cross-cutting modes (`design-lint`, `design-conformance`, `design-query`, `grilling`, `quality-loop`,
`workflow-update`, plus the `handoff` queue) ride above the role split —
see [base/process/00-cross-cutting.md](../../base/process/00-cross-cutting.md). Figma-mechanical
audits live in `figma-audit`; usability heuristics in `design-validation`; cross-role semantic health
in `design-lint`. Run all three before a library migration; don't duplicate their work.

## Operational lens — Ingest / Query / Lint

Every Design mode is **Ingest** (produces authoritative artefacts), except the three base modes:
**Query** (`design-query`) and **Lint** (`design-lint`) span all roles, and `figma-audit` is a
Figma-mechanical lint specific to this role. Run `design-lint` before entering the Figma/Develop
loop and after any research or governance synthesis.

## Pipeline & ordering

Craft modes are largely parallel and re-enterable; the Develop loop is strictly sequential.

1. **Craft** — `design-interaction`, `design-visual`, `design-content`, `design-accessibility`
   develop the design language from requirements + research. `design-governance` Phase A initialises
   the design system; `design-research` Phase A writes test instruments before build.
2. **Foundation library bootstrap** — once `design-visual` + `design-content` stabilise,
   `design-foundation-library` Phase A builds the Figma DLS. **HARD GATE before any per-sprint
   composition.**
3. **Develop loop (per sprint):**
   `design-canvas` (spec) → `design-wireframe` → `design-screen-compose` → `design-prototype`.
   A screen reaches Figma by **either of two peer paths** — a designer builds it directly (Figma-first,
   which `design-canvas` indexes via its readiness handshake), or `design-screen-compose` assembles it
   from the spec. Neither is privileged; the designer chooses per screen. Two spec granularities meet
   here: the per-slice **sprint manifest** (a frozen transitive closure over the requirement FK graph
   — see [13-canvas](13-canvas.md); produced by [`/spec-now`](../commands/spec-now.md))
   *selects and freezes*; the per-screen **specs** are its leaves. `design-screen-compose`'s unit of
   work is the sprint, so the manifest is the object that unit consumes.
4. **Evaluate & learn** — `design-validation` and `design-research` Phase B feed findings back;
   `design-governance` Phase B elevates recurring patterns to principles.

### Develop-loop sync (asymmetric)

The spec is authoritative for **intent**. The loop Spec ↔ Figma ↔ Prototype is bidirectional but
asymmetric: **Spec → Figma** auto-syncs trivial changes (content, state add/remove); **Figma → Spec**
(via a composition log) **always requires designer approval** — proposed edits are written as a
commented-out block at the end of the spec, never auto-applied. Rationale: the composition log is
*evidence*; the spec is *intent*.

### Per-sprint Figma composition order (`design-screen-compose` umbrella)

`figma-connect` (always first — **hard gate**, connection must be healthy) → `figma-handoff` (detect
designer changes; route new components to the foundation-library parking lot) → `figma-file-setup`
(one file per sprint, pages per requirement area) → `figma-page-setup` (auto-layout
Header/Content/Footer frames) → `figma-screen-compose` (Plan → designer review → Execute, per
screen). Missing components never block: drop a `[MISSING]` placeholder + file a `draft` intake entry.

### Foundation-library sub-skills

`figma-tokens` (3-level token system) · `figma-component` (component creation workflow) ·
`figma-inventory` (the lifecycle ledger) · `figma-parking-lot` (intake staging) · `figma-audit`
(mechanical health check) · `figma-docs` (DLS documentation) · `figma-library-mode` (migration to
published library files).

### Key trigger rules (distilled)

- **Recording a concrete provider binding / offline-write policy, or a concern file that has grown
  into a catch-all** → `design-architecture` Mode A (route the fact by the question it answers, then
  evict any mirror — schema/INT/DF/decisions — to its real home via `/handoff`). An inherited
  monolithic `specs/ARCHITECTURE.md` is the one trigger for Mode B, run once.
- **Defining how screens behave** → `design-interaction`; **visual direction** → `design-visual`;
  **labels/microcopy** → `design-content`; **accessibility** → `design-accessibility`.
- **Test plan + scenarios before build** → `design-research` Phase A. **Usability results need
  synthesis / persona confidence update** → `design-research` Phase B.
- **Heuristic/usability evaluation of the design** → `design-validation`.
- **Codifying principles or patterns** → `design-governance` Phase B (needs ≥3 independent sources;
  never codify a principle on fewer).
- **Ready to build (per sprint)** → `design-canvas` → `design-wireframe` → `design-screen-compose`
  → `design-prototype`.
- **Snapshot the next slice for implementation** → [`/spec-now`](../commands/spec-now.md):
  gate on `figma-readiness` + EXC/INT/DF resolution, then freeze `SPRINT-<slice>`.
- **A designer says screens are ready in Figma** → `design-canvas` readiness handshake — verify via
  the figma-console bridge, set `figma-readiness` on the `screen-inventory.md` row (shared-write).
- **Tier-3 craft stabilised (visual + content + interaction + a11y first-pass)** →
  `design-foundation-library` Phase A. **HARD GATE** before per-sprint composition.
- **Foundation library published / token revised** → triggers the Develop harness's
  `design-component-library` (code-side mirror) — **SOFT GATE**; prototype falls back if skipped.
- **Blank Figma file / any UI element being built** → `figma-file-setup` / `figma-component`, never
  raw `figma_execute`.
- **A new persona is needed for a screen** → **HARD BLOCK**; Discovery must run first (see the
  canvas-first depth-of-reach matrix in [13-canvas](13-canvas.md)).

### AC tag vocabulary (shared with Definition)

One vocabulary across the seam. Story-origin AC bullets carried from the story map stay **untagged**.
Bullets added or enriched here **append** an origin tag: `[BR-NN]`/`[EXC-NN]`/`[NOTIF-NNN]` originate
in Definition; `[STATE]`, `[BEHAVIOR]`, `[A11Y]`, `[SPEC]` (gap surfaced during spec synthesis), and
`[CANVAS]` (decision captured during a canvas-first sketch) are appended here. Tags are in-line
references resolved by reading the owning file — never copies of its text.

> **Cardinality across the register seam.** These register FKs attach to a story at different
> altitudes — only one becomes an AC: an **exception**'s user-visible outcome → an acceptance
> criterion, keyed `[EXC-NN]` (mechanics stay in the exception register); an **integration** → a
> *dependency edge* (`depends-on INT-NN`), never an AC; a **data-flow** → an *entity reference*
> (`moves-data DF-NN`), never an AC. This keeps the story spine tech-agnostic while making a story's
> real dependencies walkable for the sprint snapshot.
>
> **Resolving a register FK.** Each edge resolves to its owning analysis — a **dedicated register
> where one exists**, else the **inline carrier** (`[EXC]` → the process-flow *Decision nodes &
> exception paths* table; `moves-data(DF)` → the data-dictionary `FLD-` rows + `architecture/data.md`),
> else an explicit **`INT: none`** where the product has no external edge. The readiness gate is on
> the *analysis*, not on a file of a given name; a declared `N/A` is a resolution, a silent absence is not.

## Where outputs land

| Mode | Output | Create-path |
|---|---|---|
| `design-interaction` | Interaction model, states, behaviour, error strategy | `product-context/design/interaction/` |
| `design-visual` | Foundation **style guidance** (brand + colour/type/spacing rationale, value-free) | `product-context/design/foundation-library/FOUNDATION.md` |
| `design-content` | Voice & tone, terminology, microcopy, templates | `product-context/design/content/` |
| `design-accessibility` | Requirements, contrast audit, ARIA, keyboard plan, SR specs | `product-context/design/accessibility/` |
| `design-research` | Scenario scripts, test plan (A); findings, increment flags, governance input (B) | `product-context/design/research/` |
| `design-validation` | Heuristic evaluation, test plan, scenarios, review checklist | `product-context/design/research/` |
| `design-governance` | Principles, patterns, versioning, contribution/deprecation policy | `product-context/design/governance/` |
| `design-architecture` | The architecture family, sharded by concern from day 0 (provider bindings keyed `§INT-NN`, offline/idempotency contracts, topology map, ADR refs, status-tagged unshipped design); mirrors evict via `/handoff` | `product-context/specs/architecture/INDEX.md` + `<concern>.md` (stack · data · runtime · security · operations · quality) |
| `design-canvas` | Per-screen spec; sprint manifest; the `figma-readiness` index (shared-write on `screen-inventory.md` rows) | `product-context/specs/SPEC-<area>-<n>.md`, `SPRINT-<slice>.md` |
| `design-wireframe` | Wireframes + feedback rounds | `product-context/design/wireframes/` |
| `design-screen-compose` | Composition logs (+ inventory `draft` rows; commented spec proposals) | `product-context/design/figma/composition-logs/<SCR-NNN>_composition-log.md` |
| `design-prototype` | Prototype, manifest, drift log | `product-context/design/prototype/` |
| `design-foundation-library` | Inventory, token notes, DLS references | `product-context/design/foundation-library/` |

> **Inputs (read-only):** `requirements/**` and `research/**` — notably
> `research/user-models/personas/` (directory) and `research/user-models/behavioral-archetypes.md`.
> **Research-routed inputs from Discovery** (routing gate → Research) land at
> `product-context/design/research/` (`design-research`'s create-path) — the agreed hand-off target.
> **Hands off to:** Develop's `design-component-library`, which mirrors the published Figma library
> into `product-codebase/src/design-system/` under a spec.

## Validation: two modes, one chapter

[Chapter 11 (Validation)](11-validation.md) covers **both** evaluative modes, kept distinct:

- **`design-validation`** — heuristic evaluation, walkthroughs, usability test plans, post-build
  review checklists. Runs at any point on whatever artefacts exist.
- **`design-research`** — two-phase: Phase A writes scenario scripts + a test plan before build;
  Phase B synthesises completed results into findings (`RF-NNN`) and feeds governance. **Never
  codifies principles** — that is governance's job.

Both write to `product-context/design/research/` with distinct file names (`validation-test-plan.md`
vs `test-plan.md`); both skills exist under `skills/`.

## Gates

| Gate | Kind | Rule |
|---|---|---|
| Canvas dependencies | soft | Only the **requirement citation** is non-negotiable (see *Spec traceability*). Interaction model, content terminology, and visual **enrich** the spec and are noted-if-thin, never a block — visual truth is Figma (the spec points to the frame), values are code. When built Figma frames realise the screens (`figma-readiness: ready`), the interaction/content/a11y contract is **reverse-derived** from the realised design (honour the variance log). Only a genuinely un-realised *and* un-prototyped screen with a thin input is a real gap — flag it, don't fabricate. |
| Spec traceability | hard | Every spec cites its upstream requirement(s); untraceable screen → flag the gap, classify with the depth-of-reach matrix. |
| Human approval of specs | hard | A human approves a new/changed spec; drafts stay `status: draft`; the agent never self-ratifies a contract. |
| Sprint-snapshot coverage | hard | A frozen sprint closure flags a pulled story **not build-ready** when either its EXC/INT/DF analysis cannot be **resolved** — register row, inline process-flow exception table, data-dictionary coverage, or a declared `INT: none` — **or** a screen it renders on is not `figma-readiness: ready`; absence must be declared, not merely missing. Later-slice fixes are excluded, not silently pulled. |
| Offline-write classification | hard | Every mutating operation a spec sanctions is classed unconditional (queue) / refusable (block); idempotency of side-effecting writes is required regardless (status-gate else client key). |
| Architecture family stays clean | soft | `design-architecture`: each concern file owns only doctrine, concrete bindings, the offline/idempotency contracts and status-tagged unshipped design; schema/endpoint/decision **mirrors** are evicted to their richer SSOT via `/handoff`. Route each fact by the question it answers — **partition by concern, never by feature**; a subsystem is never a file (it gets a status-tagged `§` in each concern it touches). Split a concern only when it outgrows its file, and say so in the INDEX concern map. `design-lint` flags sprawl and positional anchors. |
| `figma-connect` healthy | hard | No composition until the plugin connection is confirmed healthy. |
| Foundation library before composition | hard | `design-foundation-library` Phase A must complete before per-sprint `design-screen-compose`. |
| Governance evidence | hard | Never codify a `GP-NNN` principle on fewer than 3 independent sources. |
| New persona during canvas-first | hard (boundary) | HARD BLOCK — Discovery must run first; deeper gaps are hand-offs (propose; the owning role writes). |
| Code-side mirror | soft | Foundation-library publication triggers Develop's `design-component-library`; prototype falls back if it is skipped. |
| Wireframe review | soft | Warn before composing a screen whose wireframe review is absent/pending. |
| Staleness sweep | soft | `scripts/sync-status` before authoring; a spec draws on upstream, so any change can affect it. |

After producing or updating artefacts, run the workspace scripts:

```bash
scripts/sync-status          # provenance/version staleness sweep over product-context
scripts/sync-traceability    # research → requirement → spec → code chain integrity
scripts/sync-composition     # composition log ↔ spec ↔ inventory (screen-compose)
scripts/clawvault-index      # refresh the [[wikilink]] graph (SPEC-/RF-/GP-/CMP- backlinks)
scripts/snapshot-slice       # (forthcoming) freeze a release slice into a sprint manifest — the
                             # transitive FK closure + a coverage audit; until it lands, fill
                             # design-canvas/templates/sprint-manifest.tpl.md by hand (procedure in 13-canvas)
```

## Tools (Figma MCP)

Two complementary Figma servers, used by different modes:

- **Official Figma MCP** — wired in this harness's `.mcp.json` (`figma-developer-mcp`, REST-based,
  read-only). Used for Dev-Mode reads and Code Connect generation (the latter in Develop's
  `design-component-library`). Prefer the **local** Figma Dev-Mode server for sensitive client data —
  a remote/cloud server is data egress on regulated accounts.
- **figma-console plugin MCP** (tools from the `figma-console` MCP server) — the **write-capable** Plugin API path that
  every `figma-*` execution skill (composition, foundation-library) needs. It is **not** in the
  harness `.mcp.json`; it must be connected at the **MCP-host level** (Figma Desktop + the Desktop
  Bridge plugin). The `figma-connect` skill is always-first in any Figma session: it diagnoses and
  fixes this wiring before any write.
