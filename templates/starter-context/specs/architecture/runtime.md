<!-- artifact: specs/architecture/runtime.md | mode: design-architecture | updated: <DATE> | evidence: requirements/process-flows/exception-register.md; code migrations -->

# Runtime — Architecture (v0.1)

> **Answers: *what happens when it runs?*** Concurrency and correctness contracts, the per-operation
> mechanisms that enforce them, and the offline-write policy. For **shipped** operations this file
> states the *contract and the reasoning* — the implementation lives in code; it is not copied here.
> Designed-but-unshipped operations are carried in full, status-tagged, until their code lands.

## §1 · Contracts

<!-- The numbered invariants that make concurrent use correct. Each should be checkable and should
     state its CONSEQUENCE, not just the rule — a read convention a subscriber must honour is as
     load-bearing as the constraint that created it. Examples of the kind:
       1. <what is derived rather than stored, and why that makes concurrency safe>
       2. <uniqueness scoping, and the read convention it forces on every consumer>
       3. <what must be atomic and server-side, and what may be last-write-wins>
       4. <idempotency: one mechanism per write shape — see below>
       5. <terminal states, and what may never be resurrected>
       6. <determinism: anything involving chance must be seeded, never random()> -->

### Idempotency — one mechanism per write shape {#idempotency}

Every side-effecting write must survive double-submit, lost-response retry and offline replay. The
mechanism follows the *shape* of the write; it is never bolted on.

| Write shape | Mechanism | Client key? |
|---|---|---|
| Convergent status transition | natural **status-gate** — guarded on the prior status, so a replay updates nothing | none needed |
| Create | **client-supplied row id**, which *is* the idempotency key | the id serves both |
| Value-moving request | **client-supplied idempotency key**, uniquely indexed; a replay returns the original outcome | required |

## §2 · Operation contracts

<!-- One `§INT-NN` section per mutating operation the register binds. Keyed by INT id, never by
     position. For a SHIPPED operation: the contract + the non-obvious reasoning (why this guard,
     what race it closes), not the implementation.

### §INT-NN — <operation>
- **Contract:** <what it guarantees>
- **Idempotency:** <which mechanism, and why that shape>
- **Refusals:** <typed outcomes → their EXC ids>
-->

## §3 · Designed — not built

<!-- Operations no code implements yet. This IS the SSOT until it does. Same per-subsystem shape as
     data.md §3, status-tagged `designed — not built (Slice N)` with its build-obligation handoff. -->

## §4 · Offline & sync

### Offline-write policy

Classify each mutation by whether server-side state can **decline** it at the moment it executes:

| Class | Definition | Offline behaviour | Why |
|---|---|---|---|
| **Unconditional** | always succeeds if the input was valid when queued | **queue** locally, replay on reconnect, act optimistically | nothing about the world can make it wrong between queue and replay |
| **Refusable** | server state (a balance, a token, an availability flag) can decline it, and that state can drift while offline | **block** — require connectivity | deferring the refusal risks a stale decision surfacing later as a confusing reversal |

| Operation | Class | Offline behaviour |
|---|---|---|
| <operation> | <class> | <queue / block> |

<!-- If a durable client-side outbox exists, state its contract here: enqueue + optimistic fold,
     replay order, how replayed writes reconcile by identity, and what happens to a write the server
     hard-rejects (park it — never silently drop). -->
