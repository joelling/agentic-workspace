# Diagnosing Bugs — the feedback-loop discipline

> **Role: Develop** | Skill: [`diagnosing-bugs`](../skills/diagnosing-bugs/SKILL.md) | Write-scope:
> `product-codebase/` (instrumentation, fixes, regression tests; throwaway harnesses under
> `product-codebase/scripts/debug/`, deleted at cleanup)
> (Ported and adapted from an external MIT-licensed skills library — dispositions in
> [`harnesses/SKILLS-PORT.md`](../../SKILLS-PORT.md), attribution and license in
> [`THIRD_PARTY_NOTICES.md`](../../../THIRD_PARTY_NOTICES.md).)

The six phases live in the skill, because Phase 1 needs every route and criterion on every run.
This chapter covers why the discipline is shaped this way and where it plugs into the house method.

## Why the loop comes first

Theory-first debugging reads code, forms a plausible story and patches it, and the patch often
fixes a neighbouring bug instead of the one the user saw. A red-capable command is a fact about the
bug that every later phase can test against, so the method refuses to hypothesise until one exists.
The minimised repro then does double duty: it shrinks the hypothesis space, and it becomes the
regression test.

## What the port changed

- The human-in-the-loop template was rewritten as POSIX `sh`, so it sits on the quality gate's
  scanned surface.
- Hypothesis rankings go to the human with a recommended starting point, following the house rule
  that a question always carries a recommendation.
- The post-mortem routes by owner: architecture to `codebase-design`, a wrong spec to the Design
  harness under the asymmetry rule, and anything else to `/handoff`. The confirmed hypothesis is
  recorded with its spec ID so the next debugger finds it.

## Where this hooks into `/implement-spec`

Two failure surfaces route here: test failures at the command's verify step that the loop cannot
explain, and parity drift that the standard routes do not account for. Token drift goes to a
library re-sync and a wrong frame to Design; behaviourally mysterious drift that remains is a bug.

## Relationship to ISO 5055

Regression-test-before-fix and symptom-pinned loops are the process half of **Reliability**
([`docs/ISO-5055.md`](../../../docs/ISO-5055.md)); the mechanical half is the provisioned product
gate (chapter 23) and, for the framework's own scripts, `scripts/quality-gate`.
