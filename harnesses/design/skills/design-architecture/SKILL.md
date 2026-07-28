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
  → ADRs) via the handoff queue. Decompose is the LEGACY path: migrate an inherited monolithic
  ARCHITECTURE.md into the concern family, leaving a retirement stub. Triggers
  on: "system architecture", "architecture doc", "ARCHITECTURE.md", "provider bindings", "concrete
  provider", "offline-write policy", "decompose the architecture", "refactor the architecture doc",
  "thin the architecture doc", "the architecture doc is a monolith", "split up the architecture doc",
  "shard the architecture by concern", "concern file".
---

# Design Architecture — the concrete technical layer, sharded by concern

> **Role: Design** | Write-scope: the **architecture family** — everything under
> `product-context/specs/architecture/`, plus `specs/ARCHITECTURE.md` where a legacy monolith or its
> retirement stub still exists — and nothing else. Everything this mode evicts belongs to **another
> role's** scope — it routes those via the **handoff queue** (`/handoff`), never by widening scope.
> This mode is **skill-carried**: this SKILL.md is its SSOT (no separate `process/` chapter), like
> the base coordination modes.

This family is the **concrete counterpart** to the agnostic requirement registers: Definition's
`INT-NN`/`DF-NN` stay tech-agnostic and point *into* it via their
`Binds to: architecture/<concern>.md §INT-NN` line
([`design-ia`](../../../definition/skills/design-ia/SKILL.md)). Its job is to own the *concrete
provider* — and only that, plus the contracts nothing else can hold and the design no code has
implemented yet. Left ungoverned it becomes a catch-all: schema dumps, endpoint inventories and
buried decisions that bloat every context load and rot on every migration.

**Sharded from day 0 — that is the whole point.** A single starter file defers the split to an
indeterminate future, and that split reliably arrives late, under pressure, and lossy. The partition
axis makes day-0 sharding possible: **architectural concerns are knowable up front** (every product
has a stack, data, runtime, security, operations and quality), where product areas are not. So
`scripts/scaffold-context` seeds the whole family at project birth and the files simply **grow**.
A concern file holding only its contract is not dead weight — it tells the practitioner what to
record and where.

## The family contract — what belongs, and what does not

**Belongs here (and nowhere richer):**

1. **A one-screen topology map** — the components/services and how they connect. A diagram + a
   sentence each, not a subsystem manual.
2. **Concrete provider bindings**, one `§` per `INT-NN` the integration register binds — the
   technical realisation the agnostic requirement deliberately omits (provider, version, region,
   connection topology). Keyed `## §INT-NN` so `Binds to: architecture/<concern>.md §INT-NN` resolves.
3. **Cross-cutting behavioural contracts with no richer home** — the **offline-write policy**
   (unconditional → queue / refusable → block) and **RPC idempotency** (status-gate else client
   key). Develop *consumes* these ([`develop/CLAUDE.md`](../../../develop/CLAUDE.md)); they are
   genuinely architecture-level and belong inline.
4. **Decisions by reference** — `ADR-<n>` pointers, never the decision prose.
5. **Designed-but-unshipped subsystem design** — schema/RPC/trigger design that no migration
   implements yet. Until the code SSOT exists, the **concern files are its SSOT-of-record** (a
   status-tagged per-subsystem `§` in each concern file it touches); when the code lands, retire
   each tagged block to a pointer at the migrations. (Never let a handoff be the only home of
   living design.)

**Does NOT belong — evict to the richer SSOT (reference, never mirror):**

| Content found in ARCHITECTURE.md | Real home | Owning role |
|---|---|---|
| Field / entity catalog, data-at-rest semantics | `requirements/ia/data-dictionary.md` (`FLD-`) | Definition |
| Physical schema / DDL (tables, columns, keys) **that shipped** | code **migrations** / the schema MCP (the develop-plane schema SSOT) — a pointer, not a copy | Develop |
| Integration / data-flow *requirement* detail (contract, failure modes, lifecycle) | `integration-register.md` (`INT-`) · `data-flows.md` (`DF-`) | Definition |
| Endpoint / API / route inventory | the code's OpenAPI / route source | Develop |
| A decision + its rationale ("why Postgres", "why event-driven") | `ADR-<n>` in `decisions/` | human (propose-only) |

The test for every block is **two questions**. **(1) Does a tool or register own this truth
*today*?** If yes, it is a mirror that will drift — evict it and keep at most the pointer.
**(2) If no — is it another role's *kind*?** Requirement-shaped or decision-shaped content routes
to its owning register / ADR via handoff (the destination exists; absorbing it is the owner's
small edit). But design that no code implements yet fails both: it has no richer home, so it
**stays in the concern files as the SSOT-of-record**, and the handoff filed to Develop is a *build
obligation referencing those `§`s* — never the design's only home. A handoff is a queue entry,
not a library.

## The family shape — the index over concern files

Seeded whole by `scripts/scaffold-context` at project birth, from
`templates/starter-context/specs/architecture/`:

```
specs/architecture/INDEX.md        ← the INDEX: context + topology map + the concern map
specs/architecture/<concern>.md    ← the six concerns:
                                     stack · data · runtime · security · operations · quality
specs/ARCHITECTURE.md              ← LEGACY only: an inherited monolith, or the retirement stub
                                     left where one used to be. Never created fresh.
```

### Routing — one question per file

Ask what question the fact answers. That names its file; no deliberation needed.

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
- **Layering, not duplication.** A topic may appear in several files at different altitudes (a
  provider tier in `stack`, its run cost in `operations`, its NFR row in `quality`). State each fact
  **once**, concretely, in its owning file; everywhere else references it. `quality.md` is the
  extreme case — it may only ever point.
- **A subsystem is never a file.** Content that spans concerns gets a status-tagged per-subsystem
  `§` in *each* concern file it touches (`data.md §Star evolution`, `runtime.md §Star evolution`),
  not a file of its own. This is what stops concern files from silently becoming feature files.
- **Split a concern only when it outgrows its file** (e.g. `offline` out of `runtime`) — and say so
  in the INDEX concern map.

### Anchors are stable, never positional

These files are **designed to grow**, so any positional pointer is a dangling pointer waiting for
its first insertion. Two forms, both position-independent:

- **Binding sections are keyed by integration id** — `## §INT-NN — <name>`, cited as
  `Binds to: architecture/<concern>.md §INT-NN`. `INT` ids are stable and permanent by the
  register's own rule, so the pointer survives any reordering, insertion or file growth.
- **Doctrine sections use named headings**, cited by slug (`runtime.md#idempotency`).
- **Never cite by ordinal** (`§2`, `§3a`). If you find an ordinal citation, repoint it — the
  register edits are Definition's, so file a handoff.

### Other conventions

- **H1 version convention (freeze-parsed):** every family file's H1 contains the word
  `Architecture` and ends `(vN.N)` — `# Runtime — Architecture (v0.1)`. `scripts/snapshot-slice`
  parses exactly this to pin every `.md` under `specs/architecture/` into each sprint freeze.
- **Never create mirror docs of evicted kinds** (a schema dump, an endpoint inventory, a decisions
  log). A concern file owns doctrine, contracts, bindings, and unshipped design — the moment it
  starts mirroring a richer SSOT it has gone wrong.

## Mode A — author / grow (the normal mode)

The family already exists — `scaffold-context` seeded it from
`templates/starter-context/specs/architecture/`. There is no "set it up" step and no later split to
schedule; you are always **growing files that are already the right shape**.

1. **Route the fact by the question it answers** (the table above), then apply the noun/verb
   tie-break if it spans files. Record it **once**, concretely, in its owning file.
2. **Check it belongs at all.** Anything requirement-shaped, decision-shaped, or a mirror of shipped
   schema/endpoints → **stop**: it belongs upstream. File a handoff; do not record it here. The one
   exception is **design no code implements yet** — that has no richer home, so it belongs here,
   status-tagged `designed — not built (Slice N)`.
3. **Key the section stably.** A new concrete dependency → `## §INT-NN — <name>` in `stack.md`
   (or `runtime.md` for a mutating operation's contract), so `Binds to:` resolves by id, never by
   position. A new mutating operation also needs its **offline-write class + idempotency mechanism**
   in `runtime.md` — that pair is the contract Develop consumes.
4. **Decisions → propose an ADR**, don't inline the rationale (mirror
   [`design-governance`](../design-governance/SKILL.md)'s propose-then-reference pattern).
5. **Retire on ship.** When a slice lands the code for a `designed — not built` block, replace it
   with a pointer at the migration — the file structure does not change.
6. Bump the file's H1 `(vN.N)`; stamp the provenance delta; re-run `scripts/sync-traceability` so
   every `Binds to` pointer still resolves.

## Mode B — migrate a legacy monolith *(one-time, inherited corpora only)*

**Not part of the normal lifecycle.** New projects are sharded from birth, so this mode exists only
for a corpus that predates that — an inherited `specs/ARCHITECTURE.md`, or a fork whose family was
never seeded. Run it once; afterwards the project is in Mode A forever.

Capture-then-thin, so nothing is lost across the role boundary (Design cannot write the registers or
`decisions/` — the **handoff record is the durable capture** until the owning role absorbs it).

1. **Inventory.** Walk ARCHITECTURE.md section by section; classify each block by the two-question
   test (belongs / mirror-of-shipped-SSOT / requirement-shaped / decision-shaped /
   **designed-but-unshipped** / binding-shaped residue). Present the inventory + the planned
   routing before moving anything (`grilling`-style: recommendation-paired, one pass).
2. **Route each eviction via `/handoff`**, carrying the extracted content as the payload:
   - field/entity + data-flow + integration detail → `--to definition` (lands in the
     `FLD-`/`DF-`/`INT-` registers — see the receive note in `design-ia`);
   - **shipped** physical schema / endpoint inventory → `--to develop` (lands in migrations / the
     schema SSOT / the API source — a pointer replaces the mirror);
   - decision + rationale → `--to <human>` as an ADR proposal (`decisions/` is human-gated).
   **Designed-but-unshipped subsystems are not evictions** — mark each for its concern `§`s, and
   file the `--to develop` handoff as a *build obligation referencing those `§`s*, not carrying the
   design as its only home.
3. **Distribute by concern** (the family shape above): create the starter-set
   `specs/architecture/<concern>.md` files (freeze-parsed H1) — each carrying its concern's
   doctrine, `§`-bindings, and the status-tagged unshipped-design `§`s. Then **move the index into
   the folder** as `specs/architecture/INDEX.md` (`git mv`, so history follows) — context,
   topology map, `ADR-<n>` references, the concern map, and a one-line pointer where each evicted
   block stood — **re-basing every relative link for the extra directory depth**, and leave a
   **retirement stub** at `specs/ARCHITECTURE.md` pointing to it. File the Definition handoff that
   repoints every affected `Binds to:` line to `architecture/<concern>.md §INT-NN`. *Single-file
   exception:* only if the residue (including retained unshipped design) genuinely fits a screen
   or two — state it, never default to it.
4. **Never delete before capture.** A block leaves the family only once it is in its destination
   register, a filed handoff payload, **or its concern file**.
5. **Close out.** Provenance bump; `scripts/sync-traceability` + `scripts/graph-compile --check` to
   confirm `Binds to` pointers and register FKs still resolve; report what was routed where.

## Rules

- **Write only the architecture family** (`specs/architecture/**`, plus a legacy
  `specs/ARCHITECTURE.md` where one survives). Every eviction crosses a role boundary → `/handoff`,
  never a scope widening, never a silent switch mid-task.
- **Sharded from day 0; grown, never split.** The family is seeded whole at project birth. There is
  no "when do we split it?" question, because the split never happens — a deferred split arrives
  late, under pressure, and lossy. Concerns make this possible: they are knowable up front, where
  product areas are not.
- **Reference the richer SSOT *that exists*; never mirror it.** Shipped schema lives in
  migrations/the schema MCP and the data-dictionary; endpoints in code; decisions in ADRs. The
  family points, it does not copy.
- **A handoff is a queue entry, never a home.** Living design (unshipped subsystems) lives in
  status-tagged concern-file `§`s; the handoff to Develop references those `§`s as a build
  obligation. Content whose only remaining home is a handoff body or a git blob was lost, not
  decomposed.
- **The requirement is agnostic; the binding is not.** This family owns only the concrete side of
  the `INT-NN` seam — keep the agnostic requirement in the register.
- **A thin *index* is the goal.** The index shrinks to context + topology + the concern map; the
  family as a whole may hold more than the monolith did — distributed context is the point.
- **Capture-then-thin.** No content is removed until its destination register row, handoff payload,
  or concern file exists — the durable record, not a line in chat.
- **Anchors never encode position.** Bindings key on `§INT-NN`; doctrine keys on a named slug. These
  files grow, so an ordinal citation is a dangling pointer with a delay fuse.
- Versioned into the sprint freeze: `snapshot-slice` pins **every `.md` under
  `specs/architecture/`** via the H1 `(vN.N)` convention, falling back to `specs/ARCHITECTURE.md`
  only for a legacy unsharded corpus — a retirement stub carries no version and is never pinned.
  Bump the file's `(vN.N)` on any binding change.
- **Partition by concern, never as mirrors and never by feature.** No sibling schema/endpoint/
  decision docs — those kinds evict. No per-subsystem files — a subsystem spans concerns and gets a
  status-tagged `§` in each.
