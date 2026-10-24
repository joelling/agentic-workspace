<!-- artifact: playbook ch.02 | mode: enablement | updated: 2026-10-23 | evidence: harnesses/base/CLAUDE.md, harnesses/base/ROLE.md, harnesses/design/CLAUDE.md, harnesses/PORT-AUDIT.md -->

# 2 · Why It's Built This Way

← [What it is](01-what-it-is.md) · [Index](00-index.md) · next → [Architecture](03-architecture.md)

Every unusual decision in this workspace is an answer to one problem. This chapter states the
problem, then walks each design thesis and the mechanism that delivers it. If you only read one
chapter to understand the *philosophy*, read this one.

## The problem: epistemic debt

A capable coding agent, left unconstrained across a whole product lifecycle, will happily invent a
requirement to justify a spec, rewrite a spec to match code it already wrote, or copy a value into
prose where it promptly rots. The result is **decisions everyone relies on but no one can trace** —
what the Design harness calls *epistemic debt*:

> "Ungrounded specs are how a team accumulates epistemic debt — decisions everyone relies on but no
> one can trace." — [`harnesses/design/CLAUDE.md`](../../harnesses/design/CLAUDE.md)

The workspace exists to make that debt structurally hard to take on. Its answer is a single
invariant — an **enforced chain** — plus a set of supporting rules.

## The core invariant: research → requirement → spec → code

Every artefact must trace to the one upstream of it, and no link may be forged by invention:

> "Ground every output in something traceable. Do not infer a requirement you cannot trace to
> research; do not write a spec you cannot trace to a requirement; do not write code you cannot
> trace to a spec. If the grounding does not exist, **flag the gap** — do not invent it to fill a
> hole." — [`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)

"Flag the gap, don't invent it" is the load-bearing sentence of the entire framework. Everything
below is machinery to keep that sentence true.

## The design theses

### Thesis 1 — Asymmetric write-scope keeps the chain honest

If one agent could write both the knowledge base and the codebase, it could quietly close any gap by
editing whichever end was convenient. So write-scope is **split by role and shifted left-to-right**:
Discovery writes only research, Definition only requirements, Design only specs/design, Develop only
code. Reading is broad; writing is narrow.

> "**Write-scope** is the set of paths a role is allowed to write to. Each role has its own, and
> they are deliberately narrow. Reading the product context is unrestricted; writing it is not.
> If you need to write outside your scope, that is the signal to **switch roles**. Do not widen
> your own." —
> [`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)

The sharpest edge of this is the **asymmetry rule** in Develop: code can be written, but the spec
that governs it cannot.

> "If a spec is wrong, switch to the Design harness to amend it — do not diverge silently in code.
> The spec is the source of truth; implementation that quietly contradicts it breaks traceability.
> Amending the spec creates a traceable change; diverging in code hides one." —
> [`harnesses/develop/CLAUDE.md`](../../harnesses/develop/CLAUDE.md)

**Why not just prompt the agent to behave?** Because a prompt is a hope. Here the scope is a
mechanical guarantee — enforced by each role's `scopes` manifest, mirrored in the claude adapter's
settings deny-lists, and re-checked at commit time by a git pre-commit hook in each content repo
(Chapter 3), so the wall holds even when the model would rather cut through it — including through
a shell redirect the tool layer never sees.

### Thesis 2 — Reference the richer SSOT; never mirror it

A fact copied into Markdown is a fact that will drift. So the workspace forbids duplicating any
source of truth a more capable tool already owns:

> "A more capable tool usually owns a given piece of truth already. Token values live in code.
> UI definition lives in Figma: layout, visual language, and component structure. Markdown in
> `product-context/` should name that source and stop there. … Keep in markdown only what those
> tools cannot hold: intent, rationale, behaviour, acceptance criteria, and traceability. …
> A copied value goes stale as its original moves; a reference always resolves to the current
> value." —
> [`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)

This is why specs are **thin, Figma-referencing contracts**: the spec names the frame and file id,
and holds only behaviour, states, accessibility, and acceptance criteria inline. Each fact has
exactly one home — code, Figma, or a register — and everything else points at it.

The same thesis governs the **knowledge graph**: rather than store the corpus's relationships in a
separate database (a second copy that would need syncing forever), the workspace *compiles* them from
the markdown into a derived, git-ignored index —
**the graph is a cache, never a source; when the graph and the markdown disagree, the markdown wins**
([`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md),
[`ARCHITECTURE.md`](../../ARCHITECTURE.md)). The workspace has the scar of a retired parallel wiki
index to prove why: two representations of the same knowledge always drift
([Chapter 3](03-architecture.md)).

### Thesis 3 — Retire, don't delete; make staleness visible

Traceability is worthless if links silently vanish. Two rules protect the graph over time:

- **Retire, don't delete** — an artefact with incoming references is marked retired, never
  deleted, never ID-reused. A file is marked with frontmatter `status:` or a `[retired]` heading;
  a register row is marked in its own cells, with `*(retired)*` or `**superseded** by <ID>`.
- **Staleness is visible** — every output carries a provenance header
  `<!-- artifact: … | mode: … | updated: … | evidence: …@vN -->`; re-processing updates the delta.
  ([`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md))

Together they mean a reader can see when an artefact was last processed, and no reference ever
points at a deleted file. Three scripts check parts of this. `scripts/sync-status` lists files
with no provenance header, and files citing an input that was updated after them. `scripts/sync-retirement` lists retired or
superseded files that name no successor. `scripts/graph-compile --check` flags citations of
retired IDs (`retired-still-cited`) and of superseded IDs that do not name the successor
(`superseded-without-successor`).

### Thesis 4 — Stable IDs and foreign keys, not copied text

Cross-cutting concerns (business rules, exceptions, integrations, data-flows) attach to the
UI-agnostic story spine **by foreign key**, resolved by reading the owning file — never by copying
its text:

> "Cross-cutting concerns attach by reference. They live in **registers**: `BR` for business
> rules, `EXC` for exceptions, `INT` for integrations, `DF` for data flows … Each hangs off the
> UI-agnostic story spine by its ID, the way a foreign key points at a row in another table.
> Reference them rather than copying them, retire them rather than deleting them, and let
> `[[wikilink]]` provide the overlay." —
> [`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)

This is what lets a "sprint" be computed as a *graph walk that audits its own coverage* rather than a
hand-picked list (see `snapshot-slice` in [Chapter 3](03-architecture.md)).

### Thesis 5 — Humans hold the two irreversible gates

The agent does a great deal, but two decisions always return to a person:

> "Two decisions always return to a human: **spec approval** (a new/changed spec becomes a contract
> only after review) and **merge approval** (code PRs are human-merged; the agent never self-merges
> to a protected branch)." — [`harnesses/base/ROLE.md`](../../harnesses/base/ROLE.md)

A spec is a *contract*; code merged to a protected branch is *shipped*. Both are expensive to unwind,
so both are gated by a human. The agent proposes; the human ratifies.

### Thesis 6 — Agent-neutral core, thin adapters

The role responsibilities are written twice: once agent-neutrally in `ROLE.md`, once as a Claude Code
adapters under `adapters/`. The neutral file deliberately keeps agent-specific syntax out so
a different agent (say, one reading an `AGENTS.md`) could reference the same role definitions
([`harnesses/base/ROLE.md`](../../harnesses/base/ROLE.md):3–6). The method is not locked to one
vendor's CLI.

### Thesis 7 — Clarify and surface consequences, always paired with a recommendation

Grounding guards *where facts come from*; this rule guards *the blast radius of acting on them*:

> "Before acting, raise anything missing, anything that conflicts, and any new consequence a
> decision would create. Pair each of these with a recommendation. **Never a bare question**: the
> human should be choosing between options you have set out, not answering an open prompt. When a
> decision creates a new consequence, name it rather than implementing it silently." —
> [`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)

The agent is not a silent executor and not a passive question-asker; it names consequences and
recommends a default.

## Where the method came from (lineage)

The design method is not improvised — it was **ported**, file by file, from a predecessor repo
(`design-process-harness-v3`) into this two-plane workspace. The port is documented in
[`harnesses/PORT-AUDIT.md`](../../harnesses/PORT-AUDIT.md), which records every source file's
disposition (**port-as-is / port-and-adapt / retire**) with a rationale, the de-branding conventions
applied, and the outcomes of four independent read-only audits — structural conformance,
gap/coverage, write-scope isolation, and de-branding — all reported **PASS**. That ledger is the
closest thing to a strategy document: it shows the current shape is a deliberate refactor of an older
monolith into role-scoped, forkable, traceable planes.

## The payoff

Put the theses together and you get a workspace where:

- every artefact can name its upstream, or is flagged as a gap;
- no value lives in two places to drift apart;
- nothing with references disappears, and everything shows its age;
- a release slice can be *computed* and its coverage *audited*, not guessed;
- and the two decisions that are expensive to reverse always pass through a human.

That is the whole point: **speed of an agent, with the auditability of a disciplined team.**

---

**Next:** [Architecture deep-dive →](03-architecture.md)
