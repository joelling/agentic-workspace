---
name: codebase-design
description: >
  Designs deep modules at clean seams before the code is written: the shared vocabulary (module,
  interface, seam, adapter, depth), the deletion test, and design-it-twice for a contested
  interface. Also the vocabulary source for tdd and diagnosing-bugs. Triggers on: "where should
  the seam go", "deep module", "design the interface", "module boundaries", "design it twice".
---

# Codebase Design — deep modules at clean seams

> **Develop role.** Writes nothing of its own: the design lands as the shape of the code it
> precedes, and the decision is recorded in the PR or spec thread. How this mode connects to the
> others: chapter [`20-codebase-design.md`](../../process/20-codebase-design.md).

A **deep module** carries a lot of behaviour behind a small interface, placed at a clean seam and
testable through that interface. The aim is leverage for callers, locality for maintainers, and
testability for everyone. Name domain concepts in the corpus's language (`product-context/INDEX.md`,
the registers, the data dictionary), never a parallel glossary.

## Glossary — use these terms exactly

Don't substitute "component," "service," "API," or "boundary." Consistent language is the
whole point — `tdd`, `diagnosing-bugs` and the `code-reviewer` sub-agent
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

## Workflow

1. **Name the module and its callers.** Say what behaviour concentrates here and who crosses the
   interface. Read the driving `SPEC-<area>-<n>` and `product-codebase/CLAUDE.md` first.
2. **Draft the interface,** then ask whether it could have fewer methods, simpler parameters or
   more complexity hidden.
3. **Place the seam.** Handle each dependency by its category, per [`DEEPENING.md`](DEEPENING.md):
   in-process, local-substitutable, remote-but-owned, or true-external.
4. **Design it twice when the interface is contested.** Spawn parallel sub-agents with radically
   different constraints, per [`DESIGN-IT-TWICE.md`](DESIGN-IT-TWICE.md). Compare them on depth,
   locality and seam placement, then recommend one. Give a strong read, not a menu.
5. **Apply the deletion test,** then record the interface sketch and the seam rationale in the PR or
   spec thread, and hand the agreed seams to `tdd`.

## Rules

- Restructuring inside a module is sanctioned within the spec's implementation. Behaviour or
  architecture the spec does not cover goes to the Design harness: amend the spec, never diverge in
  code (the asymmetry rule).
- Shallow-module smells that `code-reviewer` flags on its Standards axis come back here for a
  design, not a patch.
