# Diagnosing Bugs — the feedback-loop discipline

> **Role: Develop** | Skill: `diagnosing-bugs` | Write-scope: `product-codebase/`
> (instrumentation, fixes, regression tests; throwaway harnesses under
> `product-codebase/scripts/debug/`, deleted at cleanup)
> This chapter is the deep method behind the `diagnosing-bugs` skill. Six phases; skip one
> only when explicitly justified. (Ported and adapted from an external MIT-licensed skills
> library — dispositions in [`harnesses/SKILLS-PORT.md`](../../SKILLS-PORT.md), attribution and
> license in [`THIRD_PARTY_NOTICES.md`](../../../THIRD_PARTY_NOTICES.md).)

Build the mental model from the corpus first — `product-context/INDEX.md`, the relevant
`SPEC-<area>-<n>`, `product-codebase/CLAUDE.md` — and respect decisions in
`product-context/decisions/` (read-only).

## Phase 1 — Build a feedback loop

**This is the skill.** Everything else is mechanical. If you have a **tight** pass/fail signal
that goes red on *this* bug, you will find the cause — bisection, hypothesis-testing, and
instrumentation all just consume it. Spend disproportionate effort here. Be aggressive. Be
creative. Refuse to give up.

### Ways to construct one — roughly in this order

1. **Failing test** at whatever seam reaches the bug — unit, integration, e2e.
2. **Curl / HTTP script** against a running dev server.
3. **CLI invocation** with a fixture input, diffing stdout against a known-good snapshot.
4. **Headless browser script** (Playwright/Puppeteer) — drives the UI, asserts on
   DOM/console/network.
5. **Replay a captured trace** — save a real payload/event log; replay it through the code
   path in isolation.
6. **Throwaway harness** — a minimal subset of the system (one service, mocked deps)
   exercising the bug path with a single call.
7. **Property / fuzz loop** — for "sometimes wrong output", run 1000 random inputs and look
   for the failure mode.
8. **Bisection harness** — bug appeared between two known states? Automate "boot at state X,
   check, repeat" so `git bisect run` can drive it.
9. **Differential loop** — same input through old vs new version (or two configs), diff
   outputs.
10. **HITL script.** Last resort. If a human must click, drive *them* with the template
    (`skills/diagnosing-bugs/templates/hitl-loop.template.sh`, copied to
    `product-codebase/scripts/debug/hitl-<bug>.sh`) so the loop is still structured; captured
    output feeds back to you.

### Tighten the loop

Treat the loop as a product: faster (cache setup, narrow scope), sharper (assert the specific
symptom, not "didn't crash"), more deterministic (pin time, seed RNG, isolate filesystem,
freeze network). A 30-second flaky loop is barely better than none; a 2-second deterministic
one is a debugging superpower.

### Non-deterministic bugs

The goal is a **higher reproduction rate**, not instant cleanliness: loop the trigger 100×,
parallelise, add stress, narrow timing windows. A 50%-flake is debuggable; 1% is not.

### When you genuinely cannot build a loop

Stop and say so explicitly, listing what you tried. Ask for (a) access to the reproducing
environment, (b) a captured artefact (HAR, log dump, recording with timestamps), or (c)
permission for temporary instrumentation. Do **not** proceed to hypothesise without a loop.

### Completion criterion — a tight loop that goes red

Phase 1 is done when you can name **one command** — already run at least once (paste the
invocation and output) — that is: **red-capable** (drives the actual bug path and asserts the
user's exact symptom), **deterministic** (or pinned high-rate), **fast** (seconds), and
**agent-runnable** (unattended; a human only via the HITL template). Reading code to build a
theory before this command exists is the exact failure this discipline prevents.

## Phase 2 — Reproduce + minimise

Run the loop; watch it go red. Confirm it reproduces the failure mode the **user** described
(wrong bug = wrong fix), reproducibly, with the exact symptom captured. Then **minimise**:
shrink to the smallest scenario that still goes red, cutting one element at a time and
re-running after each cut. Done when every remaining element is load-bearing. The minimal
repro shrinks Phase 3's hypothesis space and becomes Phase 5's regression test.

## Phase 3 — Hypothesise

Generate **3–5 ranked, falsifiable hypotheses** before testing any (single-hypothesis
generation anchors on the first plausible idea). Each states its prediction: "If X is the
cause, changing Y makes the bug disappear / Z makes it worse." No prediction = a vibe —
discard or sharpen. **Show the ranked list to the human with your recommended starting point**
(the house recommendation-paired rule; they often re-rank instantly). Don't block if they're
away — proceed with your ranking.

## Phase 4 — Instrument

Each probe maps to a specific Phase 3 prediction; **change one variable at a time**. Prefer a
debugger/REPL breakpoint over logs; targeted logs at hypothesis-distinguishing boundaries over
"log everything and grep". **Tag every debug log** with a unique prefix (`[DEBUG-a4f2]`) so
cleanup is a single grep. **Perf branch:** for performance regressions, logs are usually
wrong — establish a baseline measurement (timing harness, profiler, query plan), then bisect.
Measure first, fix second.

## Phase 5 — Fix + regression test

Write the regression test **before the fix** — at a **correct seam** (ch. 20): one where the
test exercises the real bug pattern as it occurs at the call site. If the only available seam
is too shallow to replicate the triggering chain, a test there is false confidence —
**"no correct seam exists" is itself a finding**: record it and route it to `codebase-design`. If a
correct seam exists: minimised repro → failing test → watch it fail → fix → watch it pass →
re-run the Phase 1 loop against the original scenario.

## Phase 6 — Cleanup + post-mortem

Required before declaring done:

- Original repro no longer reproduces (re-run the Phase 1 loop).
- Regression test passes — or the absence-of-seam finding is recorded.
- All `[DEBUG-…]` instrumentation removed (grep the prefix).
- Throwaway harnesses under `scripts/debug/` deleted.
- The confirmed hypothesis stated in the commit/PR message **with the driving `SPEC-<area>-<n>`**
  — the next debugger learns from it.

**Then ask: what would have prevented this bug?** Architectural answers (no good seam, tangled
callers, hidden coupling) → record the deepening opportunity through `codebase-design`
(ch. 20); a finding that implicates the **spec** → the asymmetry rule, amend in Design;
another role's surface → `/handoff`. Make the recommendation *after* the fix is in — you know
more now than when you started.

## Where this hooks into `/implement-spec`

Two failure surfaces route here: **step-5 test failures** the loop can't explain, and
**step-3.4 parity drift** the standard routes don't account for (token drift → library
re-sync; frame wrong → Design; what remains — behaviourally mysterious drift — is a bug).

## Relationship to ISO 5055

Regression-test-before-fix and symptom-pinned loops are the process half of **Reliability**
([`docs/ISO-5055.md`](../../../docs/ISO-5055.md)); the mechanical half is the provisioned
product gate (ch. 23) and, for the framework's own scripts, `scripts/quality-gate`.

## Triggers

- "diagnose", "debug this", a report of something broken/throwing/failing/slow.
- `/implement-spec` step-5 failures; unattributable parity drift at step 3.4.
- A performance regression ("slower after the last merge") — enter at Phase 1's perf branch.
