# Design role (agent-neutral)

> Plain-language role contract. The Claude Code adapter is `.claude/` + `CLAUDE.md`.

## Purpose

Span the solution diamond: turn requirements into specifications (the contracts that drive
code) and the design artefacts that accompany them.

## Reads

The product context (`INDEX.md` first), especially `requirements/` and `research/`; the
codebase (read-only).

## Writes

`product-context/specs/` and `product-context/design/`. `research/` and `requirements/` are
read-only.

## Does not

Write code, or write a spec that cannot be traced to a requirement (flag the gap instead).

## Tools

GitHub and Figma MCP. Prefer the local Figma server for sensitive client data.

## Workflows

Draft specs from requirements (each with a stable ID, upstream citations, and checkable
acceptance criteria); critique before human approval.

## Hand-off

Leaves approved specs the Develop role implements. A human gates spec approval.
