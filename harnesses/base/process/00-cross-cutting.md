# Cross-cutting modes (base) — process chapter

> Index of the cross-cutting modes that ride above the role split. Their skills live in
> `harnesses/base/skills/` (handoff's surface is instead a command + CLI) and are carried into
> every role. Each skill holds its own steps and rules; there is no per-mode chapter for them,
> except handoff's (`01-handoff.md`). Change them through the `workflow-update` skill.

## The operational lens — Ingest / Query / Lint

Every mode in the workspace does one of three kinds of work (a cross-cutting lens orthogonal to
which role owns it):

- **Ingest** — produce authoritative artefacts from raw inputs or upstream artefacts (most
  Discovery / Definition / Design modes).
- **Query** — aggregate the corpus into a retrieval surface (`design-query`).
- **Lint** — cross-check artefacts for drift, gaps, or principle violations (`design-lint`).

(Three modes — `workflow-update`, `handoff`, and `grilling` — are **coordination**, not artefact
work, so they sit outside this triad; their `Kind` is `—`.)

## The modes

| Mode | Kind | What it does | Outputs |
|---|---|---|---|
| `design-lint` | Lint | cross-role health check over `product-context` | advisory findings (chat by default; persisted only within the active role's scope) |
| `design-conformance` | Lint | material lint across both planes — specs *reference* the token/Figma SSOT, code *uses* the token var | two toolchain-free canary reports (`scripts/sync-spec-conformance`, `scripts/sync-token-conformance`), folded into design-lint; the blocking `lint:design` gate lives inside each UI product-codebase |
| `design-query` | Query | cited Q&A across the corpus, backed by the ClawVault graph | answers + gated file-backs; `.clawvault/graph-index.json` via `scripts/graph-compile` |
| `quality-loop` | Lint | ISO 5055 weakness loop over the framework's own executable surface (every python and POSIX-sh file outside the scanner's excluded directories): scan → fix or reasoned-waive → re-scan | findings from `scripts/quality-gate`; fixes/waivers on the control plane only (mapping: `docs/ISO-5055.md`) |
| `grilling` | — | recommendation-bearing interrogation of a plan/decision: dependency-ordered, one question per turn, every question paired with a recommended answer; act only after confirmed shared understanding | none — resolved decisions land in the active thread (and whatever artefact the active role normally records rationale in) |
| `workflow-update` | — | changes how a role works: edits each fact in its one home (skill, chapter, role brain) and updates the trigger fixtures (`scripts/evals/fixtures/triggers.jsonl`) | harness files only (control plane) |
| `handoff` | — | durable **any-role → any-role** queue for work a session finds but does not own; routes each finding to its owning role | append-only records in each actor's own content-repo `handoffs/`; status derived at read. See [`01-handoff.md`](01-handoff.md) |

## Where outputs land

- **Lint** never auto-persists. It presents findings; if asked to save, it writes only where the
  active role may write.
- **Design-conformance** reports through its two sync canaries; the blocking gate
  (`lint:design`) is provisioned inside the product codebase — never the framework repo.
- **Quality-loop** fixes land on the control plane (`scripts/`, `harnesses/*/hooks/`) — the one
  surface every role may repair; both content planes stay untouched.
- **Query** reads the corpus + graph. Its durable side effects are what `scripts/graph-compile`
  writes (`.graph/graph.json`, the ClawVault index and the generated block of `INDEX.md`) and,
  on confirmation, synthesis pages or file-backs inside the active role's scope.
- **Grilling** writes nothing — it elicits decisions; recording them belongs to the active
  role's normal artefacts.
- **Workflow-update** writes the control plane (`harnesses/<role>/**`) and nothing else.
- **Handoff** writes only the active role's own content-repo `handoffs/` dir (via
  `scripts/handoff`); status is derived by pairing events across both repos, never stored. Never
  the root framework repo, never the other plane, never a role's product artefacts.

## Reconciliations recorded during the port

Which upstream subsystems were folded or retired — and why — is recorded in
[`harnesses/PORT-AUDIT.md`](../../PORT-AUDIT.md), kept out of the live method so this chapter reads
as a clean, generic reference. Dispositions for the external skills port (2026-07 — the source
of `grilling` and the Develop method modes) live in
[`harnesses/SKILLS-PORT.md`](../../SKILLS-PORT.md). The net shape: the graph layer is **ClawVault** over
`product-context` (`scripts/graph-compile`), the aggregated requirements view is native to
`product-context/requirements/`, and the human view is Obsidian/ClawVault.
