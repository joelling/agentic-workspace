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

- The driving `SPEC-<area>-<n>`, which is read-only. Its acceptance criteria are the test
  list.
- The seams, confirmed with the human before the first test. A **seam** is the public
  boundary a test runs against. Chapter 20 carries the vocabulary. Ground the seam list in
  the acceptance criteria, and pair each question with a recommended answer the way
  `grilling` does. No test is written at an unconfirmed seam.

## Workflow

1. **Agree the seams.** Map each acceptance criterion (AC) to the seam that carries its
   observable behaviour, then confirm the list.
2. **Red.** Write ONE failing test at a confirmed seam. Name it so its AC is legible. Take
   the expected value from an independent source, such as a known-good literal or the AC
   itself, never recomputed the way the code computes it.
3. **Green.** Only enough implementation to pass. No speculative features.
4. **Next slice.** One seam, one test, one minimal implementation per cycle, never
   all-tests-then-all-code. These are **vertical tracer-bullet slices**: each cycle responds
   to what the last one taught you.
5. **Close.** Every AC has at least one legibly-named test, and the full suite is green.
   Refactoring belongs to the review stage, run by `code-reviewer` on its Standards axis,
   rather than to this loop.

## Rules

- Tests go only under `product-codebase/`. Never edit the spec from here.
- Never assert behaviour the spec doesn't sanction.
- **Fixture IDs are disjoint per entity type**, using offset ranges or sequenced factories.
  A wrong join or key mapping must then fail red, never pass on coincidentally equal IDs.
  Chapter 21 calls this anti-pattern *coincidental fixtures*.
- Mock at system boundaries only ([`mocking.md`](mocking.md)); good/bad test examples in
  [`tests.md`](tests.md).
- A red test that reveals the *spec* is wrong is the asymmetry rule firing. Switch to Design
  and amend the spec. Never bend the test.
- An unexplained red after the loop closes is a bug, so hand it to `diagnosing-bugs`.
