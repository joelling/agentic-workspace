# TDD — red-green vertical slices over the acceptance criteria

> **Role: Develop** | Skill: [`tdd`](../skills/tdd/SKILL.md) | Write-scope: `product-codebase/`
> (tests co-located with the code; the spec is read-only)
> (Ported and adapted from an external MIT-licensed skills library — dispositions in
> [`harnesses/SKILLS-PORT.md`](../../SKILLS-PORT.md), attribution and license in
> [`THIRD_PARTY_NOTICES.md`](../../../THIRD_PARTY_NOTICES.md).)

The loop, what a good test is, the seams and the anti-patterns all live in the skill, because the
agent needs every one of them on every cycle. This chapter covers how the loop fits the house
method.

## What the port changed

Upstream's TDD skill tests at seams the user confirms. Here the seams are grounded in the driving
spec's acceptance criteria, because each AC names an observable behaviour some seam must carry, and
every AC must end with at least one legibly named test so the mapping can be audited. Two
anti-patterns were added from practice: expected values taken from the AC rather than recomputed,
and coincidental fixtures, which let a wrong join pass because every entity shared `id = 1`.

A red test that exposes a wrong spec is treated as the asymmetry rule firing rather than as a bad
test. The spec is amended in the Design harness, which keeps the change traceable.

## Where the loop sits in `/implement-spec`

The command runs this loop per slice: seams agreed against the spec's ACs, then red, then minimal
green (composing screens through `implement-screen` where the slice is UI), then the next AC. It
closes by checking that every AC has its test and the full suite is green. An unexplained red at
that point goes to `diagnosing-bugs`.

## Relationship to ISO 5055

AC-pinned, seam-level tests are the process half of the **Reliability** characteristic that the
mechanical gates measure (`scripts/quality-gate` for the framework; the product gate in chapter 23):
[`docs/ISO-5055.md`](../../../docs/ISO-5055.md).
