---
name: workflow-update
description: >
  Control-plane maintenance. Edits a role's process specification and propagates the change to
  every affected harness file so the skill surface never drifts from the spec. Each role's
  process/ directory (harnesses/<role>/process/) is the single source of truth for that role's
  modes; humans describe the change, this skill makes the edit plus full propagation to
  harnesses/<role>/skills/<name>/SKILL.md, the role's CLAUDE.md, and the trigger-eval
  fixtures (scripts/evals/fixtures/triggers.jsonl). Triggers on: "update
  the workflow", "change the process", "edit the playbook", "update a mode", "add a mode",
  "change dependencies", "update triggers", "fix the process", "process improvement", or when any
  change to how a role works is requested.
---

# Workflow Update — process edit + propagation (control plane)

## Purpose

Keep a role's **method spec** and its **runtime skill surface** in lockstep. The human says what
should change; this skill edits the authoritative `process/` chapter and immediately propagates to
every downstream file — the role’s `skills/*/SKILL.md` and its `CLAUDE.md` — so the agent's
behaviour always matches the documented process.

> This is control-plane authoring: it writes `harnesses/<role>/**`, never `product-context/` or
> `product-codebase/`. It is the one sanctioned way to change a role's behaviour by hand.

## Where the process lives

- `harnesses/<role>/process/NN-*.md` — one numbered chapter per mode, plus `00-overview.md`
  (pipeline, triggers, the role's modes). This is the SSOT.
- `harnesses/base/process/` — cross-cutting chapters (lint, query, workflow-update).
- The chapter is authority; the SKILL.md is its faithful runtime projection.

## Workflow

1. **Understand the change.** Which role? Which chapter(s)? What exactly changes — a process step,
   rule, dependency, output path, trigger, or ordering? Which downstream files are affected?
2. **Read current state.** The affected `process/NN-*.md`, the corresponding
   `skills/<name>/SKILL.md`, and the role `CLAUDE.md` if ordering/triggers/cross-refs move.
3. **Edit the process chapter.** Make the change in `process/*.md`. Keep it consistent with the
   rest of the process; keep cross-chapter references valid; update the "Feeds into" / output-path
   lines if destinations changed. For a structural change (new/removed/reordered mode), also update
   `process/00-overview.md`.
4. **Propagate to the SKILL.md.** Update the matching section: Workflow (steps), Rules,
   Dependency check, Output checklist / create-paths, or the frontmatter `description` (triggers).
   Preserve hand-authored detail (templates, examples) — update the relevant section surgically.
5. **Propagate to the role CLAUDE.md.** If tiers/ordering, triggers, or non-negotiables changed,
   update the role brain's *Pipeline & triggers* pointer.
6. **Propagate to the trigger fixtures.** If a mode was added, renamed, or its triggers/description
   changed, update the matching rows in `scripts/evals/fixtures/triggers.jsonl` (every skill keeps
   ≥ 1 verbatim row), then run `scripts/evals/run` — it must stay green; CI gates it.
7. **Summarise.** State which chapter(s), which SKILL.md file(s), whether the role CLAUDE.md
   changed, and any fixture rows touched; suggest reviewing `git diff` (root framework repo).

## Rules

- **Never skip propagation.** A process edit without SKILL.md + CLAUDE.md propagation creates drift.
- **The process chapter is authority.** On any conflict, the chapter wins; bring the SKILL.md to match.
- **One change, one propagation cycle.** Don't batch unrelated edits.
- **New mode → full scaffolding:** new `process/NN-*.md`, update `process/00-overview.md`, create
  `skills/<name>/SKILL.md`, update the role `CLAUDE.md`, add ≥ 1 verbatim trigger-fixture row,
  and (if the mode emits artefacts) wire its create-path into the role's write-scope.
- **Stay in the control plane.** This skill never writes product content — it shapes the harness
  that produces it.

## Authoring doctrine (what makes a skill good)

Apply these when writing or propagating to any SKILL.md (fuller treatment:
`docs/playbook/10-contributing-and-extending.md`, "Writing a skill well"):

- **Predictability is the root virtue** — a skill exists to wrangle determinism out of a
  stochastic system: the agent taking the same *process* every run, not producing the same
  output. Every lever below serves it.
- **The description is the routing surface.** Front-load the skill's leading trigger word; one
  quoted phrase per genuinely distinct branch (synonym phrases are duplication — collapse them);
  remember `scripts/evals/run` gates exactly this text, and a phrase claimed by two skills in
  one role menu is a collision.
- **Chapter deep, SKILL.md terse.** The process chapter carries the reasoning; the SKILL.md is
  its faithful terse projection. Steps end on *checkable* completion criteria — a vague
  criterion invites premature completion.
- **Prune relentlessly.** Every description word is context load carried on every turn. Cut
  no-ops (lines the model already obeys by default), collapse restatements into one strong
  leading word, and delete stale layers rather than letting them settle.
