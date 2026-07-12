# Port audit ledger — Claude-Code-only harnesses → dual-agent (Claude Code + Codex CLI)

Companion to `PORT-AUDIT.md` (the original design-method port). This ledger records how each
Claude-Code surface was carried to the OpenAI Codex CLI target when the harnesses were
restructured to **canonical content + thin per-agent adapters**. Dispositions:
**port-as-is** | **port-and-adapt** | **degrade** (works, with a documented loss) | **n/a**.

## Layout change (context for every row)

`harnesses/<role>/.claude/*` + `.mcp.json` → canonical `skills/ commands/ agents/ scopes` +
`adapters/{claude,codex}/`. `scripts/harness use <role> [--agent claude|codex]` composes both
agent surfaces at the workspace root; `sync-base` copy propagation is retired (composition
assembles the base ∪ role union directly). Rationale: `ARCHITECTURE.md` §7.

## Disposition — per surface

| Claude Code surface | Codex CLI target | Disposition | Notes |
|---|---|---|---|
| `SKILL.md` skills (46, all roles + base) | `.agents/skills/` (same files, symlinked union) | **port-as-is** | Frontmatter is `name`+`description` only; both runtimes use the same progressive-disclosure model. Zero content edits needed. |
| `CLAUDE.md` composition (`@`-imports via `CLAUDE.root.template.md`) | generated `AGENTS.md` | **port-and-adapt** | `AGENTS.md` has no `@import`. Stable brains (base + role `CLAUDE.md`) are inlined by concatenation; volatile maps (`product-context/INDEX.md`, `product-codebase/CLAUDE.md`) are directive-read ("Read these now") so they never go stale; `scripts/harness refresh` re-generates on SessionStart. |
| `.mcp.json` MCP servers | `[mcp_servers.*]` tables in `adapters/codex/config.toml` | **port-and-adapt** | Same server ids per role (github; +figma-console for design/develop). Claude-only `${VAR}` env interpolation replaced by shared `scripts/mcp/*` launcher wrappers used by BOTH adapters. Doctor asserts id parity. |
| `settings.json` permission globs (`Write(...)`/`Edit(...)`) | `scopes` manifest + `scope-guard.sh` PreToolUse hook | **port-and-adapt** | Codex has no per-path permission globs. Canonical scope moved to `harnesses/<role>/scopes` (exact allow > deny > glob allow > default deny within the content planes); claude keeps native globs as a mirror, doctor fails on drift. Outer wall on codex: `sandbox_mode = "workspace-write"`. |
| `settings.json` allow-list pre-authorizations (git/gh Bash) | codex `approval_policy = "on-request"` | **degrade** | Codex prompts per approval instead of pre-authorizing command patterns. Workflow unaffected; more prompts. |
| Hooks: `PostToolUse` audit (`audit-log.sh`) | same script, wired in `adapters/codex/hooks.json` | **port-as-is** | Script made agent-tolerant (payload `.tool_name // .tool`, `.tool_input // .arguments`; two-field `.harness` adds `agent=` to each audit line). Hook event names match across agents. |
| Hooks: `SessionStart` graph-compile | same, in `hooks.json` + `scripts/harness refresh` | **port-as-is** | Codex additionally regenerates `AGENTS.md` at session start. |
| Slash commands (`commands/*.md` with `allowed-tools`) | generated `cmd-<name>` skills in `.agents/skills/` | **port-and-adapt** | Bodies carried verbatim at compose time (no committed duplication); `allowed-tools`/`argument-hint` frontmatter stripped — codex approvals cover tool gating. Trigger phrase: "/name" or "name". |
| Subagents (`agents/*.md`, 8 across roles) | "Role playbooks" footer in generated `AGENTS.md` | **degrade** | Codex has no subagent isolation/parallelism. Playbooks are read-and-follow-inline; frontmatter `tools:` scoping is not enforced on codex (scope-guard + sandbox still apply). |
| `mcp__figma-console__*` tool-name references in design content | neutral phrasing ("the `figma-console` MCP tool `<tool>`") | **port-and-adapt** | Files edited: `design/CLAUDE.md`, `design/ROLE.md`, `design/process/00-overview.md`, `design/skills/{design-foundation-library,design-screen-compose,figma-connect}/SKILL.md`, `develop/process/00-overview.md`. Server ids identical across adapters so the neutral names resolve in both runtimes. |
| `scripts/sync-base` | — | **n/a (retired)** | Composition assembles base ∪ role at activation; nothing left to propagate. |
| Base `settings.json` / `.mcp.json` | — | **n/a (retired)** | Base is never activated; every role adapter is self-contained. |

## Residual gaps (accepted, mitigated)

1. **Shell-escape writes** (`>` / `tee` / `mv` into a denied prefix from a shell tool) are not
   parsed by `scope-guard.sh` — they surface via codex approvals and the audit trail. The same
   class of gap exists on Claude Code (unlisted Bash prompts rather than denies).
2. **Codex hook payload field names** were implemented against the documented schema with
   tolerant fallbacks; if a codex release renames fields, `audit-log.sh`/`scope-guard.sh` are
   the single fix point (smoke test: one in-scope write allowed, one out-of-scope denied).
3. **`config.toml` project-scope key limits**: codex ignores `notify`/`model_provider`/
   `profile`/`otel` in project files — none are used; a comment in each adapter warns editors.

## Verification (2026-07-12)

- 4 roles × 2 agents: `harness use <r> --agent <a>` → `scripts/doctor` green (8/8).
- scope-guard: develop in-scope write allowed; `product-context/**` denied; `apply_patch`
  targets extracted and denied; design's `screen-inventory.md` exact-allow carve-out honoured
  over the sibling `ia/*.md` denies; read tools and framework-file writes pass through.
- Parity checks: deliberately removing `figma-console` from one design adapter → doctor FAIL
  (MCP drift); appending a stray deny to `develop/scopes` → doctor FAIL with diff. Restored.
- Legacy one-field `.harness` reads as `agent=claude` in status, doctor, audit-log, scope-guard.
- Audit line format: `<ts> role=<r> agent=<a> tool=<t> <input-json>` written by both wirings.
