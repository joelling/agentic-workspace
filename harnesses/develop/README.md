# harness-develop

The **Develop** role harness — converge half of the solution diamond. The **only** harness
with write access to `product-codebase/`; it has **no** product-context write access. Reads
`product-context/specs/` (read-only).

Layout and inheritance model follow the harness template documented in **harness-discovery**'s
README. The deltas here are the write-scope (`product-codebase/`, no product context write), the
sub-agents (`code-reviewer`, `test-author`), the command (`/implement-spec`), and the post-edit
verify hook (`hooks/verify-edit.sh` — runs the product's declared `verify:fast` check after every
codebase edit and feeds failures back; opt-in by convention, Claude surface).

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

The `/implement-spec` command orchestrates both, **Figma-first and test-first**: it opens each
screen's frame, grows the library if needed, composes the screen, and produces a
frame-vs-running-screen parity diff. Around the build sit four method & gate modes:

- **`codebase-design`** — deep modules at clean seams (the shared module/interface/seam
  vocabulary, the deletion test, design-it-twice) → decisions in the PR/spec thread.
- **`tdd`** — red→green vertical slices at pre-agreed seams; each AC → ≥1 legibly-named test.
- **`diagnosing-bugs`** — the six-phase feedback-loop discipline; regression test before fix.
- **`quality-conformance`** — provisions the product-plane ISO 5055 gate (`audit:code` + the
  rule→CWE→characteristic manifest) in product CI.

Process chapters: [`00-overview`](process/00-overview.md) (method index) ·
[`18-component-library`](process/18-component-library.md) ·
[`19-implement-screen`](process/19-implement-screen.md) ·
[`20-codebase-design`](process/20-codebase-design.md) · [`21-tdd`](process/21-tdd.md) ·
[`22-diagnosing-bugs`](process/22-diagnosing-bugs.md) ·
[`23-quality-conformance`](process/23-quality-conformance.md). Cross-cutting
`design-lint` / `design-conformance` / `design-query` / `grilling` / `quality-loop` / `workflow-update`
(plus the `handoff` queue) are inherited from base.

The `github` and `figma-console` MCP servers read their tokens from the workspace `.env`
through the `scripts/mcp/` wrappers; tokens are never committed. Two optional **code-plane SSOT slots** — a read-only schema/database MCP and a
language-server MCP — are wired per product in both adapters (`doctor` asserts MCP parity); they
back the "schema-grounded queries" and "blast radius" rules in the role's
[`CLAUDE.md`](CLAUDE.md).
