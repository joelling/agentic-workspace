# harness-definition

The **Definition** role harness — converge half of the problem diamond. Writes to
`product-context/requirements/`; reads `research/` (read-only).

Layout and inheritance model follow the harness template documented in **harness-discovery**'s
README (base machinery lives once in `harnesses/base/` and is composed into the workspace root
alongside the role's own; behaviour is inherited via the composed root `CLAUDE.md`). The only differences here are the write-scope (`requirements/`), the
and the command (`/draft-requirement`, which drafts from a requirement candidate or from research through the mode that owns it).

## Skills & process

- **`design-journeys`** — journey maps, service blueprints, task flows → `requirements/journeys/…`, `requirements/service-blueprints/…`.
- **`design-process-flows`** — process logic + business-rules register → `requirements/process-flows/…`.
- **`design-stories`** — story map, walking skeleton, release slices → `requirements/stories/…`.
- **`design-ia`** — screen inventory, sitemap, navigation, RBAC, data dictionary, notifications → `requirements/ia/…`.

Process chapters: [`00-overview`](process/00-overview.md) (method index) ·
[`03-journeys`](process/03-journeys.md) · [`04-process-flows`](process/04-process-flows.md) ·
[`05-stories`](process/05-stories.md) · [`06-ia`](process/06-ia.md). Cross-cutting
`design-lint` / `design-conformance` / `design-query` / `grilling` / `quality-loop` / `workflow-update`
(plus the `handoff` queue) are inherited from base.

The `github` MCP server reads `GITHUB_TOKEN` from the workspace `.env` through
`scripts/mcp/github-mcp`; the token is never committed. Prefer local MCP for sensitive client data.
