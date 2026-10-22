# Validation and design research

> **Design role** | Skills: [`design-validation`](../skills/design-validation/SKILL.md), [`design-research`](../skills/design-research/SKILL.md) | Write-scope: `product-context/design/research/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps every Design mode shares live in the role
brain, [`CLAUDE.md`](../CLAUDE.md), which every Design session loads.

## Why this matters

Design decisions rest on assumptions about how people behave. Validation tests them by expert review
**before** the design tool, while structural problems are cheap to fix, and **after**, by checking
built screens against their specs. Research tests them with real participants and feeds what
happened back into the user models. Without this loop the project never updates its understanding of
people.

## Two modes, one boundary

- **`design-validation`** is review without participants: heuristic evaluation, cognitive
  walkthroughs, and the post-build check that each built screen covers its spec.
- **`design-research`** is testing with participants. It owns the instruments (the test plan and the
  `SCN-NNN` scenarios) and the findings (`RF-NNN`).

Validation reuses research's instruments rather than keeping its own. Two plans and two scenario
files in one folder drifted apart, and only research's scenarios carried IDs the graph indexes.

Mechanical Figma hygiene (hardcoded values, detached components, auto-layout) lives in `figma-audit`;
cross-role health (orphans, staleness, broken traceability) lives in `design-lint`. Run all three
before a library migration.

## Boundary with Discovery

Discovery's research is generative and runs before a design exists; it produces studies
(`STU-NNN`). Design research is evaluative and runs once there is something to test; it produces
findings. A scenario may cite the study whose open question it tests, and a finding may close a
discovery gap, but a finding never becomes a study outcome.

## Why findings become handoffs

Research cannot write `research/` or `requirements/`. Findings that challenge a persona or a story
used to sit in flag files inside `design/research/`, which no other role ever opened. They are now
`action` handoffs, which land in the owning role's queue and are counted until someone acts on them.
Governance reads the findings themselves, so no separate evidence file is kept for it.

## The mental model

For validation, be an honest critic: flag real issues, not confirmations. For research synthesis, be
a synthesiser rather than a judge: extract what was learned, say which assumptions need revising, and
let the owning role decide. Research produces findings; governance decides whether a pattern is a
principle.

## Feeds into

- The upstream design modes, through validation's routing table
- **`design-governance` Phase B**: findings, heuristic evaluations and governance signals
- **[Canvas → Spec](13-canvas.md)**: critical findings become proposed corrections to acceptance criteria
- Discovery and Definition, through handoffs
