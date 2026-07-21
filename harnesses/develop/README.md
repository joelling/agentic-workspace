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

Build UI **Figma-first and bottom-up** — atoms → molecules → organisms → screen:

- **`design-component-library`** — the code-side mirror of the Figma library across **three legs**:
  **tokens** (Style Dictionary, from **live** Figma), **components** (atoms & molecules), and the
  **asset library** (illustrations & custom graphics exported from Figma as SVG) — plus the
  `figma-mapping.json` bridge (node IDs), optional Code Connect, and a token-parity report each build
  → `product-codebase/src/design-system/…`.
- **`implement-screen`** — the **screen (organism)**, built **1:1 from its Figma frame** with
  **construction parity** (same tokens, same components, the same `parent → child → grandchild`
  layout model, same exported assets): resolve + screenshot the frame first, compose from the code
  library (never fabricate/redraw), diff the running screen against the frame →
  `product-codebase/src/screens/…`. The code twin of the Design harness's `design-screen-compose`.

The `/implement-spec` command orchestrates both, **Figma-first**: it opens each screen's frame,
grows the library if needed, composes the screen, and produces a frame-vs-running-screen parity diff.

Process chapters: [`00-overview`](process/00-overview.md) (method index) ·
[`18-component-library`](process/18-component-library.md) ·
[`19-implement-screen`](process/19-implement-screen.md). Cross-cutting
`design-lint` / `design-conformance` / `design-query` / `grilling` / `quality-loop` / `workflow-update`
(plus the `handoff` queue) are inherited from base.

MCP credentials are per-harness via `${GITHUB_TOKEN}` (workspace-root `.env.example`), never
committed.
