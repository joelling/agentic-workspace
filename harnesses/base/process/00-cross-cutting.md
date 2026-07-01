# Cross-cutting modes (base) — process chapter

> Method SSOT for the three modes that ride above the role split. Their skills live in
> `harnesses/base/.claude/skills/` and are carried into every role. Read-only reference — change
> it through the `workflow-update` skill, which propagates to the SKILL.md files.

## The operational lens — Ingest / Query / Lint

Every mode in the workspace does one of three kinds of work (a cross-cutting lens orthogonal to
which role owns it):

- **Ingest** — produce authoritative artefacts from raw inputs or upstream artefacts (most
  Discovery / Definition / Design modes).
- **Query** — aggregate the corpus into a retrieval surface (`design-query`).
- **Lint** — cross-check artefacts for drift, gaps, or principle violations (`design-lint`).

## The three modes

| Mode | Kind | What it does | Outputs |
|---|---|---|---|
| `design-lint` | Lint | cross-role health check over `product-context` | advisory findings (chat by default; persisted only within the active role's scope) |
| `design-query` | Query | cited Q&A across the corpus, backed by the ClawVault graph | answers + gated file-backs; `.clawvault/graph-index.json` via `scripts/clawvault-index` |
| `workflow-update` | — | edits a role's `process/` chapter and propagates to its skills + CLAUDE.md | harness files only (control plane) |

## Where outputs land

- **Lint** never auto-persists. It presents findings; if asked to save, it writes only where the
  active role may write.
- **Query** reads the corpus + graph; its only durable side effect is the ClawVault index (a
  script) and, on confirmation, synthesis pages or file-backs inside the active role's scope.
- **Workflow-update** writes the control plane (`harnesses/<role>/**`) and nothing else.

## Reconciliations recorded during the port

Which upstream subsystems were folded or retired — and why — is recorded in
[`harnesses/PORT-AUDIT.md`](../../PORT-AUDIT.md), kept out of the live method so this chapter reads
as a clean, generic reference. The net shape: the graph layer is **ClawVault** over
`product-context` (`scripts/clawvault-index`), the aggregated requirements view is native to
`product-context/requirements/`, and the human view is Obsidian/ClawVault.
