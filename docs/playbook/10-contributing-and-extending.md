<!-- artifact: playbook ch.10 | mode: enablement | updated: 2026-10-23 | evidence: README.md, harnesses/base/process/00-cross-cutting.md, harnesses/base/ROLE.md, scripts/harness, harnesses/base/skills/workflow-update/SKILL.md, harnesses/base/CLAUDE.md -->

# 10 · Contributing & Extending

← [Operating & management](09-operating-and-management.md) · [Index](00-index.md) · next → [Reference & glossary](11-reference.md)

The harnesses are **shared** — you fork them, and improvements flow back upstream so everyone's fork
gets better. This chapter covers the upstream contribution flow, the disciplined way to change a
role's process, and how the framework is designed to extend beyond one agent.

## The contribution loop: fork, improve, PR upstream

Because your credentials, content, and runtime glue are all git-ignored, your fork's `main` stays
*just the framework* — so it always merges cleanly with upstream ([`README.md`](../../README.md#contribute-a-harness-improvement-back)):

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
runtime glue (`.claude`, `.mcp.json`, `CLAUDE.md`, `.codex`, `.agents`, `AGENTS.md`, `.harness`, `.audit/`) — all git-ignored by design
([`README.md`](../../README.md#topology)).

## Changing how a role works: `workflow-update`

Never hand-edit a `SKILL.md` and a `process/` chapter separately — they will drift. The
**process chapter is the single source of truth**; the `workflow-update` skill edits it and
**propagates** the
change to that role's `skills/<name>/SKILL.md` and role `CLAUDE.md`
([`harnesses/base/process/00-cross-cutting.md`](../../harnesses/base/process/00-cross-cutting.md)):

> "Each role's `process/` directory is the single source of truth for that role's modes; humans
> describe the change, this skill makes the edit plus full propagation … so the skill surface never
> drifts from the spec." — the `workflow-update` skill

Use it for: adding or changing a mode, changing dependencies or triggers, or any change to how a role
operates. It writes the control plane (`harnesses/<role>/**`) and nothing else. Triggers: "update the
process", "add a mode", "change dependencies", "fix the process".

## Adding or adjusting a skill or sub-agent

The uniform anatomy of a harness makes extension mechanical:

- **A skill** is a `harnesses/<role>/skills/<name>/SKILL.md` (plus any `templates/` and reference
  files), with a process chapter beside it for the why. Each fact lives in one of the two, never
  both. Add role-specific skills through `workflow-update`, which keeps it that way. Skills are agent-portable (name+description frontmatter) and are composed
  into both agents' surfaces at activation. **Every skill keeps ≥ 1 verbatim trigger-fixture row**
  (`scripts/evals/fixtures/triggers.jsonl`) — `scripts/evals/run` gates the routing surface in CI,
  so a description edit that drops documented trigger vocabulary fails the build.
- **A cross-cutting skill** (available in every role) lives canonically in
  `harnesses/base/skills/` — composition unions it into the root on every `harness use`, so there
  is nothing to propagate or re-sync.
- **A sub-agent** is a `harnesses/<role>/agents/<name>.md` with frontmatter scoping its tools
  (e.g. Develop's read-only `code-reviewer` and write-scoped `test-author`). Slash commands invoke
  sub-agents to do focused work. Sub-agents are Claude-Code-native; on Codex they degrade to
  read-and-follow "playbooks" listed at the end of the generated `AGENTS.md`.
- **A slash command** is a `harnesses/<role>/commands/<name>.md` with `allowed-tools`
  frontmatter. On Codex each command is surfaced as a generated `cmd-<name>` skill.

After any control-plane change, run `scripts/doctor` to confirm you haven't broken structural
invariants (including adapter parity), then re-run `scripts/harness use <role>` to recompose. If
the change touched `scripts/` or `harnesses/*/hooks/`, also run `scripts/quality-gate` — CI runs
the same checks (plus the fixture suites and the ISO 5055 gate) on every PR.

### Writing a skill well

The authoring doctrine (adapted from an external MIT-licensed skills library — attribution and
license in [`THIRD_PARTY_NOTICES.md`](../../THIRD_PARTY_NOTICES.md), dispositions in
[`harnesses/SKILLS-PORT.md`](../../harnesses/SKILLS-PORT.md); the working checklist also
lives in the `workflow-update` skill):

- **Predictability is the root virtue.** A skill exists to wrangle determinism out of a
  stochastic system — the agent taking the same *process* every run, not producing the same
  output. Every rule below serves that.
- **The description is the routing surface — and it is tested.** This workspace routes
  model-invoked skills on their frontmatter descriptions, and `scripts/evals/run` gates that
  text deterministically: the scorer awards the longest quoted phrase matched as a contiguous
  token run, ties fail, and a phrase claimed by two skills in one role menu is a collision note.
  So: front-load the leading trigger word, keep one quoted phrase per genuinely distinct branch
  (synonyms are duplication), and add the verbatim fixture row in the same change. (Upstream's
  user-invoked/`disable-model-invocation` axis is noted, not adopted — here every skill is
  description-routed and fixture-gated.)
- **Information hierarchy: chapter deep, SKILL.md narrow, reference disclosed.** The process
  chapter is the law. The SKILL.md covers the steps the agent actually runs, and it carries the
  reason for each one. Bulky reference material moves out into sibling files reached by pointers,
  the way `codebase-design` carries `DEEPENING.md`.

  Plain is distinct from terse. Keep every step's reason, in ordinary sentences, and cut
  ornament — glossed headings, contrast pairs, restatement — which is decoration rather than
  reasoning. A step with its reasoning squeezed out is a step the agent cannot apply to a case
  you did not foresee. Voice spreads both ways: the agent writes its documentation in whatever
  voice its instructions model, so a skill file written in a dense or mannered register teaches
  that register to every artifact downstream. Write in full sentences and follow the house
  writing standard in
  [`harnesses/base/output-styles/plain.md`](../../harnesses/base/output-styles/plain.md).

  A skill that defines a deliverable also names its genre standard in one line — BLUF for
  decision-support notes, the EARS shall-statement for requirements, the Nielsen finding format
  for evaluations, the ADR form for decisions — so the artifact's shape stays grounded in an
  established practice as the corpus grows.

  Steps end on *checkable* completion criteria. "Every AC has its legibly-named test" is
  checkable; "write good tests" is not, and a vague criterion invites premature completion.
- **Prune whole items.** Every line is context load, so cut the lines that earn
  nothing: no-ops the model already obeys by default, and stale layers left behind by earlier
  edits. One clear sentence costs the agent less than a dense clause it has to decode first.

## The playbook rides along

This playbook is the framework's **user manual** — it must describe the framework as shipped, not
as remembered. So the house rule (also in [`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)):
**any change to user-facing behaviour — a script, a slash command, a hook, a gate, a flow — updates the affected playbook chapter(s) in the same commit/PR.** The usual suspects are
[Chapter 7](07-using-it-daily.md) (daily reference: commands, scripts, what-you'll-see) and
[Chapter 11](11-reference.md) (tables, FAQ, anti-patterns); onboarding-visible changes also touch
[Chapter 4](04-onboarding.md) (steps, troubleshooting). `scripts/prose-lint` reports register
drift over the corpus; the content itself is still on the author.
(`docs/playbook/playbook.html` is a styled snapshot of the playbook; regenerate it
deliberately, or expect it to lag the markdown, which is the SSOT.)

## Evolving the graph schema

The knowledge graph's vocabulary — node kinds, edge kinds, diagnostics, severity — lives in a
human/machine twin: [`harnesses/base/GRAPH-SCHEMA.md`](../../harnesses/base/GRAPH-SCHEMA.md) and
[`scripts/graph-schema.json`](../../scripts/graph-schema.json). To add or change a node/edge kind
([`harnesses/base/GRAPH-SCHEMA.md`](../../harnesses/base/GRAPH-SCHEMA.md)):

1. Edit **both** files together and bump `schema_version` on any shape change.
2. **Alias-deprecate, never remove** — an old token/label stays recognised (mapped to its successor)
   and raises a migration diagnostic; IDs are never reused (retire-don't-delete).
3. Propagate with `workflow-update` if the change touches role process chapters or skills, and run
   `scripts/harness use <role>` after editing base skills (recomposition picks them up).

Two rules keep this safe to evolve:
**`graph-compile` is the only tool allowed to parse graph structure out of the markdown** (nothing
else may regex the corpus for structure), and downstream
readers of `graph.json` are insulated — adding a kind changes only the schema pair. The fixture-vault
regression test ([`scripts/tests/run`](../../scripts/tests/run)) is a permanent golden test that keeps
the single parser honest; run it after any change to `graph-compile` or the schema.

## Extending config: MCP, permissions, hooks

- **MCP servers** are per-harness in `.mcp.json`, credentials via env vars named in `.env.example`.
  Add a server to the role that needs it; keep secrets out of the file. Prefer local servers for
  sensitive data.
- **Write-scope** is canonical in each role's `scopes` manifest, mirrored in
  `adapters/claude/settings.json` allow/ask/deny lists (doctor fails on drift) and enforced for every
  runtime by the git-layer pre-commit hook (`git-scope-guard.sh`, shared matcher `scope-lib.sh`);
  the codex `scope-guard.sh` PreToolUse wiring is declared intent until codex loads project hooks
  (`CODEX-PORT.md` gap 4). Widening a role's scope is a deliberate, reviewable
  control-plane change — not something to do to unblock a task: one change to another
  role's file goes through `scripts/cross-role`.
- **Hooks** live once in `harnesses/base/hooks/` and are wired by both adapters
  (`settings.json` hooks for Claude Code, `hooks.json` for Codex — the latter parity-checked
  declared intent, per `CODEX-PORT.md` gap 4). A new cross-cutting hook belongs
  in base + both adapter wirings (doctor's hook-parity check will remind you).

## Extending beyond Claude Code: the agent-neutral seam

The framework is not locked to one CLI agent. Each role's responsibilities are stated twice:

- **`ROLE.md`** — plain-language, agent-independent responsibilities. Keeps agent-specific syntax out
  deliberately, "so a different agent (e.g. `AGENTS.md`) would reference this same file"
  ([`harnesses/base/ROLE.md`](../../harnesses/base/ROLE.md)).
- **`adapters/claude/` + `CLAUDE.md`, `adapters/codex/` + `AGENTS.md`** — the agent adapters that implement those responsibilities.

To support another agent, you would add its adapter under `adapters/<agent>/`, referencing the same
`ROLE.md`. The method (the `process/` chapters, the ID grammar, the registers) is agent-neutral; only
the adapter is vendor-specific.

## A quick checklist for a clean contribution

1. Branch off your fork; make the change in `harnesses/**` or `scripts/**` only.
2. If it changes a role's process, drive it through `workflow-update` (chapter ⇄ skill ⇄ CLAUDE.md).
3. If it touches base machinery, re-run `scripts/harness use <role>` to recompose.
4. Run `scripts/doctor` — invariants still hold.
5. Conventional Commit; PR to `joelling/agentic-workspace`.
6. Keep all content, credentials, and glue out of the diff (they're git-ignored — verify with
   `git status`).

---

**Next:** [Reference & glossary →](11-reference.md)
