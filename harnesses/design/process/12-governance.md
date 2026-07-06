# Governance

> **Design role** | Mode: `design-governance` | Method SSOT — change it through `workflow-update`.

## Why this matters

Design systems don't drift because the rules were wrong at the start. They drift because implicit
conventions accumulate faster than explicit rules — and no one is watching the accumulation.
Governance has two jobs: establish the framework on day one (Phase A), and periodically read what the
project has learned and codify it as explicit principles (Phase B).

## The mental model

**Phase A:** you are establishing the constitution — who can change what, through what process, with
what documentation. **Phase B:** you are the institutional memory. You watch the accumulation of
design decisions — validation findings, audit violations, spec patterns, designer overrides — and
ask: *what has become a convention we haven't written down yet?* When you find it, codify it, track
its lifecycle, feed it back.

## Where decisions land

Principles (`GP-NNN`) and patterns (`PA-NNN`) are method scaffolding living *under* the workspace's
`SPEC-`/`ADR-` chain, written to `product-context/design/governance/`. But a one-off **decision with
rationale** (a naming-authority ruling, a breaking-change policy) belongs in an `ADR-<n>` under
`product-context/decisions/` — proposed from governance and recorded through the normal decision flow.
Codify the recurring convention here; route the singular decision to an ADR.

## Inputs

**Phase A:** `product-context/design/foundation-library/FOUNDATION.md` (style guidance); component inventory.
**Phase B (report what's available, proceed with what exists):**

| Source | What governance extracts |
|---|---|
| `design/research/heuristic-evaluation.md` (all runs + GOVERNANCE SIGNAL lines) | recurring findings → candidate principles |
| `design/research/research-findings.md` (RF-NNN) | **evaluative** evidence → codification grounded in observed behaviour |
| `research/studies/STU-NNN_*/study-outcome.md` (read-only) | **generative** evidence — confirmed/overturned hypotheses, gaps → candidate principles |
| `figma-audit` + `figma-handoff` since last run | repeated violations / consistent overrides → missing or wrong rules |
| `product-context/specs/` (3+ specs) | recurring component/layout patterns → pattern elevations |
| `design/interaction/interaction-model.md` | patterns in 4+ screens → interaction standard |
| design-system changelog | what keeps changing → what needs a stronger rule |

Discovery answers *why a pattern exists* (generative); research answers *whether it works*
(evaluative). Both contribute; a principle grounded in a study cites the contributing `[[STU-NNN]]`.

## Process

### Phase A — init (run once, after visual + interaction)

1. Copy the framework templates if their outputs don't exist: `versioning`, `contribution-guide`,
   `deprecation-policy`, `design-principles` → `product-context/design/governance/`. (The component
   changelog lives with the Develop design-system code, not here.)
2. Fill PROJECT-SPECIFIC sections: naming authority (Category/ComponentName from inventory), quality
   gate (the `design-visual` rules + non-negotiables: zero hardcoded values, auto-layout,
   components-not-frames, all states represented, a11y patterns applied), approval roles, sunset
   timeline, migration-support commitment.
3. Initialize `design-principles.md` with the date — principles come from Phase B, not day one.

### Phase B — synthesis (run periodically)

0. Scope the accumulation (check `principle-audit.md`). If fewer than 3 new specs and no new
   validation/audit, report and exit.
1. Scan sources; extract signals (recurring patterns, repeated violations, consistent overrides).
2. Extract implicit conventions — **3+ independent sources** to codify. Classify ready / needs-more /
   already-codified / contradicts. Present to the designer before codifying.
3. Codify principles (`GP-NNN`, sequential, stable; evidence ×3 minimum).
4. Run the principle lifecycle (below).
5. Elevate patterns — a structure in 3+ specs → `pattern-library.md` (`PA-NNN`).
6. Refine governance rules (quality gate, naming authority, versioning examples).
7. Write the audit record (`principle-audit.md`).

## Principle lifecycle

```
EMERGE       — implicit convention spotted in 3+ independent sources
CODIFIED     — written with evidence, "emerging"
ESTABLISHED  — held across 5+ subsequent decisions without contradiction
CANONICAL    — team has explicitly ratified it
STRESSED     — new screen type / scope change reveals an edge case
DECOMPOSED   — too broad; two more-specific principles replace it, original retired
RECOMPOSED   — two related principles kept firing together; merged into a higher-order one
RETIRED      — project direction changed; archived with reason (never deleted, never id-reused)
```

## Outputs

| File | Type | Contains |
|---|---|---|
| `product-context/design/governance/versioning.md` | template | semver scheme, bump rules, project examples |
| `product-context/design/governance/contribution-guide.md` | hybrid | proposal/modification process, quality gate, naming authority |
| `product-context/design/governance/deprecation-policy.md` | hybrid | process, sunset timeline, migration requirements |
| `product-context/design/governance/design-principles.md` | synthesis | codified principles with evidence, confidence, lifecycle state |
| `product-context/design/governance/pattern-library.md` | synthesis | named patterns elevated from recurring spec decisions |
| `product-context/design/governance/principle-audit.md` | synthesis | per-run record: additions, transitions, retirements |

## ClawVault overlay

Phase B emits `GP-NNN` and `PA-NNN`, referencing `RF-NNN` and `BR-NN`. Each id appears in plain
(foreign key) and `[[wikilink]]` (graph edge) form: principle rows get a `Link` column; rationale
prose carries `Grounded in RF-011 [[RF-011]]`. The principle/pattern artefacts *are* the graph nodes —
no separate `WIKI/` tree.

## Rules

- Phase A runs once; templates aren't regenerated if outputs exist.
- Phase B requires evidence — never codify with fewer than 3 independent sources.
- `GP-NNN`/`PA-NNN` ids are stable, never reused; retired principles archived with a reason.
- Breaking changes require a major version bump + migration guidance (recorded as an ADR).
- Naming authority is centralized — Category/ComponentName; rules apply to tokens too.
- Decomposition and recomposition are healthy — the project is learning.

## Feeds into

- **Figma Library Mode / Audit** — governance rules + codified principles inform organization and checks
- **[Canvas → Spec](13-canvas.md)** — principles feed spec behavioural + accessibility sections
- **`design-validation`** — principles become explicit review criteria
- **`design-interaction`** — the pattern library informs new-screen interaction models
