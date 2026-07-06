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

> **Write-scope.** Writes only to `product-context/design/governance/`. Principles (`GP-NNN`) and
> patterns (`PA-NNN`) are method scaffolding that live *under* the workspace's `SPEC-`/`ADR-`
> chain. When governance records a real *decision* with rationale (a naming-authority ruling, a
> breaking-change policy), that decision belongs in an **`ADR-<n>`** in
> `product-context/decisions/` — which is shared-write, not Design's. So: codify principles here;
> propose the ADR and let it be recorded through the normal decision flow.

## Dependency check

**Phase A** — soft (warn if missing):
- `product-context/design/foundation-library/FOUNDATION.md` — the style-guidance rules governance enforces
- component inventory (from Figma or design artefacts) — for naming-authority categories

**Phase B** — synthesis sources (report what's available, proceed with what exists):
- `product-context/design/research/heuristic-evaluation.md` — all runs
- `product-context/design/research/research-findings.md` — RF-NNN since last synthesis (evaluative evidence)
- `research/studies/STU-NNN_*/study-outcome.md` — **discovery evidence stream** (read-only); concluded studies' confirmed/overturned hypotheses feed codification alongside RF-NNN. Discovery answers *why a pattern exists*; research answers *whether it works* — both contribute.
- `figma-audit` findings + `figma-handoff` detected changes since last synthesis
- `product-context/specs/` — all specs (the spec-shaped canvas briefs): recurring component/layout patterns across 3+ specs
- `product-context/design/interaction/interaction-model.md` — patterns assigned to 4+ screens
- `product-context/design/governance/changelog.md` — what keeps changing
- `figma-screen-compose` Phase A pattern reports — template-promotion candidates
- clusters of `draft` inventory entries requesting the same component — design-system roadmap signal

## Step 0 — ground & check staleness

- **Phase A (first run):** if `versioning.md` already exists, governance is initialized — confirm
  whether this is a Phase B run or a targeted update. Note available inputs; proceed.
- **Phase B:** check `principle-audit.md` for the last run date. If fewer than 3 new specs **and** no
  new validation/audit have accumulated, report and exit. Report accumulation scope first.
- Either phase: run `scripts/sync-status`; bump provenance on changed outputs.

## Workflow — Phase A: init

### Step 1 — copy framework templates

Copy each template (if the output does not exist):

| Template | Output |
|---|---|
| `templates/versioning.tpl.md` | `product-context/design/governance/versioning.md` |
| `templates/contribution-guide.tpl.md` | `product-context/design/governance/contribution-guide.md` |
| `templates/deprecation-policy.tpl.md` | `product-context/design/governance/deprecation-policy.md` |
| `templates/design-principles.tpl.md` | `product-context/design/governance/design-principles.md` |

> A changelog lives with the **Develop** role's design-system code, not here — governance refers to
> it but does not own a component changelog in the context plane.

### Step 2 — customize project decisions

Fill the PROJECT-SPECIFIC sections: naming authority (Category/ComponentName, derived from inventory),
quality gate (which `design-visual` rules are enforced at contribution time + the non-negotiables:
zero hardcoded values, auto-layout, components-not-frames, all states represented, a11y patterns
applied), approval roles, sunset timeline, migration-support commitment.

### Step 3 — initialize the principles file

`design-principles.md` starts empty after copy. Add the initialization date. Principles are populated
by Phase B, not on day one.

## Workflow — Phase B: synthesis

0. **Scope the accumulation.** Check `principle-audit.md`. If insufficient (fewer than 3 specs and no
   new validation/audit), report and exit.
1. **Scan sources.** Extract signals: heuristic severity-2+ findings; audit violation types appearing
   3+ times; consistently overridden element types; recurring components/layouts across 3+ specs;
   interaction patterns in 4+ screens; changelog churn.
2. **Extract implicit conventions.** A pattern needs **3+ independent sources** to codify. Classify:
   READY TO CODIFY / NEEDS MORE EVIDENCE / ALREADY CODIFIED (update evidence) / CONTRADICTS EXISTING
   (flag for lifecycle review). Present the classification to the designer before Step 3.
3. **Codify as principles** in `design-principles.md`:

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

4. **Run the principle lifecycle.** Per existing principle: retire (project pivoted)? stress (new
   edge case)? question-or-strengthen (consistently violated)? recompose (always fire together)?
   decompose (covers two things)? promote emerging→established (held across 5+ decisions)?→canonical
   (team-ratified)? Retired principles keep their id with `[RETIRED]` + reason — never deleted, never reused.
5. **Elevate patterns.** A component pattern in 3+ specs with the same abstract structure →
   `product-context/design/governance/pattern-library.md` (`PA-NNN`: abstract definition, evidence,
   component candidates, interaction-model reference).
6. **Refine governance rules.** Update the quality gate if audit reveals a missing criterion; update
   naming authority for new categories; add real examples to `versioning.md` from changelog history.
7. **Write the audit record** → append a run entry to
   `product-context/design/governance/principle-audit.md` (added / promoted / stressed / decomposed /
   recomposed / retired / patterns elevated / rules refined).

## Create — paths & provenance

Stamp a provenance header on first write; bump the delta on re-processing:

```
<!-- artifact: product-context/design/governance/design-principles.md | mode: design-governance | updated: <DATE> | evidence: research-findings.md@vN, heuristic-evaluation.md@vN -->
```

Create parent dirs on first write. Never write outside `product-context/design/governance/**`.

## ClawVault overlay

Phase B emits `GP-NNN` (principles) and `PA-NNN` (patterns) and references findings (`RF-NNN`) and
business rules (`BR-NN`). Per the ClawVault convention, every id appears in both plain and
`[[wikilink]]` form so `scripts/clawvault-index` traverses the edge while the plain id stays the
foreign key:

- Principle row: `| GP-007 | {statement} | established | [[GP-007]] |` (a `Link` column).
- Rationale prose: `Grounded in RF-011 [[RF-011]], RF-018 [[RF-018]]`.
- Pattern rows: `| PA-003 | {pattern name} | [[PA-003]] |`.

There is no separate `WIKI/` tree: the principle/pattern artefacts *are* the graph nodes;
`design-query` Phase A indexes them and links finding/rule nodes to them.

## Output checklist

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

- Phase A runs once. Templates are not regenerated if the output exists.
- Phase B requires evidence. Never codify a principle with fewer than 3 independent sources.
- `GP-NNN` / `PA-NNN` ids are stable, never reused. Retired principles are archived with a reason — never deleted.
- Breaking changes always require a major version bump and migration guidance (recorded as an ADR via `decisions/`).
- Naming authority is centralized — Category/ComponentName, no ad-hoc names. Rules apply to tokens as well.
- Decomposition and recomposition of principles are healthy — they signal the project is learning, not failing.
- A real decision-with-rationale belongs in an `ADR-<n>` (`decisions/`), proposed from here, not buried in a principle.
