---
name: design-lint
description: >
  Cross-role health check over the product context. Combines structural scripts
  (scripts/sync-status, scripts/sync-traceability) with LLM semantic checks to produce a
  severity-classified findings report — persona confidence vs. evidence, orphaned business
  rules, uncovered interaction states, accessibility gaps, research propagation, principle
  drift, and broken research→requirement→spec→code links. Advisory only: it reports, it never
  auto-fixes. Triggers on: "design-lint", "health check", "what's out of sync", "orphaned
  artifacts", "are we ready to build", "anything broken", "check the project", "run an audit",
  "what gaps exist", "validate traceability", or before starting specs or a Figma session.
---

# Design Lint — health check across the product context

> **Advisory.** Lint reports findings by severity and offers fixes; it never edits artefacts on
> its own. Persisting a report is optional and only ever lands inside the **active role's**
> write-scope — otherwise the findings are presented in chat. Scope split: cross-role *semantic*
> health lives here; Figma-mechanical checks live in `figma-audit`; usability heuristics live in
> `design-validation`. Don't duplicate their work.

## Dependency check

No hard upstream — lint *is* the upstream check; it reads whatever exists. The more of the
product context that exists, the richer the run. Soft inputs (all under `product-context/`):

- `research/user-models/personas/` — confidence-tier checks
- `research/studies/` — study hygiene (objective/outcome, stale, registry)
- `requirements/process-flows/business-rules-register.md` — BR orphan checks
- `design/interaction/state-inventory.md` — state-coverage checks
- `design/accessibility/` — accessibility propagation checks
- `design/research/research-findings.md` — research propagation checks
- `design/governance/design-principles.md` — principle-violation checks
- `specs/` — spec (canvas-brief) coverage + traceability to requirements
- `specs/architecture/` — architecture-family sprawl + positional-anchor checks
- `specs/`, `design/` — spec anti-mirror: references the SSOT, never transcribes it (via `scripts/sync-spec-conformance`)
- `product-codebase/**/*.css` — code material conformance (via `scripts/sync-token-conformance`)

## Workflow

### Step 0 — structural scripts

Run the workspace sync scripts and collect their issues:

```bash
scripts/sync-status          # provenance/version staleness sweep over product-context
scripts/sync-traceability    # research → requirement → spec → code chain integrity
scripts/sync-spec-conformance   # material: specs reference the SSOT, never transcribe values
scripts/sync-token-conformance  # material: no hardcoded design values outside var() fallbacks
scripts/graph-compile --check  # typed-graph health: dangling targets, FK/wikilink drift,
                               # unknown tokens, retired-still-cited (see GRAPH-SCHEMA.md)
```

Fold `graph-compile --check` findings into the report: its `error`-severity findings (reference
integrity inside `requirements/` and `specs/`) classify as 🔴/🟡 like any other finding; its
advisories as 🟢. Still advisory here — lint reports, it never fails the session.

**Material conformance (both planes).** Fold the two conformance canaries in by severity: a
transcribed value in a spec (`sync-spec-conformance`) or a hardcoded value in code
(`sync-token-conformance`) is 🟡, or 🔴 once build has started. Also report whether the code-side
**blocking gate** exists and last passed — check `product-codebase` for a `lint:design` script — but
**do not reimplement it**: design-lint reports material conformance across both planes, the
`design-conformance` skill owns the checks, and each plane's producing role owns the fix. This is the
material twin of the chain-integrity check in Step 1 — same lint family, a different check-kind.

### Step 1 — semantic checks (LLM)

Read the relevant files and evaluate:

- **Persona confidence vs. evidence** — each persona's confidence tier against its cited
  evidence. A persona claiming `evidence-grounded` must cite ≥1 concluded study
  (`research/studies/STU-NNN_*/study-outcome.md`). One citing only an objective caps at
  `evidence-thin`. Flag any tier higher than the evidence supports.
- **Study hygiene** — per `research/studies/STU-NNN_*/`: 🔴 if `study-objective.md` missing; 🔴 if
  `status: concluded` without `study-outcome.md`; 🟡 if `status: active` past `expected_end_date`;
  🟢 if `pending_elicitation:` non-empty. Validate `_registry.md` rows and `continues:`/`series:` pointers.
- **Business-rule orphans** — every `BR-NN` in the register cited by ≥1 spec; flag uncited
  (🟡, or 🔴 once build has started).
- **Interaction-state coverage** — every state in `state-inventory.md` referenced by ≥1 spec.
- **Accessibility coverage** — every ARIA/keyboard pattern referenced by ≥1 spec's accessibility section.
- **Research propagation** — each finding's increment flag landed: flagged personas/stories show a
  version bump dated after the finding.
- **Principle drift** — spot-check 3–5 recent specs against established principles; flag apparent violations.
- **Chain integrity** — every spec cites ≥1 requirement; every requirement cites ≥1 research note;
  flag ungrounded links (the workspace's core traceability rule).
- **Architecture-family sprawl** — scan `specs/architecture/**` (the `INDEX.md` + its concern files)
  for content that belongs to a richer SSOT: schema/DDL dumps or field catalogs (→ the schema
  MCP/migrations + `FLD-` data-dictionary), `INT`/`DF`-shaped requirement rows defined inline rather
  than referenced (→ the registers), endpoint/API inventories (→ the code's API source), or decision
  rationale that should be an `ADR-`. **Designed-but-unshipped subsystem design is not sprawl** — it
  is status-tagged and has no richer home until the code lands. Flag each as 🟡 with the target home;
  recommend eviction via `/handoff` (`design-architecture`). Also flag a **positional anchor**
  (`§2`, `§3a`) as 🟡 — bindings key on `§INT-NN`, doctrine on a named slug, because these files grow.
  A semantic read, not a new parser — this rides the existing lint pass (the one-parser rule holds).
  *(A `specs/ARCHITECTURE.md` only ever exists as a retirement stub; `scaffold-context` seeds the
  family and never creates one. A live monolith means the corpus predates day-0 sharding — flag it
  🟡 and route to `design-architecture`, which seeds the family and evicts block by block.)*

### Step 2 — classify

| Severity | When |
|---|---|
| 🔴 Critical | blocks build or creates an unresolvable traceability gap |
| 🟡 Warning | risk to resolve before Figma/code execution |
| 🟢 Info | worth knowing; no action required |

### Step 3 — present

Present a severity-grouped summary (each finding: id `LNT-NNN`, file, issue, suggested fix). For
each 🔴, offer to help resolve it now. Ask before changing anything. If the user wants the report
persisted, write it **only** within the active role's write-scope (e.g. a role README appendix or a
note the role owns) and say so; otherwise leave it in chat.

## Rules

- **Never auto-fix.** Lint reports; the human decides.
- Resolve 🔴 before starting specs/build; review 🟡 before any Figma/code session.
- Run after any research or governance synthesis pass — those often leave propagation gaps.
- A finding that persists across 3+ runs signals a structural gap, not an oversight — escalate it.
- Lint is idempotent and read-only by default; history lives in git, not in a persisted report.
