# harness-definition

The **Definition** role harness — converge half of the problem diamond. Writes to
`product-context/requirements/`; reads `research/` (read-only).

Layout and inheritance model follow the harness template documented in **harness-discovery**'s
README (base machinery is copied into each role; behaviour is inherited via the composed
root `CLAUDE.md`). The only differences here are the write-scope (`requirements/`), the
sub-agent (`requirement-mapper`), and the command (`/draft-requirement`).

MCP credentials are per-harness via `${GITHUB_TOKEN}` (workspace-root `.env.example`), never
committed. Prefer local MCP for sensitive client data.
