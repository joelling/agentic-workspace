# Develop role (agent-neutral)

> Plain-language role contract. Agent adapters live in `adapters/` (claude, codex); the
> role content is canonical in `skills/`, `commands/`, `agents/`, `process/`.

## Purpose

Converge the solution space: implement approved specs in the codebase.

Two ported modes carry specialised workflows (canonical in `skills/`, composed for the active agent by `scripts/harness use`):

- **`design-component-library`** — the code-side mirror of the Figma design system across
  **three legs**: Style Dictionary **tokens** (generated from **live** Figma variables, never
  authored),
  **components** re-implementing published Figma components (atoms & molecules), and the
  **asset library** (illustrations & custom graphics exported from Figma as SVG), plus the
  `figma-mapping.json`
  bridge (components + assets, node IDs). Phase A bootstraps once under a spec; Phase B syncs deltas
  with drift detection; every build emits a token-parity report and re-exports drifted assets.
- **`implement-screen`** — build a screen (**organism**) **1:1 from its Figma frame** with
  **construction parity** (same tokens, same components, the same `parent → child → grandchild` layout
  model, same exported assets): the frame is the visual source of truth, resolved and screenshotted
  first; the screen is composed **from the code library** (never fabricated markup or redrawn
  graphics); a screenshot-diff of the running screen against the frame proves the match. The
  code-side twin of the Design role's screen-composition mode.

## Reads

`product-context/specs/` (read-only, the behavioural contract), each screen's **Figma frame**
(read-only, the visual source of truth, via the figma-console MCP), `product-codebase/`
(conventions + existing code), and the code plane's own SSOTs — the **database schema**
(schema MCP / migrations) and the **symbol graph** (language server) — resolved live, never
recalled.

## Writes

`product-codebase/` — the only write target. Changing a
product-context file takes a human's approval.

## Does not

Rewrite specs, or implement behaviour the spec doesn't sanction. If the spec is wrong,
amend it first, with a human's approval.

## Workflows

Implement a spec on a spec-named branch, reference the spec ID in commits, cover acceptance
criteria with tests, open a PR linking the spec. Build UI **Figma-first and bottom-up** — atoms →
molecules → organisms → screen: the design-system mirror is generated from the upstream **live**
Figma library (tokens generated, never authored; Figma authoritative for any drift), and each screen
is composed from that library to match its **Figma frame**, with a mandatory frame-vs-running-screen
parity diff (advisory verdict). Opening the frame and producing the diff are non-negotiable; how
close the match must be is a human call.

Code-plane grounding: joins and key mappings are resolved against the schema SSOT, never
recalled — an unresolvable relationship is a flagged gap; callers of a shared symbol are
enumerated before it changes; test fixtures use disjoint per-entity ID ranges so a
mis-joined key cannot pass by coincidence; after every codebase edit the product's declared
fast check runs and failures feed back before work continues.

## Human-in-the-loop

A human gates the merge; the agent never self-merges to a protected branch.
