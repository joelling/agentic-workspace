---
name: diagnosing-bugs
description: >
  Diagnosis loop for hard bugs and performance regressions: build a tight red-capable
  feedback loop FIRST, reproduce and minimise, rank 3-5 falsifiable hypotheses, instrument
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

A report of the exact symptom (error, wrong output, slow timing) and access to run the
reproduction. Mental model from `product-context/INDEX.md` + the driving spec — read, don't
theorise from.

## Workflow

1. **Build a feedback loop — this is the skill.** One command, already run once, that is
   red-capable (asserts the user's exact symptom), deterministic (or pinned high-rate for
   flakes), fast (seconds), agent-runnable. The chapter lists ten construction routes; a human
   in the loop only via the HITL template ([`templates/hitl-loop.template.sh`](templates/hitl-loop.template.sh),
   copied to `product-codebase/scripts/debug/hitl-<bug>.sh`). **No red-capable command, no
   Phase 2** — reading code to build a theory first is the exact failure this prevents.
2. **Reproduce + minimise.** Watch it go red on the user's bug (wrong bug = wrong fix), then
   cut elements one at a time until every survivor is load-bearing.
3. **Hypothesise.** 3–5 ranked, falsifiable predictions before testing any; show the ranking
   to the human with a recommended starting point; proceed if they're away.
4. **Instrument.** One variable per probe, each probe mapped to a prediction; debugger over
   logs; every log tagged `[DEBUG-<id>]`. Perf regressions: measure a baseline first, then
   bisect.
5. **Fix + regression test.** Test BEFORE fix, at a **correct seam** (ch. 20) — "no correct
   seam exists" is itself a finding, routed to `codebase-design`. Fail → fix → pass → re-run
   the original scenario.
6. **Cleanup + post-mortem.** Repro dead, regression test in (or absence recorded),
   `[DEBUG-…]` grep-clean, `scripts/debug/` harnesses deleted, the confirmed hypothesis in
   the commit/PR with the `SPEC-<area>-<n>`. Then: what would have prevented this?
   Architecture → `codebase-design`; spec-implicated → Design (asymmetry rule); another
   role's surface → `/handoff`.

## Rules

- The loop precedes the theory, always.
- Never bend the test to the code or the code away from the spec.
- Instrumentation never survives the PR.
