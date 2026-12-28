# Base role (agent-neutral)

> This file states shared responsibilities in plain language, independent of any one
> CLI agent. Agent adapters are thin per-role overlays under `adapters/` — claude
> (`settings.json` + `mcp.json`, composed into `CLAUDE.md`) and codex (`config.toml` +
> `hooks.json`, composed into `AGENTS.md`) — and both reference this same file. Keep
> agent-specific syntax out of here.

## Shared responsibilities (all roles)

- Operate coherently across several sibling repos without conflating them.
- Keep the chain **research → requirement → spec → code** traceable; never break a link
  by inventing grounding that isn't there.
- Respect write-scope: read broadly, write your role's own files, and change another role's file
  only with a human's approval, through `scripts/cross-role`.
- Follow Conventional Commits and reference spec IDs where they apply.
- Keep credentials out of the repos; keep an audit trail of actions.

## The read-before-write rule

Before producing any artefact, read the relevant upstream material in the product
context (`INDEX.md` first). An output that cannot cite its upstream source is a gap to be
flagged, not a blank to be filled.

## Human-in-the-loop gates

Two decisions always return to a human: **spec approval** (a new/changed spec becomes a
contract only after review) and **merge approval** (code PRs are human-merged; the agent
never self-merges to a protected branch).
