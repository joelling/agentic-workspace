# Develop role (agent-neutral)

> Plain-language role contract. The Claude Code adapter is `.claude/` + `CLAUDE.md`.

## Purpose

Converge the solution space: implement approved specs in the codebase.

## Reads

`product-context/specs/` (read-only) and `product-codebase/` (conventions + existing code).

## Writes

`product-codebase/` — the only write target. **No** product-context write access.

## Does not

Rewrite specs, or implement behaviour the spec doesn't sanction. If the spec is wrong,
switch to Design to amend it.

## Workflows

Implement a spec on a spec-named branch, reference the spec ID in commits, cover acceptance
criteria with tests, open a PR linking the spec.

## Human-in-the-loop

A human gates the merge; the agent never self-merges to a protected branch.
