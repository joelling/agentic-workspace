<!-- artifact: playbook ch.08 | mode: operating | updated: 2026-07-23 | evidence: harnesses/*/process/00-overview.md, harnesses/discovery/process/00-overview.md, harnesses/design/process/00-overview.md -->

# 8 · When to Use What (Decision Guide)

← [Using it daily](07-using-it-daily.md) · [Index](00-index.md) · next → [Operating & management](09-operating-and-management.md)

Two questions decide almost everything: **which role** (by where you are in the
research → requirement → spec → code chain) and **which mode** (by the artefact you need). This
chapter answers both, then spells out the routing gates that catch the tricky cases.

## Step 1 — pick the role by where you are

```
Do you have…                                    → Activate
─────────────────────────────────────────────────────────
raw inputs, an unframed problem, no personas     → discovery
research, but no requirements/stories/IA yet      → definition
requirements, but no specs / design yet           → design
an approved spec, ready to build                  → develop
```

If you are mid-task and need a small change in another role's file, stay in your role and approve
the change ([Chapter 7](07-using-it-daily.md#changing-another-roles-file)). Switch when you want to
do that role's work ([`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)).

## Step 2 — pick the mode by the artefact you need

| I want to… | Role | Mode |
|---|---|---|
| Process interviews/surveys into structured research | Discovery | `design-discovery` |
| Process a workshop / working-session / client-walkthrough transcript | Discovery | `design-elicitation` |
| See what is now required, and what a session failed to settle | Discovery | `design-elicitation` |
| Understand who the users are (personas, JTBD, archetypes) | Discovery | `design-user-models` |
| Map how a user experiences a process, end to end | Definition | `design-journeys` |
| Capture decision logic, business rules, exception paths | Definition | `design-process-flows` |
| Decide what to build and in what order (MVP, slices) | Definition | `design-stories` |
| Define screens, navigation, RBAC, integrations, data-flows | Definition | `design-ia` |
| Define how a screen behaves (states, errors, feedback) | Design | `design-interaction` |
| Set visual language / colour & type rationale | Design | `design-visual` |
| Decide labels, microcopy, voice & tone | Design | `design-content` |
| Ensure accessibility (WCAG, ARIA, keyboard nav) | Design | `design-accessibility` |
| Record a concrete provider binding, offline-write policy, or any engineering decision (→ `specs/architecture/<concern>.md`) | Design | `design-architecture` |
| Write the per-screen spec (the contract that drives code) | Design | `design-canvas` |
| Build/extend the Figma design system | Design | `design-foundation-library` |
| Assemble screens in Figma from published components | Design | `design-screen-compose` |
| Make approved screens interactive | Design | `design-prototype` |
| Codify design principles / patterns | Design | `design-governance` |
| Plan or synthesise usability research | Design | `design-research` |
| Heuristically evaluate / review the design, or check built screens against their spec | Design | `design-validation` |
| Mirror the Figma design system into code | Develop | `design-component-library` |
| Implement an approved spec in code | Develop | `/implement-spec` |
| Ask a cross-artefact question | any | `design-query` |
| Read exactly the files in a story's / slice's closure | any | `scripts/graph-compile --closure DS-NNN` |
| Check the corpus for drift/gaps | any | `design-lint` (+ `graph-compile --check` diagnostics) |
| Change how a role's process works | any | `workflow-update` |

## The routing gates (the tricky cases)

### Discovery vs. Research — the routing gate

Applied to *every* new input, this gate separates generative pre-build **discovery** from evaluative
post-design **research** (the full gate is in [`harnesses/discovery/CLAUDE.md`](../../harnesses/discovery/CLAUDE.md); why it is shaped that way, in [`process/00-overview.md`](../../harnesses/discovery/process/00-overview.md)):

| Test | Decision |
|---|---|
| Input cites a specific persona/story/scenario/screen/prototype | → **Research** — hand to Design's `design-research`; do not place under a discovery study |
| Answers "what should we understand or build?" (generative) | → **Discovery** |
| Answers "does what we designed/built work?" (evaluative) | → **Research** |
| Both inconclusive | Ask one clarifying question; route per answer |

### Figma-first vs. AI-compose — peer paths

A screen can reach Figma two ways, and **neither is privileged**: a designer builds the frame
directly (Figma-first, which `design-canvas` indexes via its readiness handshake), or
`design-screen-compose` assembles it from published components. `design-canvas` never blocks on which
was used — the designer chooses per screen
([`harnesses/design/process/00-overview.md`](../../harnesses/design/process/00-overview.md)).

### Offline-write classification — queue vs. block

Every mutating operation a spec sanctions is classified for offline behaviour:

- **unconditional → queue** (the write can always be replayed later), or
- **refusable → block** (the write may be rejected, so it must not be silently queued).

Idempotency of side-effecting writes is required regardless — a natural status-gate where the state
machine allows, else a client-supplied idempotency key
([`harnesses/design/process/00-overview.md`](../../harnesses/design/process/00-overview.md),
[`harnesses/develop/CLAUDE.md`](../../harnesses/develop/CLAUDE.md)). Develop *consumes* these
spec-originated principles; if the spec is silent, it flags the gap and switches to Design to amend.

### Build-ready — the `/spec-now` gate

Before a release slice can be snapshotted for implementation, `/spec-now` (backed by
`snapshot-slice`) gates on two conditions per pulled story
([`harnesses/design/process/00-overview.md`](../../harnesses/design/process/00-overview.md)):

- each of every story's **EXC, INT and DF dimensions resolves**, separately: a register row, an
  inline process-flow exception table, data-dictionary coverage, or an explicit `INT: none` /
  `N/A — <reason>`; **and**
- every screen it renders on is **`figma-readiness: ready`**.

A story that fails either is flagged **not build-ready** — absence must be *declared*, never assumed
away. The gate reports blockers and refuses to freeze; a human freezes a clean slice.

### The hard blocks worth memorising

- **New persona needed mid-design** → HARD BLOCK; Discovery must run first.
- **Foundation library not built** → no per-sprint Figma composition until Phase A completes.
- **`figma-connect` unhealthy** → no Figma writes until the connection is confirmed.
- **No spec fixing the stack** → Develop's code-library bootstrap flags the gap and stops.
- **Codifying a principle on < 3 sources** → not allowed (`GP-NNN` needs ≥3 independent sources).

## A worked example

*"We have research and personas; the team wants to start building the onboarding flow."*

1. **Definition** — `design-journeys` (map the onboarding experience) → `design-process-flows`
   (rules + exceptions) → `design-stories` (slice into a story map, set MVP) → `design-ia` (screens,
   navigation, integrations).
2. **Design** — craft modes as needed → `design-canvas` writes the per-screen specs → screens reach
   Figma (Figma-first or `design-screen-compose`) → `/spec-now` snapshots the first build-ready slice.
3. **Human** approves the specs and freezes the slice.
4. **Develop** — `/implement-spec` per spec, tests cover the AC, PR opened → **human** merges.

At every hop, each artefact cites its upstream; anything that can't is flagged, not invented.

---

**Next:** [Operating & management playbook →](09-operating-and-management.md)
