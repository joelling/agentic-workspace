# harness-design

The **Design** role harness — the solution diamond. Writes to `product-context/specs/` and
`product-context/design/`; reads `requirements/` and `research/` (read-only). The **only**
harness that carries Figma.

Layout and inheritance model follow the harness template documented in **harness-discovery**'s
README. The deltas here are the write-scope (`specs/` + `design/`), the sub-agents
(`spec-writer`, `design-critic`), the command (`/draft-spec`), and the **Figma** MCP server.

## MCP

- `github` — via `${GITHUB_TOKEN}`.
- `figma` — via `${FIGMA_TOKEN}`. **Prefer the local Figma Dev Mode MCP server for sensitive
  client data**; a remote/cloud Figma server is data egress, which matters on regulated
  (regulated / high-assurance) accounts. Swap the `figma` entry for the local server when
  handling client-confidential material.

Credentials are per-harness and never committed (see workspace-root `.env.example`).
