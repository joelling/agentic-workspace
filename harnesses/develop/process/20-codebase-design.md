# Codebase Design — deep modules at clean seams

> **Role: Develop** | Skill: `codebase-design` | Write-scope: `product-codebase/` (the design
> lands as the shape of the code it precedes; no artefact directory of its own)
> This chapter is the deep method behind the `codebase-design` skill. The skill carries the
> triggers and the workflow the agent runs; this chapter carries the full vocabulary and the
> reasoning behind it.

Design **deep modules**: a lot of behaviour behind a small interface, placed at a clean seam,
testable through that interface. Use this language and these principles wherever code is being
designed or restructured. The aim is leverage for callers, locality for maintainers, and
testability for everyone. (Ported and adapted from an external MIT-licensed skills library —
dispositions in [`harnesses/SKILLS-PORT.md`](../../SKILLS-PORT.md), attribution and license in
[`THIRD_PARTY_NOTICES.md`](../../../THIRD_PARTY_NOTICES.md).)

## Glossary — use these terms exactly

Don't substitute "component," "service," "API," or "boundary." Consistent language is the
whole point — `tdd` (ch. 21), `diagnosing-bugs` (ch. 22), and the `code-reviewer` sub-agent
all consume this vocabulary.

- **Module** — anything with an interface and an implementation. Deliberately scale-agnostic:
  a function, class, package, or tier-spanning slice. *Avoid:* unit, component, service.
- **Interface** — everything a caller must know to use the module correctly: the type
  signature, but also invariants, ordering constraints, error modes, required configuration,
  and performance characteristics. *Avoid:* API, signature (too narrow — type-level only).
- **Implementation** — what's inside a module, its body of code.
- **Depth** — leverage at the interface: the amount of behaviour a caller (or test) can
  exercise per unit of interface they have to learn. A module is **deep** when a large amount
  of behaviour sits behind a small interface, **shallow** when the interface is nearly as
  complex as the implementation.
- **Seam** — a place where you can alter behaviour without editing in
  that place; the *location* at which a module's interface lives. Where to put the seam is its
  own design decision, distinct from what goes behind it. *Avoid:* boundary (overloaded with
  DDD's bounded context).
- **Adapter** — a concrete thing that satisfies an interface at a seam. Describes *role*
  (what slot it fills), not substance. A thing can be a small adapter with a large
  implementation (a Postgres repo) or a large adapter with a small implementation (an
  in-memory fake).
- **Leverage** — what callers get from depth: more capability per unit of interface learned.
  One implementation pays back across N call sites and M tests.
- **Locality** — what maintainers get from depth: change, bugs, knowledge, and verification
  concentrate in one place rather than spreading across callers. Fix once, fixed everywhere.

## Deep vs shallow

A **deep module** hides complex logic behind few methods and simple params; a **shallow**
module's interface is nearly as wide as its implementation (a pass-through). When designing an
interface, ask: can I reduce the number of methods? simplify the parameters? hide more
complexity inside?

## Principles

- **Depth is a property of the interface, not the implementation.** A deep module can be
  internally composed of small, swappable parts — they just aren't part of the interface. A
  module can have **internal seams** (private to its implementation, used by its own tests) as
  well as the external seam at its interface.
- **The deletion test.** Imagine deleting the module. If complexity vanishes, it was a
  pass-through. If complexity reappears across N callers, it was earning its keep.
- **The interface is the test surface.** Callers and tests cross the same seam. If you want to
  test *past* the interface, the module is probably the wrong shape.
- **One adapter means a hypothetical seam. Two adapters means a real one.** Don't introduce a
  seam unless something actually varies across it (typically production + test).

## Designing for testability

1. **Accept dependencies, don't create them** — pass the gateway in; don't `new` it inside.
2. **Return results, don't produce side effects** — `calculateDiscount(cart): Discount`
   beats `applyDiscount(cart): void`.
3. **Small surface area** — fewer methods, fewer tests needed; fewer params, simpler setup.

## Where the design is recorded

This mode produces no artefact directory. The interface sketch, seam-placement decision, and
(when contested) the design-it-twice comparison are recorded **in the PR / spec thread** of the
work they precede — the design then lands as the shape of the code. Vocabulary for domain
concepts comes from the corpus (`product-context/INDEX.md`, the registers, the data
dictionary), never from a parallel glossary; architecture decisions live in
`product-context/decisions/` (read-only here — human-committed).

## Going deeper (in-skill reference)

- **Deepening a cluster given its dependencies** — `skills/codebase-design/DEEPENING.md`:
  dependency categories (in-process / local-substitutable / remote-but-owned / true-external),
  seam discipline, and replace-don't-layer testing.
- **Exploring alternative interfaces** — `skills/codebase-design/DESIGN-IT-TWICE.md`: spawn
  parallel sub-agents to design the interface several radically different ways, then compare
  on depth, locality, and seam placement.

## Relationship to neighbouring modes

| Neighbour | Relationship |
|---|---|
| `tdd` (ch. 21) | Tests live at the seams this mode places; the seam agreement precedes the first red test. |
| `diagnosing-bugs` (ch. 22) | The regression test lands at a **correct seam**; "no correct seam exists" is a design finding that comes back here. |
| `code-reviewer` (sub-agent) | Its Standards axis names the shallow-module smells (Middle Man, Message Chains, Speculative Generality…); this chapter is the fix vocabulary. |
| ISO 5055 Maintainability | Deep modules are the method-level complement of the mechanical checks (`py-complexity`, dead code) — see [`docs/ISO-5055.md`](../../../docs/ISO-5055.md). |
| **The asymmetry rule** | Module-internal restructuring is sanctioned within a spec's implementation. Behaviour or architecture the spec doesn't cover routes to **Design** (amend the spec — never diverge in code). This boundary is the recorded reason upstream's `improve-codebase-architecture` was skipped (see the port ledger). |

## Triggers

- The user wants to design or improve a module's interface, decide where a seam goes, or make
  code more testable — before writing it.
- `tdd` needs seams agreed; `diagnosing-bugs` found no correct seam for a regression test.
- The `code-reviewer` flagged shallow-module smells and the fix needs a design, not a patch.
