# Validation

> **Design role** | Modes: `design-validation` (+ `design-research`) | Method SSOT — change it through `workflow-update`.

## Why this matters

Design decisions rest on assumptions about user behaviour. Validation tests them — through structured
evaluation **before** the design tool (catching structural issues while they're cheap to fix) and
**after** (reviewing built screens against requirements). Evaluative research turns assumptions into
instruments and synthesizes what actually happened. Without this loop, the project never updates its
understanding of people.

## Two modes, one boundary

- **`design-validation`** — heuristic evaluation (the classic 10 usability heuristics), cognitive
  walkthroughs, usability test plans, and post-build review checklists. Runs at any point on
  whatever artefacts exist.
- **`design-research`** — two-phase: Phase A writes scenario scripts + a test plan before build; Phase
  B synthesizes completed results into findings (`RF-NNN`), flags persona/story revisions, and feeds
  governance. **Never codifies principles** — that is governance's job.

Both write to `product-context/design/research/`. The skill split with the Figma side: mechanical
audits (hardcoded values, detached components, auto-layout) live in `figma-audit`; cross-role semantic
health (orphans, staleness, principle drift, broken traceability) lives in `design-lint` (base). Run
all three before a library migration.

## Boundary with Discovery

Discovery is generative (pre-build); design research is evaluative (after personas, stories, and
scenarios exist). Studies (`STU-NNN`) belong to Discovery; design research stays finding-centric
(`RF-NNN`). A Phase A scenario may cite an originating `[[STU-NNN]]` when an unresolved discovery
question became the scenario's testable hypothesis. Phase B findings may close a discovery gap but
never retroactively become study outcomes. Ambiguous inputs are a Discovery routing-gate decision.

## The mental model

For validation: be an honest critic — flag real issues, not confirmations. For research Phase B: be a
**synthesizer, not a judge** — read completed outputs, extract what was learned, update confidence in
user models, flag which assumptions need revision. You produce findings; governance decides whether a
pattern is a principle.

## Process — validation

**1. Heuristic evaluation.** Against the classic 10 usability heuristics (or an equivalent set); per heuristic: rating, evidence,
recommendation. Summarise passed / needs-attention / violations + top 3 issues. If a violation recurs
across 3+ screens, add a `GOVERNANCE SIGNAL` line — governance Phase B reads these.

**2. Usability test plan.** Objectives, participants (5–8), method, metrics (completion, time-on-task,
error rate, SUS/CSAT), tasks (reference scenario scripts), analysis plan + redesign threshold.

**3. Scenario scripts.** Task-based, persona context + mock data, including edge cases (error
recovery, permission boundary, empty state).

**4. Design review checklist (post-build).** Per screen: information hierarchy, interaction (all states
represented), visual consistency (tokens, type scale, spacing), content (canonical terms, specific
verbs, error pattern), accessibility (AA contrast, no colour-only meaning, visible focus, tab order,
ARIA), completeness (all stories, all personas, edge/error paths).

## Process — research (Phase A / B)

- **Phase A.** Copy the `test-plan` template; fill participant criteria, task list (SCN-NNN refs),
  thresholds. Write scenario scripts (`SCN-NNN`) grounded in persona context.
- **Phase B.** Confirm new research output exists (else exit). Document findings (`RF-NNN`) with
  severity and evidence. Write persona increment flags (hand-off to Discovery), story increment flags
  (hand-off to Definition), and a governance-input file (behavioural patterns seen in 3+
  participants). Update the research log. Every Phase B run produces a governance-input file even if empty.

## Handoff triggers — route issues to the owning mode

Update the upstream artefact first, then let the fix propagate:

| Finding | Route to |
|---|---|
| Missing/inconsistent states | `design-interaction` |
| Confusing labels / unclear messages | `design-content` |
| Contrast failure / colour-only meaning | `design-accessibility` |
| Missing screen / navigation gap | Definition (`requirements/ia`) |
| User goal not served | Definition (`requirements/stories`) |
| Persona mismatch | Discovery (`research/user-models`) |
| Visual hierarchy unclear | `design-visual` |
| Token / component issue in Figma | `figma-audit` |

Issues that belong to `requirements/`, `research/`, or the codebase are flagged across the role
boundary — never written here.

## Outputs

| File | Mode | Contains |
|---|---|---|
| `product-context/design/research/heuristic-evaluation.md` | validation | 10-heuristic evaluation |
| `product-context/design/research/validation-test-plan.md` | validation | test structure, metrics, analysis plan |
| `product-context/design/research/validation-scenarios.md` | validation | task scenarios |
| `product-context/design/research/review-checklist.md` | validation | per-screen post-build checklist |
| `product-context/design/research/scenario-scripts.md` | research A | SCN-NNN scenarios |
| `product-context/design/research/test-plan.md` | research A | filled test plan |
| `product-context/design/research/research-findings.md` | research B | RF-NNN findings |
| `product-context/design/research/_increment-flags/` | research B | persona + story flags (hand-offs) |
| `product-context/design/research/governance-input-<date>.md` | research B | behavioural evidence stream |
| `product-context/design/research/_research-log.md` | research B | run record |

## ClawVault overlay

Findings emit `RF-NNN` and reference personas (`PER-NNN`) and stories (`DS-NNN`); each id appears in
plain (foreign key) and `[[wikilink]]` (graph edge) form. The finding artefact *is* the graph node —
no separate `WIKI/` tree.

## Rules

- Heuristic evaluation is honest — flag real issues.
- Test scenarios use persona context and mock data.
- Research never writes principles — only governance Phase B codifies `GP-NNN`.
- `RF-NNN` ids are stable, never reused; retired findings keep the id with `[RETIRED]`.
- Increment flags are hand-offs to the owning role.
- Never skip error/edge-case scenarios.

## Feeds into

- Upstream design modes (via the hand-off table)
- **`design-governance` Phase B** — behavioural evidence + governance signals
- **[Canvas → Spec](13-canvas.md)** — critical findings correct spec acceptance criteria
