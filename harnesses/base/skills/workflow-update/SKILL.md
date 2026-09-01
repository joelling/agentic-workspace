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

Keep a role's **method spec** and its **runtime skill surface** in lockstep. The method spec is
the role's `process/` chapter, which states how that role works. The runtime skill surface is the
set of files the agent actually loads at runtime: the role's `skills/*/SKILL.md` files and its
`CLAUDE.md`.

The human says what should change. This skill edits the authoritative `process/` chapter, then
immediately propagates that change to every downstream file. The agent's behaviour then matches
the documented process.

> This is control-plane authoring: it writes `harnesses/<role>/**`, never `product-context/` or
> `product-codebase/`. It is the one sanctioned way to change a role's behaviour by hand.

## Where the process lives

- `harnesses/<role>/process/NN-*.md` — one numbered chapter per mode, plus `00-overview.md`,
  which carries the pipeline, the triggers, and the role's modes. This is the SSOT, meaning the
  single source of truth for how the role works.
- `harnesses/base/process/` — cross-cutting chapters, covering lint, query and workflow-update.
- The chapter is the authority. The SKILL.md projects that chapter into the runtime, and it
  reports the chapter faithfully rather than adding to it.

## Workflow

1. **Understand the change.** Name the role, and name the chapter or chapters it touches. Say what
   exactly changes: a process step, a rule, a dependency, an output path, a trigger, or an
   ordering. Then list which downstream files are affected.
2. **Read current state.** Read the affected `process/NN-*.md` and the corresponding
   `skills/<name>/SKILL.md`. Also read the role `CLAUDE.md` when ordering, triggers or
   cross-references move.
3. **Edit the process chapter.** Make the change in `process/*.md`. Keep it consistent with the
   rest of the process, and keep cross-chapter references valid. Where destinations changed,
   update the "Feeds into" lines and the output-path lines. A structural change is one that adds
   a mode, removes a mode, or reorders the modes; for those, also update
   `process/00-overview.md`.
4. **Propagate to the SKILL.md.** Update the matching section. That is the Workflow steps, the
   Rules, the Dependency check, the Output checklist, the create-paths, or the frontmatter
   `description`, which carries the triggers. Preserve hand-authored detail such as templates and
   examples, and update only the section the change actually touches.
5. **Propagate to the role CLAUDE.md.** When tiers, ordering, triggers or non-negotiables
   changed, update the role brain's *Pipeline & triggers* pointer.
6. **Propagate to the trigger fixtures.** When a mode was added or renamed, or when its triggers
   or its description changed, update the matching rows in
   `scripts/evals/fixtures/triggers.jsonl`. Every skill keeps ≥ 1 verbatim row there. Then run
   `scripts/evals/run`. It must stay green, and CI gates it.
7. **Summarise.** State which chapters changed, which SKILL.md files changed, whether the role
   CLAUDE.md changed, and which fixture rows were touched. Then suggest reviewing `git diff` in
   the root framework repo.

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
- **Chapter deep, SKILL.md narrow.** The process chapter carries the full method. The SKILL.md
  covers the steps the agent actually runs, and it carries the reason for each one. Plain is
  distinct from terse: keep every step's reason, in ordinary sentences, and cut ornament
  (glossed headings, contrast pairs, restatement), which is decoration rather than reasoning.
  A step with its reasoning squeezed out is a step the agent cannot apply to a case you did not
  foresee. The agent writes in the voice its instructions model, so every skill file follows the
  house writing standard in `harnesses/base/output-styles/plain.md`, and
  `scripts/prose-lint` measures the drift. Steps end on *checkable* completion criteria,
  because a vague criterion invites premature completion.
- **A skill that defines a deliverable names its genre standard.** One line in the SKILL.md or
  its template saying which established practice the artifact's shape follows (BLUF for
  decision-support notes, the EARS shall-statement for requirements, the Nielsen finding format
  for evaluations, the ADR form for decisions), so the shape stays grounded as the corpus grows.
- **Prune whole items.** Every line is context load carried on every turn, so cut the
  ones that earn nothing: no-ops the model already obeys by default, and stale layers left behind
  by earlier edits. One clear sentence costs the agent less than a dense clause it has to
  decode first.
