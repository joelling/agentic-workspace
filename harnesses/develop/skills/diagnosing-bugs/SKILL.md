---
name: diagnosing-bugs
description: >
  Diagnosis loop for hard bugs, flaky failures and performance regressions: build a fast,
  red-capable feedback loop first, reproduce and minimise, rank falsifiable hypotheses, instrument
  one variable at a time, regression-test before the fix, clean up. Use when something is broken,
  throwing, failing or slow and the cause is not obvious. Triggers on: "diagnose", "debug this",
  "performance regression", "it only fails sometimes".
---

# Diagnosing Bugs — the feedback-loop discipline

> **Develop role.** Writes instrumentation, fixes and regression tests in `product-codebase/`;
> throwaway harnesses go under `product-codebase/scripts/debug/` and are deleted at cleanup.
> Six phases; skip one only when you can say why. How this connects to `/implement-spec`:
> chapter [`22-diagnosing-bugs.md`](../../process/22-diagnosing-bugs.md).

Build the mental model from `product-context/INDEX.md`, the driving `SPEC-<area>-<n>` and
`product-codebase/CLAUDE.md` before theorising.

## Phase 1 — Build a feedback loop

**This is the skill.** If you have a tight pass/fail signal that goes red on *this* bug, you will
find the cause; bisection, hypotheses and instrumentation all just consume it. Spend
disproportionate effort here. Be aggressive and creative, and refuse to give up.

Ways to build one, roughly in this order:

1. A **failing test** at whatever seam reaches the bug: unit, integration, end-to-end.
2. A **curl or HTTP script** against a running dev server.
3. A **CLI invocation** with a fixture input, diffing stdout against a known-good snapshot.
4. A **headless browser script** (Playwright, Puppeteer) asserting on DOM, console or network.
5. **Replay a captured trace:** save a real payload or event log and replay it through the code path.
6. A **throwaway harness:** a minimal subset of the system (one service, mocked dependencies) that
   reaches the bug path in one call.
7. A **property or fuzz loop** for "sometimes wrong output": 1000 random inputs, look for the failure.
8. A **bisection harness** when the bug appeared between two known states: automate "boot at state
   X, check" so `git bisect run` drives it.
9. A **differential loop:** the same input through old and new versions, or two configs, diffing
   the outputs.
10. A **human-in-the-loop script**, last resort: copy
    [`templates/hitl-loop.template.sh`](templates/hitl-loop.template.sh) to
    `product-codebase/scripts/debug/hitl-<bug>.sh` so even a human click stays structured.

**Tighten it.** Make it faster (cache setup, narrow the scope), sharper (assert the exact symptom,
not "didn't crash") and more deterministic (pin time, seed randomness, isolate the filesystem,
freeze the network). A 2-second deterministic loop beats a 30-second flaky one.

**Flaky bugs:** aim for a higher reproduction rate, not a clean repro. Loop the trigger 100 times,
parallelise, add stress, narrow timing windows. A 50% flake is debuggable; 1% is not.

**If you cannot build a loop,** stop and say so, listing what you tried. Ask for access to the
environment that reproduces it, a captured artefact (HAR file, log dump, timestamped recording), or
permission for temporary instrumentation. Do not hypothesise without a loop.

*Done when* you can name one command, already run at least once (paste it and its output), that is
**red-capable** (drives the real bug path and asserts the user's exact symptom), **deterministic**
(or pinned at a high rate), **fast** (seconds) and **agent-runnable** (unattended; a human only via
the template). Reading code to build a theory before this command exists is the exact failure this
skill prevents.

## Phase 2 — Reproduce and minimise

Run the loop and watch it go red. Confirm it shows the failure the *user* described, not a nearby
one: the wrong bug gets the wrong fix. Capture the exact symptom. Then cut inputs, callers, config,
data and steps one at a time, re-running after each cut.

*Done when* every remaining element is load-bearing: removing any one turns the loop green.

## Phase 3 — Hypothesise

Write 3–5 ranked hypotheses before testing any; a single hypothesis anchors on the first plausible
idea. Each must be falsifiable: "If X is the cause, changing Y makes the bug disappear." A
hypothesis with no prediction is a vibe; sharpen it or drop it. Show the ranking to the human with
your recommended starting point, since they often re-rank instantly. If they are away, proceed.

## Phase 4 — Instrument

Map each probe to one prediction and change one variable at a time. Prefer a debugger or REPL to
logs, and targeted logs at the boundaries that separate hypotheses to "log everything and grep".
Tag every debug log with a unique prefix such as `[DEBUG-a4f2]`, so cleanup is one grep. For a
performance regression, logs are usually the wrong tool: measure a baseline (timing harness,
profiler, query plan), then bisect.

## Phase 5 — Fix and regression test

Write the regression test before the fix, at a **correct seam**: one where the test exercises the
real bug pattern as it happens at the call site (vocabulary in `codebase-design`). If the only seam
is too shallow to reproduce the triggering chain, a test there is false confidence. "No correct seam
exists" is then the finding: record it and route it to `codebase-design`.

With a correct seam: turn the minimised repro into a failing test, watch it fail, fix, watch it
pass, then re-run the Phase 1 loop on the original scenario.

## Phase 6 — Clean up and post-mortem

*Done when* all of these hold:

- The Phase 1 loop no longer reproduces the bug.
- The regression test passes, or the missing-seam finding is recorded.
- `grep` finds no `[DEBUG-…]` tag.
- Harnesses under `scripts/debug/` are deleted.
- The confirmed hypothesis is in the commit or PR message, with the driving `SPEC-<area>-<n>`.

Then ask what would have prevented the bug, now that the fix is in and you know most:

- An architectural cause (no good seam, tangled callers, hidden coupling) → record it through
  `codebase-design`.
- A wrong or missing spec → the asymmetry rule: amend it first, with approval.
- Another role's surface → the base **Write-scope** rules.
