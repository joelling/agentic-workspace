---
name: diagnosing-bugs
description: >
  Diagnosis loop for hard bugs and performance regressions: build a tight red-capable
  feedback loop first, reproduce and minimise, rank 3-5 falsifiable hypotheses, instrument
  one variable at a time, regression-test before the fix at a correct seam, clean up and
  post-mortem. Triggers on: "diagnose", "debug this", "diagnosing bugs", "hard bug",
  "reproduce the bug", "build a feedback loop", "performance regression".
---

# Diagnosing Bugs — the feedback-loop discipline

> **Role: Develop** | Write-scope: `product-codebase/` — instrumentation, fixes, regression
> tests; throwaway harnesses under `product-codebase/scripts/debug/`, deleted at cleanup.
> Deep method: [`process/22-diagnosing-bugs.md`](../../process/22-diagnosing-bugs.md).

Six phases; skip one only when explicitly justified.

## Dependency check

A report of the exact symptom, such as an error, wrong output or slow timing, plus access to
run the reproduction.

Build the mental model from `product-context/INDEX.md` and the driving spec. Read them rather
than theorising from them.

## Workflow

1. **Build a feedback loop.** This is the skill. Name one command, already run once, that is
   red-capable, deterministic, fast and agent-runnable. **Red-capable** means it asserts the
   user's exact symptom. Deterministic allows a pinned high rate for flaky bugs, and fast
   means seconds.

   The chapter lists ten construction routes. A human enters the loop only through the HITL
   template, [`templates/hitl-loop.template.sh`](templates/hitl-loop.template.sh), copied to
   `product-codebase/scripts/debug/hitl-<bug>.sh`. Phase 2 does not start until that
   red-capable command exists. Reading code to build a theory first is the exact failure this
   prevents.

2. **Reproduce + minimise.** Watch the loop go red on the user's bug, because the wrong bug
   gets the wrong fix. Then cut elements one at a time until every survivor is load-bearing.

3. **Hypothesise.** Rank 3–5 hypotheses before testing any. Each must be **falsifiable**,
   meaning it states a prediction a probe could prove wrong. Show the ranking to the human
   with a recommended starting point, and proceed with your ranking if they are away.

4. **Instrument.** Change one variable per probe, and map each probe to a prediction. Prefer
   the debugger over logs, and tag every log `[DEBUG-<id>]`. For performance regressions,
   measure a baseline first, then bisect.

5. **Fix + regression test.** Write the regression test before the fix, at a **correct seam**,
   the term chapter 20 defines. Where none exists, "no correct seam exists" is itself a
   finding, routed to `codebase-design`. Watch the test fail, apply the fix, watch it pass,
   then re-run the original scenario.

6. **Cleanup + post-mortem.** Before declaring it done: the repro is dead; the regression
   test is in, or its absence is recorded; `[DEBUG-…]` is grep-clean; `scripts/debug/`
   harnesses are deleted; and the confirmed hypothesis sits in the commit or PR with the
   `SPEC-<area>-<n>`.

   Then ask what would have prevented this. An architectural answer routes to
   `codebase-design`. A spec-implicated one routes to Design, under the asymmetry rule.
   Another role's surface routes to `/handoff`.

## Rules

- The loop precedes the theory, always.
- Never bend the test to the code or the code away from the spec.
- Instrumentation never survives the PR.
