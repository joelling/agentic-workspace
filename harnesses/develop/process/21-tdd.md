# TDD — red-green vertical slices over the acceptance criteria

> **Role: Develop** | Skill: `tdd` | Write-scope: `product-codebase/` (tests co-located with
> the code; the spec is read-only)
> This chapter is the deep method behind the `tdd` skill. The skill carries the loop the agent
> runs; this chapter carries what a good test is, where tests go, the anti-patterns, and the
> rules.
> (Ported and adapted from an external MIT-licensed skills library — dispositions in
> [`harnesses/SKILLS-PORT.md`](../../SKILLS-PORT.md), attribution and license in
> [`THIRD_PARTY_NOTICES.md`](../../../THIRD_PARTY_NOTICES.md).)

TDD is the red → green loop. Every section applies on every cycle — consult them before and
during the loop, not after. Test names and interface vocabulary come from the corpus
(`product-context/INDEX.md`, the data dictionary) so tests speak the product's domain
language; decisions recorded in `product-context/decisions/` are respected (read-only).

## What a good test is

Tests verify behaviour through public interfaces, not implementation details. Code can change
entirely; tests shouldn't. A good test reads like a specification — "user can checkout with
valid cart" tells you exactly what capability exists — and survives refactors because it
doesn't care about internal structure. Examples: [`skills/tdd/tests.md`](../skills/tdd/tests.md);
mocking guidance: [`skills/tdd/mocking.md`](../skills/tdd/mocking.md).

## Seams — where tests go

A **seam** is the public boundary you test at (vocabulary: ch. 20). Tests live at seams, never
against internals.

**Test only at pre-agreed seams.** Before writing any test, write down the seams under test
and confirm them with the human — grounded in the driving `SPEC-<area>-<n>`'s acceptance
criteria, since each AC names an observable behaviour some seam must carry. No test is written
at an unconfirmed seam: agreeing the seams up front is how testing effort lands on the
critical paths instead of every edge case. (Confirming seams is a decision, not a fact — the
`grilling` method's recommendation-paired questioning applies.)

## The AC contract (inherited — the `test-author` constraint)

- **Each acceptance criterion in the spec maps to ≥ 1 test, legibly named** so the mapping is
  auditable.
- Tests are written **only under `product-codebase/`**; the spec is never edited from here.
- Never assert behaviour the spec doesn't sanction — a test wanting unsanctioned behaviour is
  scope creep in disguise.

## Anti-patterns

- **Implementation-coupled** — mocks internal collaborators, tests private methods, or
  verifies through a side channel (querying the database instead of using the interface). The
  tell: the test breaks when you refactor but behaviour hasn't changed.
- **Tautological** — the assertion recomputes the expected value the way the code does, so it
  passes by construction. Expected values come from an independent source of truth — a
  known-good literal, a worked example, **the spec's AC**.
- **Horizontal slicing** — writing all tests first, then all implementation. Bulk tests verify
  *imagined* behaviour and go insensitive to real changes. Work in **vertical slices** — one
  test → one implementation → repeat, each test a **tracer bullet** that responds to what the
  last cycle taught you.
- **Coincidental fixtures** — every entity seeded with the same handful of IDs (`id = 1`
  everywhere), so a mis-joined key still matches and a wrong query returns a plausible
  green. Assign **disjoint ID ranges per entity type** (units 100+, platforms 200+, … —
  sequenced factory offsets): a wrong key relationship then fails red on its first run
  instead of shipping as a silent bug. The tell: a join/query test that stays green when
  you shuffle which fixture rows relate to which.

## Rules of the loop

- **Red before green.** Write the failing test first, then only enough code to pass it. No
  speculative features.
- **One slice at a time.** One seam, one test, one minimal implementation per cycle.
- **Refactoring is not part of the loop.** It belongs to the review stage — the
  `code-reviewer` sub-agent's Standards axis — not the red → green cycle.
- **A red test that reveals the *spec* is wrong is not a wrong test.** That is the asymmetry
  rule firing: switch to the Design harness and amend the spec (traceable), never bend the
  test to the code or the code away from the spec.

## Where the loop sits in `/implement-spec`

The command's steps 3–5 run this loop per slice: seams agreed against the spec's ACs → red →
minimal green (composing screens per ch. 19 where the slice is UI) → next AC. Step 5 then
closes by verifying every AC has its legibly-named test and the full suite is green — tests
**close** the implementation, they don't trail it. An unexplained red at that point is a bug:
run ch. 22's diagnosis loop.

## Relationship to ISO 5055

AC-pinned, seam-level tests are the process half of the **Reliability** characteristic the
mechanical gates measure (`scripts/quality-gate` for the framework surface; the provisioned
product gate — ch. 23): [`docs/ISO-5055.md`](../../../docs/ISO-5055.md).

## Triggers

- Building a feature or fixing a bug test-first; "tdd", "red-green-refactor", "test-drive".
- `/implement-spec` step 4 (the default build discipline).
- `diagnosing-bugs` Phase 5 hands over a minimised repro to become a regression test.
