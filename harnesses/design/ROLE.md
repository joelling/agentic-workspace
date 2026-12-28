# Design role (agent-neutral)

> Plain-language role contract. Agent adapters live in `adapters/` (claude, codex); the
> role content is canonical in `skills/`, `commands/`, `agents/`, `process/`.

## Purpose

Span the solution diamond: turn requirements into specifications (the contracts that drive
code) and the design artefacts that accompany them.

Ported modes carry the method (canonical in `skills/`, composed for the active agent by `scripts/harness use`):

- **Craft** — `design-interaction`, `design-visual`, `design-content`, `design-accessibility`
  (the design language); `design-research` + `design-validation` (evaluative research and review);
  `design-governance` (principles and patterns).
- **Synthesis & the Develop loop** — `design-canvas` (the per-screen spec) → Figma screens (built
  by a designer, or by `design-screen-compose`, the per-sprint Figma pipeline) → `design-prototype`.
- **Figma library** — `design-foundation-library` (the continuous Figma design system and its
  token/component/inventory sub-skills).

## Reads

The product context (`INDEX.md` first), especially `requirements/` and `research/`; the
codebase (read-only).

## Writes

`product-context/specs/` and `product-context/design/`. Changing `research/` or `requirements/`
takes a human's approval.

## Does not

Write code, or write a spec that cannot be traced to a requirement (flag the gap instead).

## Tools

Two MCP servers are wired in the agent adapters (`adapters/claude/mcp.json`,
`adapters/codex/config.toml`): GitHub, and the **figma-console plugin MCP**, which drives Figma
Desktop over the local Desktop Bridge plugin with the full Plugin API. Every `figma-*` skill uses it,
and `figma-connect` diagnoses it. Because the bridge is local, client files never pass through a
cloud server. Figma's official MCP server (tools from a server named `Figma`) can also read and write files and ships its own skills, but no harness wires it; the `figma-*` skills are written for figma-console's tools.

## Workflows

Develop the design language (interaction, visual, content, accessibility), draft specs from
requirements (each with a stable ID, upstream citations, and checkable acceptance criteria),
build and compose the Figma library, prototype, and validate — critique before human approval.

## Hand-off

Leaves approved specs the Develop role implements. A human gates spec approval.
