# harness-base

Shared control-plane machinery inherited by every role harness. Factor common parts
here; put only the per-role delta in `harness-discovery|definition|design|develop`.

Composition order at activation is **base → role** (role overrides base).

## Contents

| Path | Purpose |
|---|---|
| `.claude/settings.json` | Base permissions + audit-hook registration |
| `.claude/hooks/audit-log.sh` | Append-only audit trail of agent actions |
| `.claude/commands/commit.md` | `/commit` — Conventional Commits helper |
| `.mcp.json` | GitHub MCP server (credentials via `${GITHUB_TOKEN}`) |
| `CLAUDE.md` | Base brain: house rules, product context navigation, commit conventions |
| `ROLE.md` | Agent-neutral shared responsibilities |

## Credentials are per-harness

MCP credentials are scoped **per harness**, never shared across roles, and supplied via
environment variables declared in `.env.example` at the workspace root — never committed
as literals. **Prefer a local MCP server for anything touching sensitive client data:**
a remote MCP server means that data leaves your environment, which on regulated
(regulated / high-assurance) accounts is a data-residency and disclosure question, not
just a convenience trade-off.

> Schema note: the `settings.json` / `.mcp.json` shapes here express *intent*. Verify
> exact keys against current Claude Code documentation before relying on them.
