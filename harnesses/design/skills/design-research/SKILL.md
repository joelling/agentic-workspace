---
name: design-research
description: >
  Two-phase evaluative research mode. Phase A (init): writes scenario scripts + a test plan —
  research instruments derived from personas, archetypes, and the story map; runs once before
  build. Phase B (synthesis): synthesizes completed usability/field results into research
  findings (RF-NNN), flags persona/story revisions, and prepares behavioural evidence for
  governance Phase B. Creates artefacts into product-context/design/research/. Triggers on:
  "research", "scenario scripts", "test plan", "usability scenarios", "usability testing",
  "research synthesis", "findings", "persona confidence", "story gap from research", or when
  usability research is done and findings need synthesizing back. Never codifies design
  principles — that is governance's job.
---

# Design Research — planning + synthesis

> **Quick reference**
> - **Phase A:** scenario scripts + test plan — instruments derived from personas and stories. Runs once before build.
> - **Phase B:** synthesizes completed research into findings, flags persona/story revisions, feeds governance Phase B. Requires actual research output.
> - **Hard rule:** this mode never writes principles. Only `design-governance` Phase B writes GP-NNN entries.

> **Write-scope.** Writes only to `product-context/design/research/`. This is **evaluative**
> design research (does the designed thing work?), distinct from **Discovery's** generative
> research in `research/studies/` — which is read-only to this role. Phase B *flags* persona/story
> revisions; it does not edit `research/` or `requirements/` (those are Discovery's and
> Definition's to own). A flag is a hand-off, not a write.

## Boundary with Discovery

Discovery is generative (pre-build); design research is evaluative (after personas, stories, and
scenarios exist). Studies (`STU-NNN`) belong to Discovery; design research stays finding-centric
(`RF-NNN`). A Phase A scenario may cite an originating `[[STU-NNN]]` if a discovery study's
unresolved question became the scenario's testable hypothesis. Phase B findings may close a
discovery gap but never retroactively become study outcomes. When unsure how to route an input, that
is a Discovery routing-gate decision — defer to the Discovery role.

## Dependency check

**Phase A** — warn if missing, don't block (read-only):
- `research/user-models/personas/` — participant criteria and scenario context
- `research/user-models/behavioral-archetypes.md` — archetype-specific scenario variations
- `requirements/stories/story-map.md` — task list and story coverage
- `research/design-brief.md` — success metrics for test thresholds
- `product-context/design/interaction/state-inventory.md` — error and edge-case coverage

**Phase B** — exit if absent:
- Completed research output (session notes, test results, field observations) — provided by the designer
- `product-context/design/research/scenario-scripts.md` — to interpret findings against intended tasks
- `research/user-models/personas/` — to assess confidence change
- `requirements/stories/story-map.md` — to identify story gaps

## Step 0 — ground & check staleness

- **Phase A (first run):** note available artefacts; proceed regardless. Value-alignment check: if a
  `research/value-framework.md` exists, verify scenarios trace to documented user needs.
- **Phase B (synthesis):** check `product-context/design/research/_research-log.md` for the last run
  date. Confirm new research output exists since then. If none, exit. Report accumulation scope.
- Either phase: run `scripts/sync-status` for staleness; bump provenance on changed outputs.

## Workflow — Phase A: init

### Step 1 — copy the test-plan template

Copy `templates/test-plan.tpl.md` → `product-context/design/research/test-plan.md` if it does not
exist. The template pre-seeds methodology, metric frameworks, and the analysis-plan format. Fill the
PROJECT-SPECIFIC sections: participant criteria (from in-scope personas/archetypes), task list
(reference `SCN-NNN` ids from scenario scripts), success thresholds (from `design-brief.md`).

### Step 2 — write scenario scripts

Task-based scenarios grounded in persona context, in **user language** (not system/UI language):

```markdown
**SCN-NNN**
Persona: [name]   Archetype: [name]   Story reference: DS-NNN

Context: [1–2 sentence realistic setup]
Task: [the goal to perform — no UI hints]
Success criteria: [observable outcome confirming completion]
Edge case variation: [alternate starting condition or boundary case]
```

Minimum coverage: ≥1 scenario per primary story per in-scope persona; ≥1 archetype-specific path
where behaviour differs; ≥1 error-recovery scenario per form/submit; ≥1 permission-boundary scenario
if RBAC is in scope; ≥1 empty-state scenario. Create
`product-context/design/research/scenario-scripts.md`.

## Workflow — Phase B: synthesis

0. **Confirm accumulation.** Check `_research-log.md`. If no new output since last run, exit. Report
   sessions, participants, scenarios covered.
1. **Read all research output.** Cross-reference against scenario scripts — which tasks succeeded,
   failed, or produced unexpected behaviour.
2. **Document findings (RF-NNN)** in `product-context/design/research/research-findings.md`:

```markdown
## RF-[NNN] — [finding statement — specific and observable]
**Type:** behavioural | usability | preference | gap
**Frequency:** [N of N participants]
**Severity:** critical | major | minor | observation
**Scenario reference:** SCN-NNN     **Story reference:** DS-NNN
**Evidence:** [quotes, observed actions, error patterns]
**Implication:** [what it means for the design or user model]
```

3. **Persona increment flags** → `product-context/design/research/_increment-flags/user-models-<YYYYMMDD>.md`
   (a hand-off to Discovery — confidence change up/down/gap-revealed, evidence `RF-NNN`, recommended
   action, `Status: pending`).
4. **Story increment flags** → `product-context/design/research/_increment-flags/stories-<YYYYMMDD>.md`
   (a hand-off to Definition — gap / assumption-change / deprioritize-candidate).
5. **Governance input** → `product-context/design/research/governance-input-<YYYYMMDD>.md`
   (behavioural patterns seen in 3+ participants, contradictions, observed conventions). Governance
   decides whether any of it qualifies as a design principle — this mode never makes that call. Every
   Phase B run produces this file even if it contains no codifiable patterns (absence is evidence).
6. **Update the research log** → append a run record to `_research-log.md`.

## Create — paths, provenance, traceability

Stamp a provenance header on first write; bump the delta on re-processing:

```
<!-- artifact: product-context/design/research/research-findings.md | mode: design-research | updated: <DATE> | evidence: scenario-scripts.md@vN, sessions@<date> -->
```

`RF-NNN` ids are stable scaffolding under the workspace's `SPEC-`/`ADR-` chain — critical findings
feed back as corrections to a spec's acceptance criteria (propose; never auto-apply). Create parent
dirs on first write. Never write outside `product-context/design/research/**`.

## ClawVault overlay

Findings emit `RF-NNN` and reference personas (`PER-NNN`) and stories (`DS-NNN`). Per the ClawVault
convention, every id appears in both plain and `[[wikilink]]` form on the same line so
`scripts/clawvault-index` can traverse the edge while the plain id stays the foreign key:

- Finding heading `### RF-011 — {headline}` (plain); body opens `RF-011 [[RF-011]]`.
- Persona links: `Observed in: PER-03 [[PER-03]]`.
- Increment flags: `confidence evidence-thin → evidence-grounded, grounded in RF-011 [[RF-011]]`.

There is no separate `WIKI/` tree: the finding artefact *is* the graph node; `design-query` Phase A
indexes it and links persona/story/principle nodes to it.

## Output checklist

### Phase A
- [ ] `product-context/design/research/test-plan.md` — template filled `[hybrid template]`
- [ ] `product-context/design/research/scenario-scripts.md` — SCN-NNN scenarios `[synthesis]`

### Phase B
- [ ] `product-context/design/research/research-findings.md` — RF-NNN findings `[synthesis]`
- [ ] `product-context/design/research/_increment-flags/user-models-<date>.md` — persona flags `[synthesis]`
- [ ] `product-context/design/research/_increment-flags/stories-<date>.md` — story flags `[synthesis]`
- [ ] `product-context/design/research/governance-input-<date>.md` — behavioural evidence stream `[synthesis]`
- [ ] `product-context/design/research/_research-log.md` — run record `[synthesis]`

## Rules

- This mode writes findings and flags. It never writes principles — only governance Phase B codifies `GP-NNN`.
- Phase B requires actual research output. Do not synthesize without evidence — check the log.
- Increment flags are hand-offs to the owning role (Discovery / Definition). They decide whether to apply.
- Scenario scripts use persona context and mock data — "Click submit" is not a scenario; "You've finished your report — submit it for review" is.
- `RF-NNN` ids are stable, never reused. Retired findings retain the id with a `[RETIRED]` marker.
- Every Phase B run produces a governance-input file, even if empty.
