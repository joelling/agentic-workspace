---
name: design-governance
description: >
  Two-phase governance mode. Phase A (init): establishes the design-system framework — versioning
  scheme, contribution guidelines, deprecation policy, naming authority — from templates; runs once
  after visual language is set. Phase B (synthesis): periodically reads accumulated design decisions
  (validation findings, audit violations, spec/brief patterns, designer overrides) and codifies
  implicit conventions as explicit design principles, elevates recurring patterns, refines quality
  gates. Creates artefacts into product-context/design/governance/. Triggers on: "governance",
  "design system versioning", "contribution guide", "deprecation", "component lifecycle", "naming
  authority", "design principles", "what patterns have we established", "codify conventions",
  "principle audit".
---

# Design System Governance — framework + living synthesis

> **Write-scope.** This mode writes only to `product-context/design/governance/`.

## The two phases

**Phase A** is initialisation. It runs once, after the visual language is set. It establishes the
framework: the versioning scheme, the contribution guidelines, the deprecation policy, and the
naming authority.

**Phase B** is synthesis. It runs periodically. It reads the design decisions that have accumulated
since the last run, then turns implicit conventions into explicit principles.

## Where decisions land

This mode produces two kinds of numbered artefact. A **principle** carries a `GP-NNN` id and states
a convention the project has settled into. A **pattern** carries a `PA-NNN` id and names a recurring
structure worth reusing.

Both are **method scaffolding**. That means they sit underneath the workspace's own `SPEC-` and
`ADR-` chain rather than replacing it.

A decision with rationale is a different thing from a principle. It is a single ruling somebody made
for a stated reason, such as a naming-authority ruling or a breaking-change policy. That belongs in
an `ADR-<n>` in `product-context/decisions/`.

That directory is **shared-write**, meaning no single role owns it. It is not part of Design's
write-scope. So codify the recurring convention here, propose the ADR, and let the ADR be recorded
through the normal decision flow.

## Dependency check

### Phase A

Both inputs are soft. Warn if one is missing, then carry on.

| Input | What governance needs it for |
|---|---|
| `product-context/design/foundation-library/FOUNDATION.md` | the style-guidance rules that governance enforces |
| component inventory, from Figma or from design artefacts | the naming-authority categories |

### Phase B

These are the synthesis sources. Report which ones are available, then proceed with whatever exists.

- `product-context/design/research/heuristic-evaluation.md`, across all runs.
- `product-context/design/research/research-findings.md`. Read the `RF-NNN` findings recorded since
  the last synthesis. These are evaluative evidence, meaning evidence about whether a design works.
- `research/studies/STU-NNN_*/study-outcome.md`. This is the **discovery evidence stream**, and it
  is read-only here. The confirmed and overturned hypotheses of concluded studies feed codification
  alongside `RF-NNN`. Discovery answers why a pattern exists. Research answers whether it works.
  Both contribute.
- `figma-audit` findings, plus the changes `figma-handoff` has detected since the last synthesis.
- `product-context/specs/`, meaning all specs, which are the spec-shaped canvas briefs. Look for
  component and layout patterns that recur across 3 or more specs.
- `product-context/design/interaction/interaction-model.md`. Look for patterns assigned to 4 or more
  screens.
- `product-context/design/governance/changelog.md`. Look at what keeps changing.
- `figma-screen-compose` Phase A pattern reports. Treat these as template-promotion candidates.
- Clusters of `draft` inventory entries requesting the same component. Treat these as a
  design-system roadmap signal.

## Step 0 — ground and check staleness

- **Phase A, on the first run.** If `versioning.md` already exists then governance is already
  initialised. Confirm whether this is really a Phase B run, or a targeted update instead. Note
  which inputs are available, then proceed.
- **Phase B.** Check `principle-audit.md` for the date of the last run. If fewer than 3 new specs
  have accumulated, and no new validation or audit has landed either, report that and exit. Report
  the accumulation scope before anything else.
- **Either phase.** Run `scripts/sync-status`. Bump the provenance on every output you changed.

## Workflow — Phase A: init

### Step 1 — copy the framework templates

Copy each template to its output path. Skip any whose output already exists.

| Template | Output |
|---|---|
| `templates/versioning.tpl.md` | `product-context/design/governance/versioning.md` |
| `templates/contribution-guide.tpl.md` | `product-context/design/governance/contribution-guide.md` |
| `templates/deprecation-policy.tpl.md` | `product-context/design/governance/deprecation-policy.md` |
| `templates/design-principles.tpl.md` | `product-context/design/governance/design-principles.md` |

A changelog is not among them. The component changelog lives with the **Develop** role's
design-system code. Governance refers to that changelog but does not own one in the context plane.

### Step 2 — customize the project decisions

Fill in the PROJECT-SPECIFIC sections. There are five of them.

- **Naming authority.** The scheme is Category/ComponentName, derived from the component inventory.
- **Quality gate.** Record which `design-visual` rules are enforced at contribution time. Add the
  non-negotiables alongside them: zero hardcoded values, auto-layout, components-not-frames, all
  states represented, and a11y patterns applied.
- **Approval roles.**
- **Sunset timeline.**
- **Migration-support commitment.**

### Step 3 — initialize the principles file

`design-principles.md` is empty after the copy. Add the initialization date and stop there.
Principles are populated by Phase B, not on day one.

## Workflow — Phase B: synthesis

0. **Scope the accumulation.** Check `principle-audit.md`. If the accumulation is insufficient,
   meaning fewer than 3 specs and no new validation or audit, report that and exit.

1. **Scan the sources.** Extract the signals from each one: heuristic findings at severity 2 or
   above; audit violation types appearing 3 or more times; element types that are consistently
   overridden; components and layouts recurring across 3 or more specs; interaction patterns
   appearing in 4 or more screens; churn in the changelog.

2. **Extract the implicit conventions.** A pattern needs 3 or more independent sources before you
   may codify it. Classify each candidate into one of four buckets:

   | Classification | What it means |
   |---|---|
   | READY TO CODIFY | it has the evidence, so codify it in step 3 |
   | NEEDS MORE EVIDENCE | it falls short of 3 independent sources |
   | ALREADY CODIFIED | a principle covers it, so update that principle's evidence |
   | CONTRADICTS EXISTING | flag it for lifecycle review in step 4 |

   Present the classification to the designer before you move on to step 3.

3. **Codify as principles** in `design-principles.md`. Write the principle statement in the
   imperative, and keep it specific and actionable. Cite at least three pieces of evidence.

```markdown
## GP-[NNN] — [principle statement — imperative, specific, actionable]
**State:** emerging
**Emerged:** [YYYY-MM-DD]      **Confidence:** emerging
**Evidence:**
- [file@version] — [signal]   (×3 minimum)
**Downstream:** [which modes / Figma rules this affects]
**History:**
- [YYYY-MM-DD] → codified
```

4. **Run the principle lifecycle.** Take each existing principle in turn and ask which of these
   applies to it:

   | Move | Make it when |
   |---|---|
   | retire | the project has pivoted |
   | stress | a new edge case has appeared |
   | question or strengthen | it is consistently violated |
   | recompose | it and another principle always fire together |
   | decompose | it covers two things |
   | promote emerging to established | it has held across 5 or more decisions |
   | promote established to canonical | the team has ratified it |

   A retired principle keeps its id and carries a `[RETIRED]` marker plus a reason. Retired
   principles are never deleted, and their ids are never reused.

5. **Elevate patterns.** A component pattern appearing in 3 or more specs with the same abstract
   structure goes to `product-context/design/governance/pattern-library.md` as a `PA-NNN` entry.
   Each entry carries the abstract definition, the evidence, the component candidates, and a
   reference into the interaction model.

6. **Refine the governance rules.** Update the quality gate if the audit revealed a missing
   criterion. Update the naming authority for any new categories. Add real examples to
   `versioning.md`, drawn from changelog history.

7. **Write the audit record.** Append a run entry to
   `product-context/design/governance/principle-audit.md`. The entry records what was added,
   promoted, stressed, decomposed, recomposed and retired, plus which patterns were elevated and
   which rules were refined.

## Create — paths and provenance

Stamp a provenance header on the first write to a file. Bump the delta whenever you re-process it.

```
<!-- artifact: product-context/design/governance/design-principles.md | mode: design-governance | updated: <DATE> | evidence: research-findings.md@vN, heuristic-evaluation.md@vN -->
```

Create the parent directories on the first write. Never write outside
`product-context/design/governance/**`.

## ClawVault overlay

Phase B emits principle ids (`GP-NNN`) and pattern ids (`PA-NNN`). It also references findings
(`RF-NNN`) and business rules (`BR-NN`).

The ClawVault convention is that every id appears in two forms, plain and `[[wikilink]]`. The
wikilink is what `scripts/clawvault-index` traverses as a graph edge. The plain id stays the foreign
key that other artefacts join on. In practice:

- Principle row: `| GP-007 | {statement} | established | [[GP-007]] |`. The final column is a `Link`
  column.
- Rationale prose: `Grounded in RF-011 [[RF-011]], RF-018 [[RF-018]]`.
- Pattern rows: `| PA-003 | {pattern name} | [[PA-003]] |`.

There is no separate `WIKI/` tree. The principle and pattern artefacts are themselves the graph
nodes. `design-query` Phase A indexes them, then links the finding and rule nodes to them.

## Output checklist

Each line ends with the file's type tag. A `[template]` file is copied unchanged. A `[hybrid]` file
is a copied template with project-specific sections filled in. A `[synthesis]` file is written from
accumulated evidence.

### Phase A
- [ ] `product-context/design/governance/versioning.md` `[template]`
- [ ] `product-context/design/governance/contribution-guide.md` — naming authority + quality gate + roles `[hybrid]`
- [ ] `product-context/design/governance/deprecation-policy.md` — timeline + support level `[hybrid]`
- [ ] `product-context/design/governance/design-principles.md` — initialized `[template → synthesis]`

### Phase B
- [ ] `product-context/design/governance/design-principles.md` — new/transitioned principles `[synthesis]`
- [ ] `product-context/design/governance/pattern-library.md` — elevated patterns `[synthesis]`
- [ ] `product-context/design/governance/principle-audit.md` — run record `[synthesis]`
- [ ] `product-context/design/governance/contribution-guide.md` — quality gates refined if needed `[hybrid]`
- [ ] `product-context/design/governance/versioning.md` — project examples added if available `[hybrid]`

## Rules

- Phase A runs once. Never regenerate a template when its output already exists.
- Phase B requires evidence. Never codify a principle with fewer than 3 independent sources.
- `GP-NNN` and `PA-NNN` ids are stable and are never reused. A retired principle is archived with a
  reason, and is never deleted.
- A breaking change always requires a major version bump and migration guidance. Record that as an
  ADR via `decisions/`.
- Naming authority is centralized. Use Category/ComponentName, never an ad-hoc name. The same rules
  apply to tokens.
- Decomposition and recomposition of principles are healthy. They signal that the project is
  learning, not that it is failing.
- A real decision-with-rationale belongs in an `ADR-<n>` (`decisions/`), proposed from here. Never
  bury one inside a principle.
