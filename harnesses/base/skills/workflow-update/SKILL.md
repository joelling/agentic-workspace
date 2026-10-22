---
name: workflow-update
description: >
  Changes how a role works by editing the framework itself: a role's skills, process chapters,
  rules file and trigger fixtures under harnesses/, kept consistent with each other. Use only when
  the user asks to change the harness or method, never for product research, requirements, specs
  or code. Triggers on: "update the workflow", "change the process for", "add a mode", "update
  triggers".
---

# Workflow Update — change how a role works

> Control-plane authoring: this skill writes `harnesses/**` and the trigger fixtures, never
> `product-context/` or `product-codebase/`. It is the sanctioned way to change a role's behaviour.

## One home per fact

A role's method is spread over a few files, and each fact lives in exactly one of them. The
others point at it. Two copies of the same rule drift apart, and the agent cannot tell which one
to trust.

| File | Holds |
|---|---|
| `skills/<name>/SKILL.md` | What the agent does when the skill runs: the steps, their completion criteria, and the hard rules, critical rules first. Under ~200 lines. |
| `skills/<name>/` reference files | Detail only some runs need, such as templates, long checklists or worked examples, each reached by an explicit pointer from a step. |
| `process/NN-*.md` | Why the method is shaped this way, how the mode connects to the others, and history. Written for humans and for this skill. It does not repeat the steps. |
| `process/00-overview.md` | The role's modes in order and the gates between them. |
| Role `CLAUDE.md` | Only what must hold in every session: write-scope, the role's non-negotiable rules, the pipeline order and its gates. It never re-lists skill triggers, because skill descriptions already load in every session. |
| Skill `description` | What the skill does and when to use it, plus a few quoted trigger phrases, one per distinct use. Under ~500 characters. Add a "Not for …" clause where a neighbour's requests could be mistaken for this skill's. |

Base, Develop and Definition follow this layout, as do Design's craft, evaluation and prototype
modes. Definition's and Design's modes share their opening and close-out steps through their role
brain, which loads in every session. Steps every mode of a role runs belong there; only a skill's own
SKILL.md loads when it runs, and a loose file beside the skills is never loaded. Discovery and
Design's canvas and Figma modes still carry overlapping copies; when you edit one of them, remove the
overlap you touch rather than syncing both copies.

## Workflow

1. **Understand the change.** Name the role and the mode. Say exactly what changes: a step, a
   rule, a dependency, an output path, a trigger, or the order of modes.
2. **Find the fact's home** using the table above, and read it plus anything that points at it:
   the SKILL.md, its chapter, the role `CLAUDE.md`, and `process/00-overview.md` when the order
   of modes moves.
3. **Edit the home.** Change the fact once, where it lives. If you find the same fact written
   out somewhere else, replace that copy with a pointer.
4. **Fix the pointers.** Update links, "feeds into" lines and output paths that named the old
   shape. Adding, removing or reordering a mode also updates `process/00-overview.md`.
5. **Update the trigger fixtures** when a skill is added, renamed or removed, or its
   description changes: the matching rows in `scripts/evals/fixtures/triggers.jsonl`. Every
   skill keeps at least one verbatim row. Then run `scripts/evals/run`, which CI gates. For a
   description change, also run `scripts/evals/run --model --role <role>` from a plain terminal
   to check routing with a real model.
6. **Summarise** which files changed and which fixture rows moved, and suggest reviewing
   `git diff` in the framework repository.

## Rules

- **One home per fact.** Never keep a second copy in sync; replace it with a pointer.
- **One change, one cycle.** Do not batch unrelated edits.
- **A new mode gets full scaffolding:** its SKILL.md, its chapter, a line in
  `process/00-overview.md`, at least one verbatim fixture row, and, if it writes artefacts, its
  output path in the role's write-scope.
- **Stay in the control plane.** This skill never writes product content.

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
- **Steps in the skill, reasons in the chapter.** The SKILL.md carries the steps the agent
  runs, each with the one-line reason that lets the agent apply it to a case you did not foresee.
  The chapter carries the longer why. Plain is distinct from terse: keep every step's reason, in
  ordinary sentences, and cut ornament (glossed headings, contrast pairs, restatement). The agent
  writes in the voice its instructions model, so every skill file follows the house writing
  standard in `harnesses/base/output-styles/plain.md`, and `scripts/prose-lint` measures the
  drift. Steps end on *checkable* completion criteria, because a vague criterion invites
  premature completion. Put the critical rules near the top: after a long session is compacted,
  only the start of a skill is re-attached.
- **A skill that defines a deliverable names its genre standard.** One line in the SKILL.md or
  its template saying which established practice the artifact's shape follows (BLUF for
  decision-support notes, the EARS shall-statement for requirements, the Nielsen finding format
  for evaluations, the ADR form for decisions), so the shape stays grounded as the corpus grows.
- **Prune whole items.** Every line is context load carried on every turn, so cut the
  ones that earn nothing: no-ops the model already obeys by default, and stale layers left behind
  by earlier edits. One clear sentence costs the agent less than a dense clause it has to
  decode first.
