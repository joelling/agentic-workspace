<!-- artifact: specs/architecture/stack.md | mode: design-architecture | updated: <DATE> | evidence: requirements/ia/integration-register.md; decisions/ -->

# Stack — Architecture (v0.1)

> **Answers: *what are we using?*** The chosen stack and every **concrete provider binding** the
> `INT-NN` register points at. The register states each dependency **agnostically**; this file is its
> concrete realisation. The stack *decision and its rejected alternatives* belong in an `ADR-<n>` —
> reference it here, never restate the argument.

## §1 · The shape

<!-- A sentence or two: the overall deployment shape (e.g. static SPA + managed backend; server-rendered
     app + queue + worker). The diagram itself lives in INDEX.md's topology map. -->

## §2 · Provider bindings

<!-- One `§INT-NN` section per integration the register binds. Keyed by INT id so the pointer survives
     any reordering or growth — never by position.

### §INT-01 — <agnostic name from the register>
- **Provider:** <concrete service + version/tier>
- **Topology / region / connection:** <…>
- **Realises:** [[INT-01]]
- **Notes:** <only what the register cannot hold>
-->

| Binding | Concrete provider | Tier / mode | Realises |
|---|---|---|---|
| <capability> | <provider> | <tier> | [[INT-NN]] |

## §3 · Platform capabilities

<!-- Client/runtime platform facts that are bindings rather than behaviour: PWA/installability,
     native capabilities, browser or device targets. Behaviour goes to runtime.md; layout and
     interaction guidance belong to design/, not here. -->
