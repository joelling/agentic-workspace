# Canvas → Spec

> **Design role** | Skill: [`design-canvas`](../skills/design-canvas/SKILL.md) · Command: [`/spec-now`](../commands/spec-now.md) | Write-scope: `product-context/specs/` (+ `figma-readiness` on inventory rows)

This chapter explains why the mode exists and how it connects to the others. The steps live in the
skill, the spec's format in its scaffold
([`spec.tpl.md`](../skills/design-canvas/templates/spec.tpl.md)), the sprint procedure in
`/spec-now`, and the steps every Design mode shares in the role brain, [`CLAUDE.md`](../CLAUDE.md).

## Why this matters

Two jobs live here, both serving one house rule: **`product-context` must not re-maintain a source
of truth a richer tool already owns.** Figma owns the UI; the spec owns the contract; the markdown
points at Figma and keeps only what Figma cannot hold.

1. **Screen readiness**: a lightweight index of which screens are ready in Figma, so the sprint
   snapshot can gate on it. A pointer and a status, not a copy of the Figma content.
2. **The per-screen spec**: the contract that drives code. Without it, someone has to aggregate the
   behavioural and traceability artefacts in their head while building. The canvas does that
   aggregation once, for the contract rather than the pixels.

## The mental model

You are not compiling a construction package for a crew that cannot see the building. The building
already stands in Figma, drawn by a designer or by `design-screen-compose`. You are writing its
**contract and inspection sheet**: what the screen must do, which stories it serves, how it behaves
offline and what "done" means, plus a pointer to the frame. The reader opens Figma for the pixels
and reads the spec for everything Figma cannot say.

## Two paths to a ready screen

A designer may build the frame directly (Figma-first), or `design-screen-compose` may assemble it
from published components (AI-compose). Both feed the same spec and the same readiness index, and
neither is privileged: the designer chooses per screen and may switch mid-flow. That flexibility is
why readiness is a field the handshake sets after checking Figma, rather than something inferred
from composition logs, which only the AI-compose path writes.

## Why dependencies are soft

Only the requirement a spec serves is non-negotiable; an ungrounded spec is **epistemic debt**, a
decision the team relies on that nobody can trace to a reason. Everything else enriches the spec.
Figma-first is the common case, so when a screen is already built, the interaction, content and
accessibility contract is reverse-derived from it rather than demanded first. Blocking on craft
documents for a screen that already exists would stall the work without improving the contract.

## Why AC keys never change

Each acceptance criterion carries a stable `AC-NN` key, and `scripts/plan-tasks` names build tasks
after it (`SPEC-<area>-<n>:AC-NN`). Develop cites that key in commits and tests, which is how the
sprint board derives progress. Renumbering a criterion would silently detach its evidence, so a
criterion is retired by striking it through, never by renumbering.

## Canvas-first, and the depth-of-reach matrix

Canvas-first is a first-class workflow: sketch with a client in real time, then ground the decisions
afterwards. The goal is not to block the sketch but to keep it from becoming invisible to the chain.
The depth-of-reach matrix says how far back each kind of gap reaches, so a change lands at the right
plane: an acceptance criterion is the spec's own business, a missing story is Definition's, and a new
persona is Discovery's, hard enough to block. Anything deeper than the spec is proposed as a handoff,
because the owning role writes it.

## The sprint snapshot: two granularities, reconciled

A per-screen spec is the **leaf**. A sprint spec is a **frozen transitive closure** over the
requirement graph, cut from a release slice: follow every foreign key outward until the set is
complete, then record that set and the versions it closed over. It is a manifest that selects and
freezes leaf specs, and it matches how `design-screen-compose` already works: one sprint at a time,
one Figma file per sprint.

**Why a walk, not a list.** A hand-picked list is an inventory: it silently misses the rule, the
exception or the screen a story depends on. Walking the graph makes the closure complete by
construction.

**Why the gate is on the analysis, not the file.** Exceptions are often flow-local, kept in the
decision table they guard, and a local-first product may have no external integrations at all. So
an edge resolves to a dedicated register where one exists, else the inline table that holds the same
analysis, else an explicit one-line `N/A — <reason>`. A declared absence is a resolution; a silent one
reads as covered when it is not, and a declaration longer than a line is ceremony. The line names its
dimension (`INT: none`, `EXC: N/A — <reason>`), so `graph-compile` can capture it and `snapshot-slice`
can count it: the tool and the gate agree on what resolved means. Each dimension is checked on its
own, because a story whose exceptions are analysed while its integrations are silently missing would
otherwise read as covered.

**Why one hop, and why a dependency outside the slice is a question.** The sprint freezes the
stories the slice selected, so the walk goes one hop from each of them. A story that depends on one
outside the slice is a decision only the human can make: build the dependency in this sprint
(`--transitive`, which grows the sprint), or keep the slice and record the dependency as an
assumption. Silently pulling it in would change the scope; silently ignoring it would hide a gap.

**Why it freezes.** Recording the register versions and readiness states means a later edit shows up
as drift against the snapshot instead of quietly changing a sprint mid-flight. Fixes gated to a later
slice stay out, so a Slice-0 snapshot never drags in a Slice-1 patch.

**Why reference integrity gates the freeze.** `scripts/graph-gate` is the staged switch over
`graph-compile --check`. Below 100 notes its findings are advisory and are recorded in the manifest;
at 100 or more, or with `AW_GRAPH_STRICT=1`, broken references refuse the freeze. This is the first
ratchet of the growth ladder ([`ARCHITECTURE.md`](../../../ARCHITECTURE.md) §6), arriving where
artefacts become canonical.

## The build order

The manifest freezes what a sprint builds; its `## Build order` freezes the sequence. `plan-tasks
--markdown` seeds it from the closure: library tasks first, then screens in walking-skeleton order,
with `∥` marking rows that may be built in parallel. The default order is derivable, but the
approved order is a decision, which is why it is committed at all. `plan-tasks --status` then follows the
committed order, not its own, and notes any task the closure has since gained or lost.

It stores **no status**. Progress is derived from codebase evidence (`plan-tasks --status`), never
recorded in the manifest: checkboxes there would be a second copy of a truth git already owns, and
Develop cannot write `product-context` anyway.

## Revising a frozen sprint

Mid-sprint change is normal; editing a frozen manifest in place is not. An in-place edit erases the
drift baseline, and a hand-appended story is a hand-picked inventory. So a revision is triaged first
(this slice or the next?), landed upstream in role, then re-walked and re-gated exactly like the
first freeze, with a bumped `version:` and a revision log row.

The change set is never stored: `plan-tasks --delta` derives it. It names three kinds of work.
**Added** tasks are new; **removed** tasks carry a clean-up obligation; **invalidated** tasks were
built against acceptance-criterion wording that has since changed, so their tests now prove the old
contract. Surfacing invalidated work is why the delta exists: without it, a mid-sprint change
silently leaves green tests testing yesterday's spec.

## The offline-write policy

Every mutating operation a spec sanctions is classed **unconditional** (no server state can newly
refuse it, so it queues and replays) or **refusable** (a balance, token or availability flag can
decline it, and that state can change offline, so it blocks). Deferring a refusable check risks a
stale decision surfacing later as a confusing reversal. Either way, a side-effecting write must be
idempotent, because an online timeout followed by a retry can double-apply both classes: a natural
status gate where the state machine has one, else a client-supplied key. The spec names the class;
the mechanics live in the exception register or the architecture concern files.

## Feeds into

- **[`/spec-now`](../commands/spec-now.md)**: gates the next slice on readiness and resolved verticals, then freezes `SPRINT-<slice>.md`
- **[Screen compose](15-screen-compose.md)**: the AI-compose path consumes the spec and writes evidence logs
- **`design-validation`**: acceptance criteria become post-build review checks
- **[Prototype](16-prototype.md)** and Develop: the per-screen contract for the build
