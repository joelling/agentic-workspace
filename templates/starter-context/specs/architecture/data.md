<!-- artifact: specs/architecture/data.md | mode: design-architecture | updated: <DATE> | evidence: requirements/ia/data-dictionary.md, requirements/ia/data-flows.md; code migrations -->

# Data — Architecture (v0.1)

> **Answers: *what's true of data at rest?*** The **doctrine** — the structural invariants the schema
> must encode — plus any **designed-but-unshipped** schema. The shipped physical schema is owned by
> the code migrations / schema MCP, and field semantics by `requirements/ia/data-dictionary.md`
> (`FLD-`). This file points at both; it never mirrors them.

## §1 · Doctrine

<!-- The structural rules that outlive any one table. Each is a claim a reviewer could test.
     Examples of the KIND of rule that belongs here:
       1. <what is derived vs. stored, and why that choice is load-bearing>
       2. <uniqueness / slot invariants, and the read convention they imply>
       3. <append-only families and what may never be updated in place>
       4. <retire-vs-delete policy, and what would be orphaned by a hard delete>
       5. <identity: who mints an id, and what that enables downstream>
     State the consequence, not just the rule — a read convention is as load-bearing as a constraint. -->

## §2 · Shipped schema — pointer, not copy

**The migrations are the SSOT.** <Link the migrations directory.> This file deliberately carries no
DDL or ERD for shipped tables: a mirror drifts, and a drifted mirror is worse than no mirror.

## §3 · Designed — not built

<!-- Schema no migration implements yet. This IS the SSOT until one does. For each subsystem:

### <Subsystem> — `designed — not built (Slice N)`
> **Status:** no migration implements this. Build obligation: <handoff id>.
<the DDL / structure, with its load-bearing invariants stated>

When the code ships, retire this block to a pointer at the migration — the file structure does not
change. Behaviour for the same subsystem lives in runtime.md; its grants in security.md. -->
