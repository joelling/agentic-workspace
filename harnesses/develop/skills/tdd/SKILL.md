---
name: tdd
description: >
  Red-green vertical slices at pre-agreed seams: confirm the seams against the driving spec's
  acceptance criteria, write the failing test, implement minimally to green, repeat one slice
  at a time; refactoring waits for review. Each AC ends up with at least one legibly-named
  test. Triggers on: "tdd", "red-green-refactor", "test-drive", "write the failing test
  first", "test-first".
---

# TDD — red-green vertical slices over the acceptance criteria

> **Role: Develop** | Write-scope: `product-codebase/` — tests co-located with the code; the
> spec is read-only. Deep method: [`process/21-tdd.md`](../../process/21-tdd.md).

## Dependency check

- The driving `SPEC-<area>-<n>` (read-only) — its acceptance criteria are the test list.
- **Seams confirmed** with the human before the first test (ch. 20 vocabulary; grounded in
  the ACs; recommendation-paired questions per `grilling`). No test at an unconfirmed seam.

## Workflow

1. **Agree the seams.** Map each AC to the seam that carries its observable behaviour;
   confirm the list.
2. **Red.** Write ONE failing test at a confirmed seam — named so its AC is legible, expected
   value from an independent source (a known-good literal, the AC itself — never recomputed
   the way the code computes it).
3. **Green.** Only enough implementation to pass. No speculative features.
4. **Next slice.** One seam, one test, one minimal implementation per cycle — vertical
   tracer-bullet slices, never all-tests-then-all-code.
5. **Close.** Every AC has ≥ 1 legibly-named test; the full suite is green. Refactoring goes
   to the review stage (`code-reviewer`, Standards axis) — not this loop.

## Rules

- Tests only under `product-codebase/`; never edit the spec from here.
- Never assert behaviour the spec doesn't sanction.
- **Fixture IDs are disjoint per entity type** (offset ranges / sequenced factories): a
  wrong join or key mapping must fail red, never pass on coincidentally equal IDs
  (ch. 21 anti-pattern: *coincidental fixtures*).
- Mock at system boundaries only ([`mocking.md`](mocking.md)); good/bad test examples in
  [`tests.md`](tests.md).
- **A red test that reveals the spec is wrong → the asymmetry rule:** switch to Design and
  amend the spec. Never bend the test.
- An unexplained red after the loop closes is a bug → `diagnosing-bugs`.
