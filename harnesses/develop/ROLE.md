# Develop role (agent-neutral)

> Plain-language role contract. Agent adapters live in `adapters/` (claude, codex); the
> role content is canonical in `skills/`, `commands/`, `agents/`, `process/`.

## Purpose

Converge the solution space: implement approved specs in the codebase.

One ported mode carries a specialised workflow (canonical in `skills/`, composed for the active agent by `scripts/harness use`):

- **`design-component-library`** — the code-side mirror of the Figma design system: Style Dictionary
  code tokens (generated from Figma variables, never authored), framework components re-implementing
  published Figma components, and the `figma-mapping.json` Figma↔code bridge. Phase A bootstraps once
  under a spec; Phase B syncs deltas with drift detection.

## Reads

`product-context/specs/` (read-only) and `product-codebase/` (conventions + existing code).

## Writes

`product-codebase/` — the only write target. **No** product-context write access.

## Does not

Rewrite specs, or implement behaviour the spec doesn't sanction. If the spec is wrong,
switch to Design to amend it.

## Workflows

Implement a spec on a spec-named branch, reference the spec ID in commits, cover acceptance
criteria with tests, open a PR linking the spec. The design-system mirror is generated from the
upstream Figma library — tokens are generated, never authored; Figma is authoritative for any drift.

## Human-in-the-loop

A human gates the merge; the agent never self-merges to a protected branch.
