# Foundation Library

> **Design harness — continuous Figma design system** | Umbrella mode: `design-foundation-library`
>
> Sub-skills: `figma-tokens`, `figma-component`, `figma-parking-lot`, `figma-inventory`, `figma-audit`, `figma-docs`, `figma-library-mode`
>
> The Figma library is a continuous artefact. Bootstrap once from the visual + content direction.
> Then grow with every sprint as new components are needed and as designers discover gaps in their
> per-sprint work.

## Mental model

The Figma library is the *durable* design surface. Per-sprint Figma files (owned by
`design-screen-compose`) are *disposable* — scratch space for this sprint's screens. The library is
what persists, what publishes, and what every sprint consumes from.

Two phases mirror the lifecycle pattern of `design-research` and `design-governance`:

- **Phase A (Bootstrap)** — runs once, after `design-visual` and `design-content` complete. Creates
  the 3-file DLS architecture, sets up the full token system, scaffolds the parking-lot intake area.
- **Phase B (Continuous)** — runs throughout the lifecycle, triggered by new component needs surfaced
  from specs, from `figma-screen-compose` `[MISSING]` placeholders, or from designer-introduced
  overrides classified by `figma-handoff`.

This mode does not own per-sprint screen building — that is `design-screen-compose`. It owns the
*parts* (tokens, components, library files) that `design-screen-compose` *assembles*.

## This is the Figma side of the design system

This mode's **context-plane surface** — the style **guidance** (`FOUNDATION.md`) and the component/token
**inventory** — lives under `product-context/design/foundation-library/`. The token **values** do not:
they live in **Figma** (the visual source of truth) and in **code** (`product-codebase/src/design-system/`
— the DTCG source + Style-Dictionary build). Do not keep a hand-maintained value mirror in this plane,
and do not duplicate the code exports here — code lives only in `product-codebase`. The
**code-side mirror** — Style-Dictionary
tokens, coded components, Code Connect, the `figma-mapping.json` bridge — is the
**Develop harness's `design-component-library`** and is **out of this harness's scope**. This mode
*references* the bridge
and *triggers* the code mirror after publication; it never builds the code side, and Figma is always
the source of truth for that mirror, never the reverse.

## Position in the architecture

```
Foundation + content guidance ──► design-foundation-library Phase A (bootstrap)
                                        │ publishes
                                        ▼
                            ┌──────────────────────────┐
                            │ Foundation, Components,   │  ← consumed by design-screen-compose
                            │ Icons & Illustrations DLS │     (per-sprint instances)
                            └────────┬──────────────────┘
                                     │ publication / token revision triggers
                                     ▼
                            ┌──────────────────────────┐
                            │ design-component-library  │  ← DEVELOP harness, code-side mirror
                            │ (out of this scope)       │
                            └──────────────────────────┘

design-screen-compose intake ──► design-foundation-library Phase B (continuous)
designer-override intake ──────┘
```

## Phase A — Bootstrap (runs once)

Triggered by completion of `design-visual` and `design-content`.

### Inputs
- `product-context/design/foundation-library/FOUNDATION.md` — style guidance (colour/type/spacing rationale, token architecture); the visual truth is Figma, the values are code
- `product-context/design/content/terminology.md` — canonical labels, voice/tone (informs documentation pages)
- `product-context/design/governance/` — versioning, contribution rules, deprecation policy from `design-governance`

### Outputs
- **3-file DLS architecture published in Figma:** `Foundation – <Project> DLS`,
  `Icons & Illustrations – <Project> DLS`, `Components – <Project> DLS`.
- Full 3-level token system in Foundation (Primitives → Semantic → Component) across the 8 numbered
  variable collections (Colour Styles, Colour Tokens, Spacing, Typography, Icon Sizes, Radius, Stroke, Elevation).
- Parking-lot intake area scaffolded as the last page of the working file.
- `product-context/design/foundation-library/inventory.md` initialised with bootstrap entries.

### Workflow
1. **`figma-connect`** — establish the bridge.
2. **`figma-file-setup`** (DLS variant) — create the 3 DLS files if absent.
3. **`figma-tokens`** — build the full 3-level token system from the visual-language rationale.
4. **`figma-component`** (initial seed) — create the foundational component set (typography, button, input, layout primitives) needed for the first sprint.
5. **`figma-parking-lot`** — scaffold the intake area: the Parking Lot page, last in the working file.
6. **`figma-docs`** — create initial documentation pages for tokens and seed components.
7. **`figma-inventory`** — record bootstrap entries with `status: published`.

After Phase A publishes, **trigger the Develop harness's `design-component-library` Phase A** so the
code-side library can mirror the Figma library from day one. (You signal it; you do not build it.)

## Phase B — Continuous (no fixed cadence)

### Triggers
- A spec references a component not yet in the library.
- `figma-screen-compose` drops a `[MISSING]` placeholder and writes a `draft` inventory entry (`requested_by: design-screen-compose`).
- `figma-handoff` classifies a designer override as introducing a new component.
- A designer manually flags a component for promotion via the parking lot.
- A token revision is needed (palette extension, new spacing step).
- A library-reorganisation phase.

### Workflow
1. **`figma-connect`** — establish the bridge.
2. **Intake routing** — scan the inventory `draft` queue + parking lot. Triage each: **promote** / **defer** (needs more occurrences) / **reject** (one-off; document as `status: rejected`).
3. **`figma-tokens`** (if needed) — add or revise tokens before component creation.
4. **`figma-component`** — create or revise the component, bind to tokens, build variants.
5. **`figma-inventory`** — update lifecycle `draft` → `published`; record `triggering_screen` and `requested_by`.
6. **`figma-audit`** — run before any library-migration phase.
7. **`figma-docs`** — update documentation pages for changed components.
8. **`figma-library-mode`** — run only during library-reorganisation phases.

After any component publishes, **trigger `design-component-library` Phase B** so the code-side mirror
stays in sync.

## Parking lot — intake queue

The parking lot is the **visual intake surface**: the last page of the working file, where
finished components wait until `figma-library-mode` migrates them into the DLS files. It is where:
1. `figma-handoff` deposits unfamiliar nodes detected in sprint files;
2. designers manually park a node they want promoted;
3. `figma-screen-compose` `[MISSING]` placeholders surface as inventory `draft` entries that visually correspond to parked items.

Phase B triages the parking lot: items move parking lot → component creation → publication, or
parking lot → rejected (with reason).

## Token revision propagation

When `figma-tokens` revises a token value:
1. Bump the variable version in Foundation DLS.
2. Append an entry to `product-context/design/foundation-library/inventory.md` with `revision_reason`.
3. Trigger `design-component-library` Phase B (token sync).
4. `figma-audit` re-runs against affected components next session.
5. Notify `design-prototype` of pending visual drift.

## Rendering decisions go to Develop as context

Publication and token revisions already reach code through the triggers above, and a revised token
value reaches every component that uses the token var through the Style-Dictionary build. Neither
needs a ticket.

A foundation or pattern decision is different when it changes how code must render something,
beyond a value. Examples are a new token tier or collection, a binding rule (all spacing binds,
including zero), a layout model (the `parent → child → grandchild` tree), or a component's state
model. Code built before the decision is now wrong, and nothing in the token pipeline says so.

So **when such a decision is recorded,** in `FOUNDATION.md`, the inventory, or a library docs page,
file a `--kind context` handoff to Develop at the same moment, with `scripts/handoff file --to develop
--kind context`. It states what was decided, what it rules in or out for code, and which components or
tokens it touches. Say so when the decision is provisional. One decision is one handoff, filed when it
is recorded rather than batched at the end of the session.

The test is the base deciding rule ([`base/process/01-handoff.md`](../../base/process/01-handoff.md)):
file when existing code becomes wrong. A decision that only adds something code has not built yet, such
as a new component that will reach code through publication, needs no handoff.

## Component lifecycle

| State | Meaning |
|---|---|
| `draft` | Component need surfaced (intake or designer); not yet built |
| `staged` | In Parking Lot, awaiting audit |
| `audited` | Passed `figma-audit` |
| `published` | In the library; instantiable by `design-screen-compose` |
| `deprecated` | Slated for removal; new compositions should not use |
| `removed` | Decided not to keep; record retained (retire-don't-delete) |

`figma-inventory` tracks transitions; `design-lint` flags components stuck in `draft`/`staged` for >N days.

## Hard rules

- **The library is the durable artefact.** Sprint files are disposable — never store reusable components in them.
- **Every reusable element is a component** (`createComponent`, not `createFrame`).
- **Zero hardcoded values** in any library component.
- **Text styles bind, they don't hardcode.** Every text style binds its font family / weight / size
  to Typography variables (`fontFamily` + `font-weight` are STRING style-names; size is FLOAT) so the
  typeface, weight, and scale cascade from a single variable edit. Line-height / letter-spacing bind
  only when modelled as per-size **px** tokens — Figma resolves bound line/letter values as absolute
  pixels. See `figma-tokens` → *Binding text styles to variables*.
- **All library frames use auto-layout.**
- **All components bind only to tokens published in `Foundation – <Project> DLS`.**
- **Variable collections follow the 8 numbered convention** (06/07/08 reserved — 06 = Motion).
- **Token aliases follow the 3-level chain** (Component → Semantic → Primitive). Never raw values at semantic or component level.
- **Parking-lot items must have inventory entries** before promotion.
- **Library publication triggers `design-component-library`** — Figma is the source of truth for the code mirror, never the reverse.
- **A decision that changes how code renders fans out as context.** File a `--kind context` handoff to
  Develop when it is recorded. See [Rendering decisions go to Develop as context](#rendering-decisions-go-to-develop-as-context).

## Outputs

- 3 DLS files (published Figma libraries)
- `product-context/design/foundation-library/FOUNDATION.md` — style **guidance** (value-free); the token source of truth is Figma + code
- `product-context/design/foundation-library/inventory.md` — component & token lifecycle log
- `product-context/design/foundation-library/dls-references.md` — DLS file/page references
- Documentation pages within the Foundation DLS (token tables, usage guides)

## Sync workflow

```bash
scripts/sync-status          # staleness sweep over product-context
scripts/sync-traceability    # research → requirement → spec → code chain integrity
```

## Designer review checkpoints

| Where | What the designer does |
|---|---|
| End of Phase A | Approve the token system + foundational component set; sign off bootstrap |
| Phase B intake triage | Decide promote / defer / reject per parking-lot item |
| Token revision | Approve before propagation to the code mirror |
| Library migration phase | Approve before `figma-library-mode` reorganisation runs |
| Audit findings | Decide which violations to fix vs. accept |

## Relationship to neighbouring modes

| Mode | Relationship |
|---|---|
| `design-visual` | Upstream for Phase A — writes `FOUNDATION.md` style guidance; token values are set in Figma, not derived from prose |
| `design-content` | Hard upstream for Phase A — terminology informs docs and component TEXT defaults |
| `design-governance` | Lateral — reads the versioning/deprecation framework; feeds recurring-pattern signals back |
| `design-canvas` | Lateral — specs reference library components; absence triggers Phase B intake |
| `design-screen-compose` | Hard downstream consumer — sprint files instantiate from this library; missing-component placeholders route back via intake |
| `design-component-library` (Develop) | Direct downstream — publication/token revision triggers code-side sync; **out of this harness's scope** |
| `design-prototype` | Indirect downstream — prototype consumes the code mirror |
| `figma-handoff` | Lateral — classifies designer overrides; routes unfamiliar nodes to the parking lot |
| `design-lint` | Cross-cutting — flags stuck lifecycle states, untokenised library values, code-mirror parity gaps |
| `design-query` | Cross-cutting — library + inventory join the queryable corpus |

## Triggers

- `design-visual` + `design-content` complete (first time) → Phase A
- Phase A complete → trigger `design-component-library` Phase A
- A spec or `figma-screen-compose` `[MISSING]` queues a component → Phase B intake
- `figma-handoff` classifies a designer override as a new component → Phase B intake
- Token revision needed → Phase B
- Component publishes → trigger `design-component-library` Phase B
- A foundation or pattern decision changes how code must render something → `--kind context`
  handoff to Develop, filed when the decision is recorded
- Library-reorganisation phase scheduled → Phase B with `figma-library-mode`

## Figma MCP options

Phase A and Phase B both use the **figma-console plugin MCP** (full Plugin API) for all library
construction. The Design harness wires it in both agent adapters through
`scripts/mcp/figma-console-mcp`; `figma-connect` Step 0 diagnoses a server that did not start. The
official Figma MCP (REST-based, read-only) is not wired by any harness; it is an optional add-on for
Code Connect in `design-component-library` (Develop harness), not used by this mode.

## Shared Figma API constraints

All `figma-*` sub-skills reference `skills/_figma-api-rules.md`.
