# harness-discovery

The **Discovery** role harness — diverge half of the problem diamond. Writes research
synthesis to `product-context/research/`; reads everything else read-only.

## Skills & process

- **`design-discovery`** — study-driven processing of raw inputs into research → `research/studies/…` + project context.
- **`design-user-models`** — personas, empathy maps, JTBD, behavioral archetypes → `research/user-models/…`.

Process chapters: [`00-overview`](process/00-overview.md) (method index) ·
[`01-discovery`](process/01-discovery.md) · [`02-user-models`](process/02-user-models.md).
Cross-cutting `design-lint` / `design-query` / `workflow-update` are inherited from base.

## This is the harness template

Definition, Design, and Develop follow the **same layout** as this harness, differing only
in their delta (sub-agents, commands, MCP servers, write-scope):

```
harnesses/<role>/
├── .claude/
│   ├── settings.json     ← base permissions + audit hook + role write-scope
│   ├── agents/           ← role sub-agents (markdown + frontmatter)
│   ├── commands/         ← role workflows as slash commands
│   └── hooks/
│       └── audit-log.sh  ← copy of the base audit hook (synced from harness-base)
├── .mcp.json             ← MCP servers in scope for this role
├── CLAUDE.md             ← role brain (composed AFTER base)
└── ROLE.md               ← agent-neutral role definition
```

## Inheritance model (how "extends base" actually works)

- **Behaviour** (house rules, product context navigation, commit conventions) is inherited at runtime by
  the workspace-root `CLAUDE.md`, which `@`-imports `harness-base/CLAUDE.md` **before** this
  role's `CLAUDE.md` (see `scripts/harness`).
- **Machinery** (`.claude/` — settings, hooks, commands, agents) is directory-discovered and
  cannot be merged by reference, so each role carries its own copy. The audit hook here is a
  copy of `harness-base/.claude/hooks/audit-log.sh`; **re-sync it if the base hook changes.**

## Credentials

MCP credentials are per-harness, supplied via `${GITHUB_TOKEN}` (see workspace-root
`.env.example`) — never committed. Prefer a **local** MCP server for sensitive client data;
a remote server is data egress, which matters on regulated accounts.
