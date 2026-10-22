---
name: tdd
description: >
  Test-first development over a spec's acceptance criteria: agree the seams, then red-green
  vertical slices, one failing test and one minimal implementation at a time, until every
  criterion has a named test. Triggers on: "tdd", "red-green-refactor", "test-first", "write the
  failing test first".
---

# TDD — red-green vertical slices over the acceptance criteria

> **Develop role.** Tests go only under `product-codebase/`, next to the code; the spec is
> read-only. Every section below applies on every cycle, so read it before the loop, not after.
> Why the loop sits where it does: chapter [`21-tdd.md`](../../process/21-tdd.md).

Take test names and interface vocabulary from the corpus (`product-context/INDEX.md`, the data
dictionary), so tests speak the product's domain language.

## What a good test is

A good test verifies behaviour through a public interface, not implementation details. The code can
change entirely and the test still holds. It reads like a specification: "user can check out with a
valid cart" says exactly what capability exists. Examples are in [`tests.md`](tests.md); mocking
guidance is in [`mocking.md`](mocking.md): mock at system boundaries only.

## Seams: where tests go

A **seam** is the public boundary you test at; `codebase-design` carries the vocabulary. Tests live
at seams, never against internals.

Before writing any test, map each acceptance criterion (AC) of the driving `SPEC-<area>-<n>` to the
seam that carries its observable behaviour, and confirm that list with the human, each question
paired with your recommended answer. No test is written at an unconfirmed seam. Agreeing seams first
is how effort lands on the critical paths instead of every edge case.

## The loop

1. **Red.** Write one failing test at a confirmed seam, named so its AC is obvious. Take the expected
   value from an independent source, such as a known-good literal, a worked example or the AC itself.
2. **Green.** Write only enough code to pass it. No speculative features.
3. **Next slice.** One seam, one test, one minimal implementation per cycle. Each test is a
   **tracer bullet** that responds to what the last cycle taught you.
4. **Close** when every AC has at least one legibly named test and the full suite is green.

Refactoring is not part of the loop. It belongs to review: the `code-reviewer` sub-agent's
Standards axis.

## Anti-patterns

- **Implementation-coupled:** mocks internal collaborators, tests private methods, or checks through
  a side channel such as querying the database instead of using the interface. The tell: the test
  breaks on a refactor that did not change behaviour.
- **Tautological:** the assertion recomputes the expected value the way the code does
  (`expect(add(a, b)).toBe(a + b)`), so it passes by construction and can never disagree with the code.
- **Horizontal slicing:** writing all the tests first, then all the code. Bulk tests verify imagined
  behaviour, test the shape of things, and stop responding to real changes.
- **Coincidental fixtures:** every entity seeded with the same few IDs (`id = 1` everywhere), so a
  mis-joined key still matches and a wrong query returns a plausible green. Give each entity type a
  disjoint ID range (units 100+, platforms 200+, or offset factories), so a wrong key relationship
  fails red on its first run. The tell: a join test that stays green when you shuffle which rows
  relate to which.

## Rules

- Never assert behaviour the spec does not sanction. A test that wants it is scope creep.
- A red test that shows the *spec* is wrong is the asymmetry rule firing: switch to the Design
  harness and amend the spec. Never bend the test to the code, or the code away from the spec.
- An unexplained red after the loop closes is a bug: hand it to `diagnosing-bugs`.
