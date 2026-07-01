# harness-develop

The **Develop** role harness — converge half of the solution diamond. The **only** harness
with write access to `product-codebase/`; it has **no** product-context write access. Reads
`product-context/specs/` (read-only).

Layout and inheritance model follow the harness template documented in **harness-discovery**'s
README. The deltas here are the write-scope (`product-codebase/`, no product context write), the
sub-agents (`code-reviewer`, `test-author`), and the command (`/implement-spec`).

This enforced asymmetry — codebase write, no product context write — is what keeps the spec authoritative:
Develop consumes specs, it does not rewrite them mid-implementation.

## Skills & process

- **`design-component-library`** — the code-side mirror of the Figma library (Style Dictionary
  tokens, framework components, `figma-mapping.json` bridge, optional Code Connect) →
  `product-codebase/src/design-system/…`.

Process chapters: [`00-overview`](process/00-overview.md) (method index) ·
[`18-component-library`](process/18-component-library.md). Cross-cutting
`design-lint` / `design-query` / `workflow-update` are inherited from base.

MCP credentials are per-harness via `${GITHUB_TOKEN}` (workspace-root `.env.example`), never
committed.
