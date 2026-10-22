# Codebase Design — deep modules at clean seams

> **Role: Develop** | Skill: [`codebase-design`](../skills/codebase-design/SKILL.md) | Write-scope:
> `product-codebase/` (the design lands as the shape of the code it precedes; no artefact
> directory of its own)
> (Ported and adapted from an external MIT-licensed skills library — dispositions in
> [`harnesses/SKILLS-PORT.md`](../../SKILLS-PORT.md), attribution and license in
> [`THIRD_PARTY_NOTICES.md`](../../../THIRD_PARTY_NOTICES.md).)

The vocabulary, principles and workflow live in the skill, because every run and every consuming
skill needs them. This chapter records how the mode fits the house method.

## Why the design has no artefact of its own

The interface sketch, the seam decision and any design-it-twice comparison are recorded in the PR
or spec thread of the work they precede, and the design then lands as the shape of the code. A
separate design document would be a second copy of what the code already says, and it would drift.
Architecture decisions that need a durable record are ADRs in `product-context/decisions/`, which
humans commit.

## Relationship to neighbouring modes

| Neighbour | Relationship |
|---|---|
| `tdd` (ch. 21) | Tests live at the seams this mode places; the seam agreement precedes the first red test. |
| `diagnosing-bugs` (ch. 22) | The regression test lands at a **correct seam**; "no correct seam exists" is a design finding that comes back here. |
| `code-reviewer` (sub-agent) | Its Standards axis names the shallow-module smells (Middle Man, Message Chains, Speculative Generality…); this chapter is the fix vocabulary. |
| ISO 5055 Maintainability | Deep modules are the method-level complement of the mechanical checks (`py-complexity`, dead code) — see [`docs/ISO-5055.md`](../../../docs/ISO-5055.md). |
| **The asymmetry rule** | Module-internal restructuring is sanctioned within a spec's implementation. Behaviour or architecture the spec doesn't cover routes to **Design** (amend the spec — never diverge in code). This boundary is the recorded reason upstream's `improve-codebase-architecture` was skipped (see the port ledger). |

