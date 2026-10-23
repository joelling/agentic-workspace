# harness-design

The **Design** role harness — the solution diamond. Writes to `product-context/specs/` and
`product-context/design/`; reads `requirements/` and `research/` (read-only). The **only**
harness that carries Figma.

Layout and inheritance model follow the harness template documented in **harness-discovery**'s
README. The deltas here are the write-scope (`specs/` + `design/`), the sub-agents
(`spec-writer`, `design-critic`), the command (`/draft-spec`), and the **Figma** MCP server.

## Skills & process

- **Craft** → `product-context/design/{interaction,visual,content,accessibility,research,governance}/`:
  `design-interaction`, `design-visual`, `design-content`, `design-accessibility`, `design-research`,
  `design-validation`, `design-governance`.
- **System architecture** (skill-carried, no `process/` chapter): `design-architecture` — owns the
  architecture family (`specs/architecture/INDEX.md` + `<concern>.md`: stack · data · runtime ·
  security · operations · quality) as the concrete technical layer — **sharded by concern from day 0**
  and grown, never split later. Provider bindings keyed `§INT-NN`, offline/idempotency contracts,
  topology map, ADR refs, and status-tagged unshipped design; mirrors evict via `/handoff`.
- **Synthesis / Develop loop**: `design-canvas` (→ `specs/`), `design-screen-compose` (umbrella),
  `design-prototype` → `product-context/design/{figma,prototype}/`.
- **Figma library**: `design-foundation-library` (umbrella) + `figma-tokens/-component/-inventory/-parking-lot/-audit/-docs/-library-mode`,
  and the composition sub-skills `figma-connect/-handoff/-file-setup/-page-setup/-screen-compose`
  → `product-context/design/foundation-library/`. Plugin API rules every Figma script follows: `figma-plugin-api`.

Process chapters: [`00-overview`](process/00-overview.md) (method index) ·
[`07-interaction`](process/07-interaction.md) · [`08-visual`](process/08-visual.md) ·
[`09-content`](process/09-content.md) · [`10-accessibility`](process/10-accessibility.md) ·
[`11-validation`](process/11-validation.md) (both `design-validation` + `design-research`) ·
[`12-governance`](process/12-governance.md) · [`13-canvas`](process/13-canvas.md) ·
[`15-screen-compose`](process/15-screen-compose.md) ·
[`16-prototype`](process/16-prototype.md) · [`17-foundation-library`](process/17-foundation-library.md).
Cross-cutting `design-lint` / `design-conformance` / `design-query` / `grilling` / `quality-loop` /
`workflow-update` (plus the `handoff` queue) are inherited from base.

## MCP

- `github` — launched by `scripts/mcp/github-mcp`, which reads `GITHUB_TOKEN` from the workspace `.env`.
- `figma-console` — launched by `scripts/mcp/figma-console-mcp`; drives Figma Desktop over the local
  Desktop Bridge plugin. `FIGMA_TOKEN` (read from `.env`) is optional, used only for its REST fallback. Keeping the
  bridge local means client files never pass through a cloud server, which matters on regulated
  accounts.

Figma's official MCP server (tools from a server named `Figma`) can also read and write files and ships its own skills, but no harness wires it; the `figma-*` skills are written for figma-console's tools.

Credentials live in the one workspace `.env` that every role shares, and are never committed (see `.env.example`).
