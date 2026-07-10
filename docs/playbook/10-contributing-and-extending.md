<!-- artifact: playbook ch.10 | mode: enablement | updated: 2026-07-10 | evidence: README.md, harnesses/base/process/00-cross-cutting.md, harnesses/base/ROLE.md, scripts/sync-base, harnesses/*/.claude/skills/workflow-update/SKILL.md -->

# 10 · Contributing & Extending

← [Operating & management](09-operating-and-management.md) · [Index](00-index.md) · next → [Reference & glossary](11-reference.md)

The harnesses are **shared** — you fork them, and improvements flow back upstream so everyone's fork
gets better. This chapter covers the upstream contribution flow, the disciplined way to change a
role's process, and how the framework is designed to extend beyond one agent.

## The contribution loop: fork, improve, PR upstream

Because your credentials, content, and runtime glue are all git-ignored, your fork's `main` stays
*just the framework* — so it always merges cleanly with upstream ([`README.md`](../../README.md):130–149):

```sh
# one-time: track the upstream you forked from
git remote add upstream https://github.com/joelling/agentic-workspace.git

# make your change on a branch and open a PR to upstream
git switch -c improve-design-harness
#   …edit harnesses/design/…
git commit -am "feat(design): sharpen the spec-writer prompt"
git push origin improve-design-harness          # then open a PR to joelling/agentic-workspace

# pull in others' harness updates any time
git fetch upstream && git merge upstream/main
```

**What belongs upstream:** anything in the control plane — harness brains, skills, sub-agents,
commands, hooks, permissions, scripts, templates. **What never goes upstream:** your content
(`product-context` / `product-codebase`), your `.env`, your `workspace.manifest.local.yaml`, and the
runtime glue (`.claude`, `.mcp.json`, `CLAUDE.md`, `.harness`, `.audit/`) — all git-ignored by design
([`README.md`](../../README.md):169–172).

## Changing how a role works: `workflow-update`

Never hand-edit a `SKILL.md` and a `process/` chapter separately — they will drift. The **process
chapter is the single source of truth**; the `workflow-update` skill edits it and **propagates** the
change to that role's `.claude/skills/<name>/SKILL.md` and role `CLAUDE.md`
([`harnesses/base/process/00-cross-cutting.md`](../../harnesses/base/process/00-cross-cutting.md)):

> "Each role's `process/` directory is the single source of truth for that role's modes; humans
> describe the change, this skill makes the edit plus full propagation … so the skill surface never
> drifts from the spec." — the `workflow-update` skill

Use it for: adding or changing a mode, changing dependencies or triggers, or any change to how a role
operates. It writes the control plane (`harnesses/<role>/**`) and nothing else. Triggers: "update the
process", "add a mode", "change dependencies", "fix the process".

## Adding or adjusting a skill or sub-agent

The uniform anatomy of a harness makes extension mechanical:

- **A skill** is a `harnesses/<role>/.claude/skills/<name>/SKILL.md` (plus any `templates/`), with a
  process chapter as its SSOT. Add role-specific skills through `workflow-update` so the chapter and
  skill stay in lockstep.
- **A cross-cutting skill** (available in every role) lives canonically in
  `harnesses/base/.claude/skills/` and is copied into each role by
  [`scripts/sync-base`](../../scripts/sync-base). If you add or change a base skill or the shared
  `/commit` command, **run `sync-base`** so every role gets the update — activation only symlinks the
  active role, so the copies must be refreshed.
- **A sub-agent** is a `harnesses/<role>/.claude/agents/<name>.md` with frontmatter scoping its tools
  (e.g. Develop's read-only `code-reviewer` and write-scoped `test-author`). Slash commands invoke
  sub-agents to do focused work.
- **A slash command** is a `harnesses/<role>/.claude/commands/<name>.md` with `allowed-tools`
  frontmatter.

After any control-plane change, run `scripts/doctor` to confirm you haven't broken structural
invariants, and (for base changes) `scripts/sync-base` to propagate.

## Evolving the graph schema

The knowledge graph's vocabulary — node kinds, edge kinds, diagnostics, severity — lives in a
human/machine twin: [`harnesses/base/GRAPH-SCHEMA.md`](../../harnesses/base/GRAPH-SCHEMA.md) and
[`scripts/graph-schema.json`](../../scripts/graph-schema.json). To add or change a node/edge kind
([`harnesses/base/GRAPH-SCHEMA.md`](../../harnesses/base/GRAPH-SCHEMA.md)):

1. Edit **both** files together and bump `schema_version` on any shape change.
2. **Alias-deprecate, never remove** — an old token/label stays recognised (mapped to its successor)
   and raises a migration diagnostic; IDs are never reused (retire-don't-delete).
3. Propagate with `workflow-update` if the change touches role process chapters or skills, and run
   `scripts/sync-base` after editing base skills.

Two rules keep this safe to evolve: **`graph-compile` is the only tool allowed to parse graph
structure out of the markdown** (nothing else may regex the corpus for structure), and downstream
readers of `graph.json` are insulated — adding a kind changes only the schema pair. The fixture-vault
regression test ([`scripts/tests/run`](../../scripts/tests/run)) is a permanent golden test that keeps
the single parser honest; run it after any change to `graph-compile` or the schema.

## Extending config: MCP, permissions, hooks

- **MCP servers** are per-harness in `.mcp.json`, credentials via env vars named in `.env.example`.
  Add a server to the role that needs it; keep secrets out of the file. Prefer local servers for
  sensitive data.
- **Write-scope** is per-harness in `.claude/settings.json` allow/deny lists. Widening a role's scope
  is a deliberate, reviewable control-plane change — not something to do to unblock a task (the base
  rule is "switch roles, don't widen scope").
- **Hooks** are registered in `settings.json`; the base audit hook is inherited by every role via the
  copied machinery. A new cross-cutting hook belongs in base + `sync-base`.

## Extending beyond Claude Code: the agent-neutral seam

The framework is not locked to one CLI agent. Each role's responsibilities are stated twice:

- **`ROLE.md`** — plain-language, agent-independent responsibilities. Keeps agent-specific syntax out
  deliberately, "so a different agent (e.g. `AGENTS.md`) would reference this same file"
  ([`harnesses/base/ROLE.md`](../../harnesses/base/ROLE.md)).
- **`.claude/` + `CLAUDE.md`** — the Claude Code adapter that implements those responsibilities.

To support another agent, you would add its adapter alongside `.claude/`, referencing the same
`ROLE.md`. The method (the `process/` chapters, the ID grammar, the registers) is agent-neutral; only
the adapter is vendor-specific.

## A quick checklist for a clean contribution

1. Branch off your fork; make the change in `harnesses/**` or `scripts/**` only.
2. If it changes a role's process, drive it through `workflow-update` (chapter ⇄ skill ⇄ CLAUDE.md).
3. If it touches base machinery, run `scripts/sync-base`.
4. Run `scripts/doctor` — invariants still hold.
5. Conventional Commit; PR to `joelling/agentic-workspace`.
6. Keep all content, credentials, and glue out of the diff (they're git-ignored — verify with
   `git status`).

---

**Next:** [Reference & glossary →](11-reference.md)
