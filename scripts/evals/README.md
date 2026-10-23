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
`--model-cmd` / `AW_EVAL_MODEL_CMD`. The command reads the prompt on stdin and
prints a JSON array, `[{"i":1,"skill":"<name-or-none>"}, ...]`, as the docstring
at the top of `scripts/evals/run` documents (`run --help` does not). Misses are
advisory unless `--strict-model`: model routing is judgment, the deterministic
tier is the gate.

**Run tier 2 from a plain terminal.** The default `claude -p` refuses to launch
inside an existing Claude Code session ("cannot be launched inside another Claude
Code session"), so every role fails to route and the run reports every row as a
miss (`0/N … N miss`). That is a launch failure, not a routing regression — the `FAIL [tier2:<role>] no
routing answer` line carries the underlying error. Tier 2 also runs silently for
minutes per role; the `run [tier2:<role>] asking model` line says what it is
waiting on (suppressed by `--quiet`).

## What each tier asserts

| Tier | Rows | Assertion | Failure means |
|---|---|---|---|
| 1 (deterministic) | `verbatim` | expected skill is the **strict argmax** of the lexical scorer **via a documented quoted phrase** | a description lost trigger vocabulary, a collision appeared, a skill was renamed/moved, or composition broke |
| 1 (deterministic) | `none` | no skill phrase-hits and best overlap < 0.4 | descriptions over-claim; an unrelated ask would trigger a skill |
| 2 (model) | all incl. `paraphrase` | a real model, given exactly the composed menu, routes to the expected skill | real routing regressed in a way lexical checks can't see |

Also reported (advisory): skills with **zero fixture rows** and quoted phrases
**claimed by 2+ skills** in one menu (some are deliberate umbrella/sub-skill
pairs — e.g. "library mode" — and stay as notes). `--role` narrows both notes to
that role's menu, but coverage is still scored against the **whole** fixture set:
a cross-cutting skill covered by another role's row is covered, and scoring it on
the subset would report every one of them as a false gap.

## The fixtures (`fixtures/triggers.jsonl`)

One JSON object per line — `{"role", "utterance", "expect", "mode"}`; `//`
lines are comments. Modes: `verbatim` (uses documented trigger vocabulary;
tier-1-gated), `paraphrase` (natural phrasing, tier 2 only), `expect: "none"`
(must trigger nothing). House rules:

- **Every skill keeps ≥ 1 verbatim row.** The coverage note flags only a skill
  with no fixture row of any mode. A skill whose only rows are `paraphrase` rows
  is not flagged, so check for a verbatim row by hand.
- **A fixture has one defensible answer.** If a reasonable model could route an
  utterance two ways, sharpen the utterance — ambiguous fixtures make noise,
  not signal.
- **Adding/renaming a skill updates this file in the same change** — the
  `workflow-update` skill propagates it, and CI fails on a fixture pointing at
  a skill that no longer exists.

For the current tier-1 count, run `scripts/evals/run --quiet`; its summary line prints
`tier 1 — N/N deterministic rows pass`. A tier-2 figure needs a `--model` run. Recorded
baselines, kept as history (the fixture set has grown since): 2026-08-06, tier 1 70/70 and
tier 2 82/83 end-to-end through `claude -p`; 2026-07-22, tier 1 59/59 and tier 2 69/69 (after
the skills port and the attribution scrub); 58/58 at introduction.

**A tier-2 figure is one sample, not a constant.** The harness asks the model once per role, so a
row whose top two candidates are near-tied can flip between runs. It happened twice here: the
colour-drift row missed consistently (a real two-way reading — see below), but "let's walk through
the open questions one by one" passed at 81/82 and missed at 82/83, routing to `grilling` instead
of `design-elicitation`. Cause: the utterance carried documented trigger vocabulary from **two**
skills — "open questions" (elicitation) and, near enough, "one question at a time" (grilling). It
was reworded to "…from the last session", keeping the elicitation phrase under test and dropping
grilling's cadence. Read a tier-2 number as a sample; a stable one means the fixtures are
unambiguous, and drift of a row or two means one is not.

Note which tier caught it. Tier 1 scored that row `(2, 0.5714)` for `design-elicitation` with
`grilling` nowhere in the ranking, because "one by one" is not a quoted-phrase match — the lexical
canary is structurally blind to an utterance assembled from two skills' vocabularies. Only tier 2
sees that class.

**Worked example of the one-defensible-answer rule.** "the colors in code have drifted from the
figma variables" expected `design-component-library` (stale token build) and routed to
`design-conformance` — twice, before and after `design-conformance`'s description was narrowed to
"whether a value is tokenised, never whether a token's value is current". The narrowing was right
on its own terms and stays, but it could not fix the row: colours diverging from Figma is a stale
build *or* a hardcoded value, and hardcoding is the commoner cause, so the model was reading a
real second meaning rather than misrouting. The utterance was replaced by one that admits only the
build reading ("…the code tokens never picked it up"), and the hardcoding reading became its own
row expecting `design-conformance` — both route correctly, and the split closed a real coverage
gap: `design-conformance` previously had no develop-menu row at all. Ambiguity found by tier 2 is
coverage waiting to be split.

## What this is not

The lexical scorer is a **canary, not a model simulation** — it proves the
documented trigger vocabulary still routes uniquely through the menu text, and
nothing more. Golden end-to-end scenario evals (does the skill *do* the right
thing once invoked) are the next stage, not this one.
