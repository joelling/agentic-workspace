---
name: design-architecture
description: >
  Owns the product's concrete technical layer — product-context/specs/architecture/, sharded by
  CONCERN from day 0 (INDEX + stack, data, runtime, security, operations, quality) and grown file
  by file, never a single doc that must later be split. Author/maintain (the normal mode): route
  each fact by the question it answers, recording concrete provider bindings the integration
  register points at, concurrency/idempotency/offline contracts with no richer home, security
  posture, ops and the NFR matrix — plus designed-but-unshipped subsystem design, status-tagged,
  since no richer SSOT exists for it yet. Evict anything a tool or register already owns (shipped
  schema → migrations + data-dictionary; integration/data-flow detail → INT/DF registers; decisions
  → ADRs) via the handoff queue. Triggers
  on: "system architecture", "architecture doc", "ARCHITECTURE.md", "provider bindings", "concrete
  provider", "offline-write policy", "refactor the architecture doc", "thin the architecture doc",
  "shard the architecture by concern", "concern file".
---

# Design Architecture — the concrete technical layer, sharded by concern

> **Role: Design** | Write-scope: the **architecture family**, meaning everything under
> `product-context/specs/architecture/` and nothing else. Everything this mode evicts belongs to
> **another role's** scope. It routes those out through the **handoff queue** (`/handoff`), never by
> widening scope.
>
> This mode is **skill-carried**: this SKILL.md is its own single source of truth, with no separate
> `process/` chapter, like the base coordination modes.

This family is the concrete counterpart to the agnostic requirement registers. Definition's
`INT-NN` and `DF-NN` entries stay tech-agnostic and point *into* it through their
`Binds to: architecture/<concern>.md §INT-NN` line
([`design-ia`](../../../definition/skills/design-ia/SKILL.md)).

Its job is to own the *concrete provider*, and only that. To that it adds the contracts nothing
else can hold, and the design no code has implemented yet. Left ungoverned it becomes a catch-all.
Schema dumps, endpoint inventories and buried decisions collect there, bloating every context load
and rotting on every migration.

The family is sharded by concern from day 0, and that is the whole point of it. A single starter
file defers the split to an indeterminate future, and that split reliably arrives late, under
pressure, and lossy.

One thing makes day-0 sharding possible: the partition axis. Architectural concerns are knowable up
front, because every product has a stack, data, runtime, security, operations and quality. Product
areas are not knowable up front. So `scripts/scaffold-context` seeds the whole family at project
birth, and the files simply grow.

A concern file holding only its contract is not dead weight. It tells the practitioner what to
record and where.

## The family contract — what belongs, and what does not

**Belongs here (and nowhere richer):**

1. **A one-screen topology map** — the components/services and how they connect. A diagram plus a
   sentence each, not a subsystem manual.
2. **Concrete provider bindings**, one `§` per `INT-NN` that the integration register binds. Each
   records the technical realisation the agnostic requirement deliberately omits: provider,
   version, region and connection topology. Key each one `## §INT-NN`, so that
   `Binds to: architecture/<concern>.md §INT-NN` resolves.
3. **Cross-cutting behavioural contracts with no richer home.** There are two: the
   **offline-write policy** (unconditional → queue / refusable → block) and **RPC idempotency**
   (status-gate else client key). Develop *consumes* these
   ([`develop/CLAUDE.md`](../../../develop/CLAUDE.md)). They are genuinely architecture-level, so
   they belong inline.
4. **Decisions by reference** — `ADR-<n>` pointers, never the decision prose.
5. **Designed-but-unshipped subsystem design** — schema, RPC and trigger design that no migration
   implements yet. Until the code SSOT exists, the concern files are its **SSOT-of-record**, which
   means the authoritative home for that design until a richer one exists. It takes the form of a
   status-tagged per-subsystem `§` in each concern file it touches. When the code lands, retire
   each tagged block to a pointer at the migrations. Never let a handoff be the only home of
   living design.

**Does not belong here.** Evict each of these to the richer SSOT that already owns it. Reference
that SSOT, and never mirror it:

| Content found in ARCHITECTURE.md | Real home | Owning role |
|---|---|---|
| Field / entity catalog, data-at-rest semantics | `requirements/ia/data-dictionary.md` (`FLD-`) | Definition |
| Physical schema / DDL (tables, columns, keys) **that shipped** | code **migrations** / the schema MCP (the develop-plane schema SSOT) — a pointer, not a copy | Develop |
| Integration / data-flow *requirement* detail (contract, failure modes, lifecycle) | `integration-register.md` (`INT-`) · `data-flows.md` (`DF-`) | Definition |
| Endpoint / API / route inventory | the code's OpenAPI / route source | Develop |
| A decision + its rationale ("why Postgres", "why event-driven") | `ADR-<n>` in `decisions/` | human (propose-only) |

Every block gets the same **two-question test**. The test is these two questions, asked in order.

1. **Does a tool or register own this truth *today*?** If yes, the block is a mirror that will
   drift. Evict it and keep at most the pointer.
2. **If no, is it another role's *kind* of content?** Requirement-shaped or decision-shaped content
   routes to its owning register or ADR via handoff. The destination already exists, so absorbing
   it is a small edit for the owner.

Design that no code implements yet fails both questions. It has no richer home, so it stays in the
concern files as the SSOT-of-record. The handoff filed to Develop is a *build obligation
referencing those `§`s*, never the design's only home. A handoff is a queue entry, not a library.

## The family shape — the index over concern files

`scripts/scaffold-context` seeds the family whole at project birth, from
`templates/starter-context/specs/architecture/`:

```
specs/architecture/INDEX.md        ← the INDEX: context + topology map + the concern map
specs/architecture/<concern>.md    ← the six concerns:
                                     stack · data · runtime · security · operations · quality
```

`scaffold-context` never creates a `specs/ARCHITECTURE.md`, so no project starts with one. Where
that path exists at all, the corpus predates day-0 sharding. In that case it survives only as a
**retirement stub**, a retired marker that points at `INDEX.md`.

### Routing — one question per file

Ask what question the fact answers. That names its file, and no deliberation is needed.

| File | Answers | Owns |
|---|---|---|
| `stack` | *What are we using?* | chosen stack, concrete provider bindings (`§INT-NN` each), platform capabilities |
| `data` | *What's true of data at rest?* | data-model doctrine, structural invariants, lifecycle |
| `runtime` | *What happens when it runs?* | concurrency & correctness contracts, operation mechanisms, offline-write policy |
| `security` | *Who can do what, and why is that safe?* | posture, access-control doctrine, secrets |
| `operations` | *How do we run and pay for it?* | deploy, environments, backups, scheduling infra, run cost |
| `quality` | *How do we know it's good enough?* | the NFR realisation matrix — **pointers only** |

- **Tie-break when a fact spans files:** *the artefact goes where its noun lives; the behaviour goes
  where its verb lives.* A table → `data`; the function that writes it → `runtime`; the grant that
  protects it → `security`.
- **Layering, not duplication.** Layer a topic across files instead of repeating it. A topic may
  appear in several files at different altitudes: a provider tier in `stack`, its run cost in
  `operations`, its NFR row in `quality`. State each fact once, concretely, in its owning file, and
  have every other file reference it. `quality.md` is the extreme case, because it may only ever
  point.
- **A subsystem is never a file.** Content that spans concerns gets a status-tagged per-subsystem
  `§` in *each* concern file it touches, rather than a file of its own. One subsystem might hold
  `data.md §Star evolution` and `runtime.md §Star evolution`. This is what stops concern files from
  silently becoming feature files.
- **Split a concern only when it outgrows its file**, for example lifting `offline` out of
  `runtime`. Say so in the INDEX concern map when you do.

### Anchors are stable, never positional

These files are designed to grow, so any positional pointer is a dangling pointer waiting for its
first insertion. Use one of two forms, both of which are position-independent.

- **Binding sections are keyed by integration id.** Write them `## §INT-NN — <name>` and cite them
  as `Binds to: architecture/<concern>.md §INT-NN`. `INT` ids are stable and permanent by the
  register's own rule, so the pointer survives any reordering, insertion or file growth.
- **Doctrine sections use named headings**, cited by slug (`runtime.md#idempotency`).
- **Never cite by ordinal** (`§2`, `§3a`). If you find an ordinal citation, repoint it. The
  register edits are Definition's, so file a handoff.

### Other conventions

- **H1 version convention (freeze-parsed):** every family file's H1 contains the word
  `Architecture` and ends `(vN.N)`, as in `# Runtime — Architecture (v0.1)`.
  `scripts/snapshot-slice` parses exactly this to pin every `.md` under `specs/architecture/` into
  each sprint freeze.
- **Never create mirror docs of evicted kinds**, such as a schema dump, an endpoint inventory or a
  decisions log. A concern file owns doctrine, contracts, bindings, and unshipped design. The
  moment it starts mirroring a richer SSOT it has gone wrong.

## The workflow — author / grow

There is only one workflow. The family already exists, because `scaffold-context` seeded it from
`templates/starter-context/specs/architecture/`. There is no "set it up" step and no later split to
schedule. You are always growing files that are already the right shape.

1. **Route the fact by the question it answers** (the table above), then apply the noun/verb
   tie-break if it spans files. Record it once, concretely, in its owning file.
2. **Check it belongs at all.** Anything requirement-shaped, decision-shaped, or a mirror of shipped
   schema or endpoints belongs upstream, so stop there. File a handoff, and do not record it here.
   The one exception is design that no code implements yet. That has no richer home, so it belongs
   here, status-tagged `designed — not built (Slice N)`.
3. **Key the section stably.** A new concrete dependency gets `## §INT-NN — <name>` in `stack.md`,
   or in `runtime.md` for a mutating operation's contract, so that `Binds to:` resolves by id,
   never by position. A new mutating operation also needs its
   **offline-write class + idempotency mechanism** in `runtime.md`. That pair is the contract
   Develop consumes.
4. **Propose an ADR for a decision**, rather than inlining the rationale. This mirrors
   [`design-governance`](../design-governance/SKILL.md)'s propose-then-reference pattern.
5. **Retire on ship.** When a slice lands the code for a `designed — not built` block, replace that
   block with a pointer at the migration. The file structure does not change.
6. Bump the file's H1 `(vN.N)`, stamp the provenance delta, then re-run
   `scripts/sync-traceability` so that every `Binds to` pointer still resolves.

### Inheriting an unsharded corpus

This is not a separate mode. There is no migration procedure to learn, because the two pieces
already exist.

Run `scripts/scaffold-context` first. It is idempotent: it seeds any missing family file and
overwrites nothing. Then walk the old document block by block through the **eviction table** above,
routing each block by the two-question test exactly as you would any other fact.

Leave a retirement stub where the old file stood, and file the Definition handoff that repoints
every affected `Binds to:` line to `architecture/<concern>.md §INT-NN`. Capture-then-thin applies
as always: nothing leaves until its destination row, handoff payload, or concern file exists.

## Rules

- **Write only the architecture family** (`specs/architecture/**`). Every eviction crosses a role
  boundary, so route it through `/handoff`, never by widening scope and never by a silent switch
  mid-task.
- **Sharded from day 0; grown, never split.** The family is seeded whole at project birth. There is
  no "when do we split it?" question, because the split never happens. A deferred split arrives
  late, under pressure, and lossy. Concerns make this possible, because they are knowable up front
  where product areas are not.
- **Reference the richer SSOT *that exists*; never mirror it.** Shipped schema lives in the
  migrations, the schema MCP and the data-dictionary. Endpoints live in code, and decisions live in
  ADRs. The family points; it does not copy.
- **A handoff is a queue entry, never a home.** Living design, meaning unshipped subsystems, lives
  in status-tagged concern-file `§`s. The handoff to Develop references those `§`s as a build
  obligation. Content whose only remaining home is a handoff body or a git blob was lost, not
  evicted.
- **The requirement is agnostic; the binding is not.** This family owns only the concrete side of
  the `INT-NN` seam. Keep the agnostic requirement in the register.
- **A thin *index* is the goal.** The index holds context, topology and the concern map, and
  nothing else. The family as a whole may grow large, because distributed context is the point.
- **Capture-then-thin.** No content is removed until its destination exists: the register row, the
  handoff payload, or the concern file. That destination must be a durable record, not a line in
  chat.
- **Anchors never encode position.** Bindings key on `§INT-NN`; doctrine keys on a named slug. These
  files grow, so an ordinal citation is a dangling pointer with a delay fuse.
- Versioned into the sprint freeze: `snapshot-slice` pins
  **every `.md` under `specs/architecture/`** via the H1 `(vN.N)` convention. A retirement stub
  carries no version and
  is never pinned. Bump the file's `(vN.N)` on any binding change.
- **Partition by concern, never as mirrors and never by feature.** There are no sibling schema,
  endpoint or decision docs, because those kinds evict. There are no per-subsystem files either,
  because a subsystem spans concerns and gets a status-tagged `§` in each.
