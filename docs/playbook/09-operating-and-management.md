<!-- artifact: playbook ch.09 | mode: management | updated: 2026-10-23 | evidence: harnesses/base/CLAUDE.md, harnesses/base/ROLE.md, scripts/*, harnesses/*/process/00-overview.md, harnesses/base/hooks/audit-log.sh, harnesses/base/hooks/git-scope-guard.sh, .github/workflows/ci.yml -->

# 9 · Operating & Management Playbook

← [When to use what](08-when-to-use-what.md) · [Index](00-index.md) · next → [Contributing & extending](10-contributing-and-extending.md)

This chapter is for whoever is *running* the workspace — a lead, an operator, or a solo practitioner
wearing that hat. It covers keeping the traceability chain healthy across a team, the quality and
readiness gates you enforce, governance of the corpus over time, and the security posture.

## The management model in one line

You are not managing an agent's prose — you are
**managing a traceable chain of artefacts and the gates between them**. The framework does the
enforcement (write-scope, provenance, audit); your job
is to run the health checks, hold the human gates, and keep the corpus from rotting.

## Health checks: your dashboard

The health surface splits by plane. For the **framework itself** (the control plane), CI is real:
every PR to the root repo runs `doctor`, the fixture suites, the trigger evals, and the
**ISO 5055 quality gate** (`scripts/quality-gate` — shellcheck at info severity + python AST
weakness checks
over the whole executable surface; [`docs/ISO-5055.md`](../ISO-5055.md))
([`.github/workflows/ci.yml`](../../.github/workflows/ci.yml)) — a red check means an invariant
broke, reproducible locally with the same commands. For **your corpus** (the context plane)
there is no CI server; the health surface is a set of report-only scripts plus one advisory mode.
Run them as a cadence:

| Check | Frequency | Catches |
|---|---|---|
| `scripts/doctor` | any time something looks off; after setup changes | broken repo isolation, stray `.git`, bad symlink glue, missing write-scope git hook, scopes ↔ settings drift, unwired hooks, MCP server mismatch between adapters |
| `scripts/sync-status` | after any synthesis pass or build | files with no provenance header; files built on an input updated after them (stale) |
| `scripts/sync-traceability` | after any synthesis pass or build | specs whose text cites no requirement, requirements whose text cites no research (loose text match) |
| `scripts/sync-retirement` | after retiring/superseding artefacts | retired or superseded files that name no successor |
| `scripts/sync-composition` | during Figma sprints (Design) | composition-log ↔ spec ↔ inventory drift |
| `scripts/graph-compile --check` | after edits to registers/stories/specs | dangling references, FK↔wikilink drift, retired-still-cited, missing provenance |
| `design-lint` (mode) | before specs / a Figma session; after research or governance synthesis | persona-confidence gaps, orphaned rules, uncovered states, a11y gaps, principle drift, broken chain links (folds in graph diagnostics) |
| `scripts/evals/run` | after editing any SKILL.md description; `--model` occasionally | skill-routing drift — lost trigger vocabulary, trigger collisions, uncovered skills |
| `scripts/quality-gate` | after editing anything under `scripts/` or `harnesses/*/hooks/` | CWE-catalogued weaknesses in the framework's own code, by ISO 5055 characteristic (Security, Reliability, Performance Efficiency, Maintainability) |

`design-lint` is **advisory** — "it reports by severity and never auto-fixes"
([`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)). Treat its findings as a work queue,
not an automatic mutation. The structural scripts are likewise report-only and safe on a partial
corpus.

### The graph as a health surface

The compiled knowledge graph ([Chapter 3](03-architecture.md)) rebuilds at every session start and is
your mechanical reference-integrity check. `graph-compile --check` classifies findings by directory:
in `requirements/` and `specs/` the reference-integrity diagnostics are **errors** (it exits
non-zero); in drafting spaces (`research/`, `inbox/`, `decisions/`, `design/`) everything is advisory,
so early work stays cheap. Two diagnostics are the *mechanical* enforcement of doctrines the framework
previously only asked for: `dangling-target` catches a broken link in the chain, and
`retired-still-cited` catches a non-supersedes edge pointing at a retired node — i.e. a
"retire-don't-delete" violation. `doctor` additionally flags a **stale** graph (markdown changed since
the last compile) and a missing `INDEX.md` generated block.

## The gates you personally hold

Everything the agent proposes stops at one of these before it becomes real:

1. **Spec approval** — a draft spec is not a contract until you review it. Keep drafts at
   `status: draft`; ratify deliberately. Ungrounded specs are how a team "accumulates epistemic debt"
   ([`harnesses/design/CLAUDE.md`](../../harnesses/design/CLAUDE.md)).
2. **Merge approval** — the agent opens PRs (`/implement-spec`) but never self-merges to a protected
   branch. You merge.
3. **Slice freeze** — `/spec-now` computes a release-slice closure and audits its coverage;
   `snapshot-slice` never writes the manifest. You freeze a clean slice; a slice with not-build-ready
   stories is reported, not frozen.
4. **Phase B execute** — continuous modes (e.g. the code design-system mirror) present a read-only
   Plan/delta for your approval before any Execute mutates the target
   ([`harnesses/develop/process/00-overview.md`](../../harnesses/develop/process/00-overview.md)).

## Readiness & build-ready governance

The build-ready gate (Chapter 8) is the mechanism that keeps half-analysed work out of a sprint. As
an operator, enforce the discipline that makes it meaningful:

- **Absence must be declared, not merely missing.** A story missing any of its EXC, INT or DF
  analysis is *unanalysed* for that dimension, not "clean" (`happy-path only` when all three are
  missing). An `INT: none` is a *resolution*; a silent absence is a *gap*. `snapshot-slice` names
  each unresolved dimension.
- **`figma-readiness: ready` is a claim you can audit.** It is set on a screen-inventory row only via
  the `design-canvas` readiness handshake, which verifies the frame in Figma through the bridge.
- **Slices are cumulative** — Slice N pulls slices 0..N; later-slice fixes are excluded from an
  earlier snapshot, not silently pulled in.

## Governance of the corpus over time

Three doctrines keep a growing corpus navigable:

- **Retire, don't delete.** Anything with incoming references is marked retired (frontmatter,
  heading, or a marker on the register row), never deleted, never ID-reused.
  `scripts/sync-retirement` lists retired or superseded files that name no successor, and
  `graph-compile --check` flags citations of retired IDs.
- **Provenance headers make staleness visible.** Every artefact carries
  `<!-- artifact: … | mode: … | updated: … | evidence: …@vN -->`; re-processing updates the delta;
  `scripts/sync-status` lists files that lack the header, and files whose evidence was updated
  after them.
- **Principles need evidence.** `design-governance` never codifies a `GP-NNN` principle on fewer than
  3 independent sources — recurring patterns are elevated to principles only when the evidence is
  there ([`harnesses/design/process/00-overview.md`](../../harnesses/design/process/00-overview.md)).

The `design-query` mode, backed by the compiled graph (`scripts/graph-compile`), is your
cross-artefact question surface — cited answers over the whole corpus, with gaps filed back into the
right role's scope on confirmation.

### How enforcement ratchets up (growth stages)

The graph layer is designed to tighten *as the corpus grows*, each stage adopted only when its
threshold bites — never speculatively ([`ARCHITECTURE.md`](../../ARCHITECTURE.md)):

| Stage | Roughly | What turns on |
|---|---|---|
| 0 | < 100 notes | one compiler, typed index, auto-build at session start, **everything advisory** |
| 1 **(built — arms itself)** | 100–500 notes | `doctor` starts **failing** on broken references; the `/spec-now` freeze gate refuses a slice with dangling edges — both via `scripts/graph-gate` (auto-arms at ≥ 100 notes) |
| 2 | 500–2,000 notes | incremental compilation; compiler-assisted synthesis pages; optional pre-commit checks |
| 3 | beyond / multi-product | one graph per vault + a small cross-vault edge file; a local semantic-search index for raw research prose |

What deliberately stays *off* the roadmap is as important: no external graph database, and no
GraphRAG-style summarization layer — the agent already walks the typed graph and reads the real
artefacts with citations. You don't configure the stages — **stage 1 is built and arms itself** when
the corpus reaches 100 notes: doctor's graph-integrity row flips from advisory to failing and
`/spec-now` starts refusing broken slices. `AW_GRAPH_STRICT=1` arms it early, `=0` holds it advisory
during a triage — either override is named in `scripts/graph-gate --status`, so nothing is silently
forced. Strictness lands only where artefacts are canonical (`requirements/`, `specs/`); drafting
spaces stay cheap.

## Two kinds of "roles" — don't conflate them

- **Harness roles** — Discovery/Definition/Design/Develop — govern *the agent's* write-scope. This is
  the framework's access model, enforced in `settings.json` ask and deny lists at the tool layer and by the
  content-repo pre-commit guard (`git-scope-guard.sh`) at the git layer — agents blocked, humans
  advised.
- **Product RBAC** — the role-based access control *of the product being built* — screen inventory,
  RBAC matrix, CRUD × role — is a **requirements artefact** authored by Definition's `design-ia`.

They share the word "role" and nothing else. When someone says "the RBAC," ask which one.

## The audit trail

Every tool-use by every role is logged, append-only, to `.audit/agent-actions.log` at the workspace
root — one line per action, tagged with the active role, written by a base `PostToolUse` hook that
"no role can opt out" of ([`harnesses/base/hooks/audit-log.sh`](../../harnesses/base/hooks/audit-log.sh),
[`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)). The log is git-ignored and unreadable
to the agent (`Read(.audit/**)` is denied). Credentials are masked before each line is written and
long file bodies are cut short, so the log is safe to keep; it is also private to your user (mode
600). This is your record of what the agent actually did — the workspace's black box. (Claude surface: codex does not yet load project-scope hooks, so its trail is
approvals + git history — [`CODEX-PORT.md`](../../harnesses/CODEX-PORT.md) gap 4.)

## Security & data-residency posture

- **Secrets never touch the repos.** `.env` is git-ignored and denied to the agent; MCP credentials
  are per-harness environment variables, never literals.
- **Prefer local MCP for sensitive data.** "A remote MCP server is data egress, which matters on
  regulated accounts" ([`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)). On regulated /
  high-assurance accounts, a remote Figma or GitHub MCP server is a data-residency and disclosure
  question, not just a convenience trade-off — scope the Design harness's MCP accordingly.
- **Per-harness credential scoping** means a session touching client data can be wired differently
  from one touching only public research.

## Running it with a team

- **One role per person per task** keeps ownership clean; the chain stays walkable because each
  artefact has exactly one authoring role.
- **Branch per spec** (`spec/SPEC-<area>-<n>`) in `product-codebase`, referencing the spec ID in
  commits, ties every code change back to its contract.
- **Improvements to the framework itself** go upstream as harness PRs (see
  [Chapter 10](10-contributing-and-extending.md)); content stays in your private, git-ignored repos,
  so your fork's `main` stays clean and merges cleanly with upstream.

## An operator's weekly rhythm (suggested)

1. `scripts/doctor` — is the workspace structurally healthy?
2. `scripts/sync-status && scripts/sync-traceability && scripts/sync-retirement`: does every
   artefact carry a provenance header and postdate its evidence, cite its upstream, and name a
   successor when retired?
3. `design-lint` — any semantic gaps, orphans, or principle drift to queue?
4. Review pending **spec approvals** and **PR merges** — the two gates only you can pass.
5. `/spec-now` on the next slice — is it build-ready, or does it report blockers?
6. `scripts/graph-compile --check` — any dangling references or FK↔wikilink drift to clear? (The
   graph itself already rebuilt at session start.)

---

**Next:** [Contributing & extending →](10-contributing-and-extending.md)
