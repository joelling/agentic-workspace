<!-- artifact: specs/architecture/security.md | mode: design-architecture | updated: <DATE> | evidence: requirements/ia/rbac.md; code migrations -->

# Security — Architecture (v0.1)

> **Answers: *who can do what, and why is that safe?*** The **posture** and the access-control
> **doctrine**. Shipped mechanisms (policies, grants, guards) live in code — this file states the
> stance they implement and the invariants they must not break, so a reviewer can tell whether an
> implementation is faithful.

## §1 · Posture

<!-- The stance, in plain claims a non-specialist can check. The kind of thing that belongs:
     - who authenticates, and who deliberately does NOT
     - where the REAL boundary is (and which affordances are convenience, not security — say so
       explicitly: a gate that is not a boundary must never be mistaken for one)
     - what data is deliberately minimal, and which regimes that maps to
     - secrets: what may reach the client, what must never, and where the rest resolves from -->

## §2 · Access-control doctrine

<!-- The shape every mechanism must follow. Examples of the KIND of rule:
     - privilege-escalation hardening for any elevated-privilege routine
     - which writes may never be client-originated, and the bootstrap that replaces them
     - column-restricted writes: which fields are system-derived and why a client must not set them
       (state the attack: what could a client otherwise fake or back-date?)
     - delete revocations, and which cascades legitimately bypass them
     - append-only families that are read-only to clients -->

## §3 · Designed — not built

<!-- Grants/policies that ride with an unshipped subsystem, status-tagged, mirroring the same
     subsystem headings used in data.md §3 and runtime.md §3. -->
