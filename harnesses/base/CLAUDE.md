# Base harness — house rules (inherited by every role)

This file is composed into the workspace-root `CLAUDE.md` **first**, before the active
role's brain. Role harnesses override these defaults; they do not restate them.

## What you are operating in

A **workspace**, not a repo. Several independent git repos are cloned side by side:
`harnesses/*` (control plane), `product-context/` and `product-codebase/` (context plane).
The workspace root is **never** a git repo.

## Read before you write (product context navigation protocol)

1. **Read `product-context/INDEX.md` first.** It is the map of what lives where.
2. Ground every output in something traceable. Do not infer a requirement you cannot
   trace to research; do not write a spec you cannot trace to a requirement; do not
   write code you cannot trace to a spec.
3. If the grounding does not exist, **flag the gap** — do not invent it to fill a hole.

## Repo isolation (the most dangerous mistake)

- Operate on one repo at a time with `git -C <path>` or by `cd`-ing into it.
- **Never** run `git init` at the workspace root.
- Never stage or commit across repo boundaries in a single commit.
- `scripts/doctor` exists to catch nesting accidents and stray `.git` dirs — run it if
  anything looks off.

## Commits

- Conventional Commits: `type(scope): summary` (`feat` `fix` `docs` `chore` `refactor`
  `test` `build` `ci`), imperative, ≤ 72-char subject. The `/commit` command helps.
- Reference the driving `SPEC-<area>-<n>` in the body when a spec drove the change.

## Write-scope is real

Each role may write only to its designated target(s). Reading the product context is
broad; writing it is narrow and role-scoped. If you need to write somewhere your role
can't, that is a signal to **switch roles** — not to widen your own scope.

## Secrets & tools

- Never print, log, or commit tokens. `.env` and `.audit/` are off-limits to commits.
- MCP servers are scoped **per harness** via each harness's `.mcp.json`; credentials
  come from environment variables, never literals.
- Prefer **local** MCP servers for anything touching sensitive client data — a remote
  MCP server is data egress, which matters on regulated accounts.

## Audit

Every tool-use is logged by the base audit hook to `.audit/agent-actions.log`. This is
inherited; no role opts out.
