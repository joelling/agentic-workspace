---
name: design-foundation-library
description: >
  Umbrella orchestrator for the Figma-side design system — the durable design surface that every
  sprint consumes from. Builds and grows the 3-file DLS architecture (Foundation, Icons &
  Illustrations, Components), the 3-level token system, and the component inventory; sequences the
  figma-tokens / figma-component / figma-parking-lot / figma-inventory / figma-audit / figma-docs /
  figma-library-mode sub-skills. Two-phase: Phase A bootstraps once from the visual + content
  direction; Phase B grows continuously as components are needed. Triggers on: "design system",
  "design library", "foundation library", "set up tokens", "build the component library",
  "publish the library", "DLS", "bootstrap the design system", "token system", "library mode", or
  whenever the durable Figma design surface needs building or extending. Records token
  source-of-truth notes, DLS references, and the inventory into
  product-context/design/foundation-library/.
---

# Foundation Library — the durable Figma design system (umbrella)

> **Write-scope.** This mode and its sub-skills write only to
> `product-context/design/foundation-library/`, the Figma-side design-system source of truth.
> **DLS** stands for Design Language System. That directory holds DLS file/page references,
> token source-of-truth notes, and the component inventory. This is the **Figma side** of the
> design system.
>
> The **code-side mirror** is out of scope here. It covers Style-Dictionary tokens, coded
> components, Code Connect and `figma-mapping.json`, and it belongs to the Develop harness's
> `design-component-library`. This umbrella references the bridge and triggers the code mirror;
> it does not build it. `research/` and `requirements/` are read-only.

> **MCP note.** All library construction runs Figma writes through the figma-console plugin
> MCP, meaning the tools from the `figma-console` MCP server and the full Plugin API. The
> Design harness wires that server in its adapters. If its tools are absent, run
> `figma-connect` Step 0 first.

## Mental model

The Figma library is the **durable** design surface. Per-sprint working files, owned by
`design-screen-compose`, are **disposable** scratch space. The library is what persists, what
publishes, and what every sprint consumes from. This mode owns the parts: tokens, components
and library files. `design-screen-compose` assembles them.

Two phases mirror the lifecycle pattern of the research and governance craft modes:

- **Phase A (Bootstrap)** — runs once, after the visual + content direction is set
  (`design-visual`, `design-content` craft modes). Creates the 3-file DLS architecture, the full
  token system, and the parking-lot intake area.
- **Phase B (Continuous)** — runs throughout the lifecycle, triggered by component need surfaced
  from specs, from `design-screen-compose` `[MISSING]` placeholders, or from designer overrides
  classified by `figma-handoff`.

The **parking lot** is the visual intake surface: the last page of the working file, where
finished components wait until Phase B triages them and `figma-library-mode` migrates them into
the DLS files.

## Position in the architecture

```
visual + content direction ──► design-foundation-library Phase A (bootstrap)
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
                            │ (out of this scope)       │     (Style Dictionary, Code Connect)
                            └──────────────────────────┘

design-screen-compose intake ──► design-foundation-library Phase B (continuous)
designer-override intake ──────┘
```

## The 3-file DLS architecture

| File | Name pattern | Holds |
|---|---|---|
| **Foundation** | `Foundation – <Project> DLS` | All variables, styles; colour/grid/typography/spacing/radius/stroke/elevation/motion docs |
| **Icons & Illustrations** | `Icons & Illustrations – <Project> DLS` | Icon sets, illustration assets |
| **Components** | `Components – <Project> DLS` | UI components (atoms → templates) |

`<Project>` is a generic placeholder. Substitute the engagement name. The 3-file structure is
the convention; the bracket text is not.

There is one source of truth for tokens. Variables live in Foundation DLS only. The Components
and Icons files consume Foundation as an enabled library, and working files enable all three.

## Phase A — Bootstrap (runs once)

### Workflow

1. **`figma-connect`** — establish the bridge.
2. **`figma-file-setup`** (DLS variant) — create the 3 DLS files if absent, with the page structure.
3. **`figma-tokens`** — build the full 3-level token system (Primitives → Semantic → Component)
   across the 8 numbered variable collections, from the visual-language rationale.
4. **`figma-component`** (initial seed) — create the foundational component set (typography, button,
   input, layout primitives) needed for the first sprint.
5. **`figma-parking-lot`** — scaffold the intake area: the Parking Lot page, last in the working file.
6. **`figma-docs`** — create initial documentation pages for tokens and seed components.
7. **`figma-inventory`** — record bootstrap entries with `status: published`.

After Phase A publishes, trigger the Develop harness's `design-component-library` Phase A so the
code-side library can mirror the Figma library from day one. You signal it; you do not build it.

## Phase B — Continuous (no fixed cadence)

### Triggers

- A spec / canvas brief references a component not yet in the library.
- `design-screen-compose` drops a `[MISSING]` placeholder and writes a `draft` inventory row
  (`requested_by: design-screen-compose`).
- `figma-handoff` classifies a designer override as introducing a new component.
- A designer manually flags a component for promotion via the parking lot.
- A token revision is needed (palette extension, new spacing step).
- A library reorganisation phase.

### Workflow

1. **`figma-connect`** — establish the bridge.
2. **Intake routing** — scan the inventory `draft` queue and the parking lot. Triage each:
   **promote** / **defer** (needs more occurrences) / **reject** (one-off; record
   `status: rejected`).
3. **`figma-tokens`** (if needed) — add or revise tokens before component creation.
4. **`figma-component`** — create or revise the component, bind to tokens, build variants.
5. **`figma-inventory`** — update lifecycle `draft` → `published`; record `triggering_screen` and
   `requested_by`.
6. **`figma-audit`** — run before any library-migration phase.
7. **`figma-docs`** — update documentation pages for changed components.
8. **`figma-library-mode`** — run only during library-reorganisation phases.

After any component publishes, trigger `design-component-library` Phase B so the code-side
mirror stays in sync. Figma is the source of truth for the code mirror, never the reverse.

## Rendering decisions go to Develop as context

Publication and token revisions already reach code through the triggers above. A revised token value
reaches every component that uses the token var through the Style-Dictionary build, so neither needs
a ticket.

Some foundation or pattern decisions change how code must render something beyond a value: a new
token tier or collection, a binding rule (all spacing binds, including zero), a layout model (the
`parent → child → grandchild` tree), or a component's state model. Code built before the decision is
now wrong, and nothing in the token pipeline says so.

When you record such a decision, in `FOUNDATION.md`, the inventory, or a library docs page, file a
handoff to Develop at the same moment:
`scripts/handoff file --to develop --kind context --what "<decision>; rules out <what>; touches <components or tokens>"`.
Say so when the decision is provisional. File one handoff per decision as it is recorded, never a
batch at the end of the session, because a session that batches tends to end before it files.

Do not file for a decision that only adds something code has not built yet, such as a new component
that reaches code through publication. That is the base deciding rule in
`harnesses/base/process/01-handoff.md`: file when existing code becomes wrong.

## Component lifecycle

```
draft → staged → audited → published → deprecated → removed
```

`figma-inventory` tracks transitions. `design-lint` flags components stuck in `draft` or
`staged` past threshold.

A `removed` row is the inventory equivalent of the workspace **retire-don't-delete** rule. The
record is preserved, the ID is never reused, and other artefacts may still cite the asset.

## Create — paths & provenance

| Output | Create-path |
|---|---|
| Component & token inventory | `product-context/design/foundation-library/inventory.md` |
| Token source-of-truth notes | `product-context/design/foundation-library/token-notes.md` |
| DLS file/page references | `product-context/design/foundation-library/dls-references.md` |
| Figma↔code bridge reference | `product-context/design/foundation-library/figma-mapping-ref.md` (points at the Develop-owned `figma-mapping.json`; this mode does not build it) |

The inventory and notes carry a provenance header:

```
<!-- artifact: product-context/design/foundation-library/inventory.md | mode: figma-inventory | updated: <DATE> | evidence: visual-language.md@vN -->
```

Create parent dirs on first write. **Never write outside `product-context/design/**`**. The
code-side library is Develop's: signal it, do not write it.

## Hard rules (inherited by every sub-skill)

- **The library is the durable artifact.** Working and sprint files are disposable. Never store
  reusable components in them.
- **Every reusable element is a component** (`createComponent`, not `createFrame`).
- **Zero hardcoded values** in any library component.
- **All library frames use auto-layout.**
- **All components bind only to tokens published in `Foundation – <Project> DLS`.**
- **Variable collections follow the 8 numbered convention** (Colour Styles, Colour Tokens, Spacing,
  Typography, Icon Sizes, Radius, Stroke, Elevation; 06/07/08 reserved, 06 = Motion).
- **Token aliases follow the 3-level chain** (Component → Semantic → Primitive). Never use raw
  values at semantic or component level.
- **Only published-library instances propagate downstream.** Hidden components, meaning those
  with a `.` prefix, do not receive library updates.
- **Library publication triggers the code mirror** (`design-component-library` Phase B). Figma is
  the source of truth, never the reverse.
- **A decision that changes how code renders fans out as context.** File a `--kind context`
  handoff to Develop when the decision is recorded.

## Designer review checkpoints

| Where | What the designer does |
|---|---|
| End of Phase A | Approve token system + foundational component set; sign off bootstrap |
| Phase B intake triage | Decide promote / defer / reject per parking-lot item |
| Token revision | Approve before propagation to the code mirror |
| Library migration phase | Approve before `figma-library-mode` reorganisation runs |
| Audit findings | Decide which violations to fix vs. accept |

## Relationship to neighbouring modes

| Mode | Relationship |
|---|---|
| `design-visual` | Hard upstream for Phase A — colour/typography/spacing rationale becomes tokens |
| `design-content` | Hard upstream for Phase A — terminology informs docs and component TEXT defaults |
| `design-governance` | Lateral — reads the versioning/deprecation framework; feeds recurring-pattern signals back |
| `design-canvas` | Lateral — specs reference library components; absence triggers Phase B intake |
| `design-screen-compose` | Hard downstream consumer — working files instantiate from this library; missing-component placeholders route back via intake |
| `design-component-library` (Develop) | Direct downstream — every publication / token revision triggers code-side sync; **out of this harness's write-scope** |
| `design-prototype` | Indirect downstream — prototype consumes the code mirror |
| `design-lint` | Cross-cutting — flags stuck lifecycle states and untokenised values |
| `design-query` | Cross-cutting — library + inventory join the queryable corpus |
