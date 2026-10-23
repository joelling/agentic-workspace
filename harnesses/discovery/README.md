# harness-discovery

The **Discovery** role harness — diverge half of the problem diamond. Writes research
synthesis to `product-context/research/`; reads everything else read-only.

## Skills & process

- **`design-discovery`** — study-driven processing of raw inputs into research → `research/studies/…` + project context.
- **`design-elicitation`** — stakeholder sessions deciding what to build → `research/elicitation/…`: session records plus the rolling requirement-candidate (`RC-NNN`) and open-question (`OQ-NNN`) registers, handed to Definition.
- **`design-user-models`** — personas, empathy maps, JTBD, behavioral archetypes → `research/user-models/…`.

The routing gate that decides which mode an input takes, and the steps every mode shares, live in
the role brain, [`CLAUDE.md`](CLAUDE.md). Process chapters explain why each mode is shaped as it is:
[`00-overview`](process/00-overview.md) (method index) · [`01-discovery`](process/01-discovery.md) ·
[`01b-elicitation`](process/01b-elicitation.md) · [`02-user-models`](process/02-user-models.md).
Cross-cutting `design-lint` / `design-conformance` / `design-query` / `grilling` / `quality-loop` /
`workflow-update` (plus the `handoff` queue) are inherited from base.

## This is the harness template

Definition, Design, and Develop follow the **same layout** as this harness, differing only
in their delta (sub-agents, commands, MCP servers, write-scope):

```
harnesses/<role>/
├── skills/               ← role skills (canonical, single copy)
├── commands/             ← role workflows as slash commands
├── agents/               ← role sub-agents (markdown + frontmatter; claude-native)
├── scopes                ← canonical write-scope manifest (mirrored in the claude adapter)
├── adapters/
│   ├── claude/           ← settings.json (permissions + hooks) · mcp.json
│   └── codex/            ← config.toml (sandbox + MCP) · hooks.json
├── CLAUDE.md             ← role brain (composed AFTER base, into CLAUDE.md / AGENTS.md)
└── ROLE.md               ← agent-neutral role definition
```

## Inheritance model (how "extends base" actually works)

- **Behaviour** (house rules, product context navigation, commit conventions) is inherited at runtime by
  the workspace-root `CLAUDE.md`, which `@`-imports `harnesses/base/CLAUDE.md` **before** this
  role's `CLAUDE.md` (see `scripts/harness`).
- **Machinery** is composed at activation: `scripts/harness use <role> [--agent claude|codex]`
  assembles the workspace root from base + role content plus both agents' adapters, so shared
  skills, commands, and hooks exist exactly once (in `harnesses/base/`) — no copy-syncing.

## Credentials

The `github` MCP server reads `GITHUB_TOKEN` from the workspace `.env` (see `.env.example`)
through `scripts/mcp/github-mcp`; the token is never committed. Prefer a **local** MCP server for sensitive client data;
a remote server is data egress, which matters on regulated accounts.
