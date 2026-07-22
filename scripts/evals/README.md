# Trigger evals — keeping the routing surface honest

The agent picks a skill from each skill's frontmatter `name` + `description` —
that text **is** the router. Nothing else in the framework tested it: an edited
description could silently stop a skill from triggering, and no suite would go
red. This harness closes that gap.

## Run it

```sh
scripts/evals/run                 # tier 1 — deterministic, CI-gated, <1s
scripts/evals/run --model         # + tier 2 — ask a real model to route every row (advisory)
scripts/evals/run --model --role develop   # one role's batch only
scripts/tests/run-evals           # meta-tests for the harness itself (synthetic skills)
```

Tier 2 shells the prompt into `claude -p` by default; point it elsewhere with
`--model-cmd` / `AW_EVAL_MODEL_CMD` (the command reads the prompt on stdin and
prints a JSON array — see `run --help`). Misses are advisory unless
`--strict-model`: model routing is judgment, the deterministic tier is the gate.

## What each tier asserts

| Tier | Rows | Assertion | Failure means |
|---|---|---|---|
| 1 (deterministic) | `verbatim` | expected skill is the **strict argmax** of the lexical scorer **via a documented quoted phrase** | a description lost trigger vocabulary, a collision appeared, a skill was renamed/moved, or composition broke |
| 1 (deterministic) | `none` | no skill phrase-hits and best overlap < 0.4 | descriptions over-claim; an unrelated ask would trigger a skill |
| 2 (model) | all incl. `paraphrase` | a real model, given exactly the composed menu, routes to the expected skill | real routing regressed in a way lexical checks can't see |

Also reported (advisory): skills with **zero fixture rows** and quoted phrases
**claimed by 2+ skills** in one menu (some are deliberate umbrella/sub-skill
pairs — e.g. "library mode" — and stay as notes).

## The fixtures (`fixtures/triggers.jsonl`)

One JSON object per line — `{"role", "utterance", "expect", "mode"}`; `//`
lines are comments. Modes: `verbatim` (uses documented trigger vocabulary;
tier-1-gated), `paraphrase` (natural phrasing, tier 2 only), `expect: "none"`
(must trigger nothing). House rules:

- **Every skill keeps ≥ 1 verbatim row** — the coverage note flags gaps.
- **A fixture has one defensible answer.** If a reasonable model could route an
  utterance two ways, sharpen the utterance — ambiguous fixtures make noise,
  not signal.
- **Adding/renaming a skill updates this file in the same change** — the
  `workflow-update` skill propagates it, and CI fails on a fixture pointing at
  a skill that no longer exists.

Baseline (2026-07-22): tier 1 **59/59** (50 at introduction + the quality-loop, grilling,
develop method-trio, and quality-conformance rows); tier 2 **69/69** live through `claude -p`
after the skills port and the attribution scrub (58/58 at introduction).

## What this is not

The lexical scorer is a **canary, not a model simulation** — it proves the
documented trigger vocabulary still routes uniquely through the menu text, and
nothing more. Golden end-to-end scenario evals (does the skill *do* the right
thing once invoked) are the next stage, not this one.
