# harness-base

Shared control-plane machinery inherited by every role harness. Factor common parts
here; put only the per-role delta in `harness-discovery|definition|design|develop`.

Composition order at activation is **base → role** (role overrides base).

## Contents

| Path | Purpose |
|---|---|
| `skills/` | Cross-cutting skills (design-lint, design-conformance, design-query, quality-loop, workflow-update), composed into every role |
| `hooks/audit-log.sh` | Append-only audit trail of agent actions (both agents) |
| `hooks/scope-guard.sh` | Codex PreToolUse write-scope enforcement from each role's `scopes` manifest |
| `hooks/play-alert.sh` | Chiptune cues on turn/agent events (Claude only); optional macOS output-device pin + cue volume |
| `hooks/sound-alerts.sh` | Runtime backend for `/audio`: mute + output-device/volume control (writes `.audit/` flags) |
| `hooks/sounds/` | Cue tones — `generate.py` builds the committed `.wav`s (stdlib only, no runtime deps) |
| `commands/commit.md` | `/commit` — Conventional Commits helper |
| `commands/audio.md` | `/audio` — mute, pick the output device, set cue volume |
| `CLAUDE.md` | Base brain: house rules, product context navigation, commit conventions |
| `ROLE.md` | Agent-neutral shared responsibilities |

## MCP servers and credentials

What is per-harness is the set of MCP servers: each role's adapters wire only the servers that
role needs (`github` for every role, plus `figma-console` for Design and Develop). The
credentials are shared across roles. They live in one workspace `.env` (declared in
`.env.example`), which the `scripts/mcp/*` launcher wrappers read, and are never committed
as literals. **Prefer a local MCP server for anything touching sensitive client data:**
a remote MCP server means that data leaves your environment, which on regulated
(regulated / high-assurance) accounts is a data-residency and disclosure question, not
just a convenience trade-off.

> Schema note: the adapter shapes (`adapters/claude/settings.json`+`mcp.json`,
> `adapters/codex/config.toml`+`hooks.json`) express *intent*. Verify exact keys against
> current Claude Code / Codex CLI documentation before relying on them.
