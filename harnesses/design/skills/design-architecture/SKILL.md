---
name: design-architecture
description: >
  Owns product-context/specs/ARCHITECTURE.md — the product's concrete technical layer — and keeps
  it THIN. Two modes. Author/maintain: record the concrete provider bindings the integration
  register points at, the cross-cutting behavioural contracts with no richer home (offline-write
  policy, RPC idempotency), a one-screen topology map, and decisions by ADR reference — nothing a
  richer SSOT already owns. Decompose: distribute a monolithic ARCHITECTURE.md into the concern
  family — evict mirrors to their existing richer SSOTs via the handoff queue (shipped schema →
  data-dictionary + code migrations; integration/data-flow detail → INT/DF registers; decisions →
  ADRs), keep designed-but-unshipped subsystem design in the concern files (status-tagged §s are
  the SSOT until the code lands — a handoff is a build obligation, never the design's only home),
  and distribute the residue by concern — the index moves into specs/architecture/INDEX.md over its
  per-concern files (stack, data, runtime, security, operations, quality), leaving a retirement stub
  at the old path. Triggers
  on: "system architecture", "architecture doc", "ARCHITECTURE.md", "provider bindings", "concrete
  provider", "offline-write policy", "decompose the architecture", "refactor the architecture doc",
  "thin the architecture doc", "the architecture doc is a monolith", "split up the architecture doc",
  "shard the architecture by concern", "concern file".
---

# Design Architecture — the thin concrete layer + its decomposition

> **Role: Design** | Write-scope: the **architecture family** — `product-context/specs/ARCHITECTURE.md`
> (day-0 file, later its retirement stub) plus everything under
> `product-context/specs/architecture/` once sharded — and nothing else. Everything this
> mode evicts belongs to **another role's** scope — it routes those via the **handoff queue**
> (`/handoff`), never by widening scope. This mode is **skill-carried**: this SKILL.md is its SSOT
> (no separate `process/` chapter), like the base coordination modes.

`ARCHITECTURE.md` is the **concrete counterpart** to the agnostic requirement registers: Definition's
`INT-NN`/`DF-NN` stay tech-agnostic and point *into* this file via their `Binds to: ARCHITECTURE.md §`
line ([`design-ia`](../../../definition/skills/design-ia/SKILL.md)). Its job is to own the *concrete
provider* — and **only** that, plus the few contracts nothing else can hold. Left ungoverned it
becomes a catch-all: schema dumps, endpoint inventories, and buried decisions that bloat every
context load and rot on every migration. This mode is the governance that keeps it thin, and the
refactor that thins one that already sprawled.

## The thin-file contract — what belongs, and what does not

**Belongs here (and nowhere richer):**

1. **A one-screen topology map** — the components/services and how they connect. A diagram + a
   sentence each, not a subsystem manual.
2. **Concrete provider bindings**, one `§` per `INT-NN` the integration register binds — the
   technical realisation the agnostic requirement deliberately omits (provider, version, region,
   connection topology). Keyed so `Binds to: ARCHITECTURE.md §N` resolves.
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

**One thin file is the day-0 *authoring* default** (Mode A): while a young product's bindings fit
**a screen or two**, keep everything in `specs/ARCHITECTURE.md`. But **decompose (Mode B) targets
the family shape** — distributing engineering context across per-concern files *is* the point of
the pass; shrinking the monolith in place is not a decomposition. After a decompose, a single file
is the *exception*, taken only when the residue (including retained unshipped design) genuinely
still fits a screen or two — and stated, never defaulted to. The partition axis is the
**architectural concern** (arc42-style viewpoints), never the product feature:

```
specs/architecture/INDEX.md        ← the INDEX: context + topology map + the concern map
specs/architecture/<concern>.md    ← per-concern files. Canonical starter set:
                                     stack · data · runtime · security · operations · quality
specs/ARCHITECTURE.md              ← day-0 single file (Mode A); after a decompose, a RETIREMENT
                                     STUB redirecting to INDEX.md — kept, never deleted
```

- **The index moves into the folder at decompose time.** Day 0 the family is one file at
  `specs/ARCHITECTURE.md` (no folder is worth making for a single file). The decompose pass creates
  `specs/architecture/`, moves the index in as `INDEX.md`, and **leaves a retirement stub** at the
  old path — never a deletion. The stub is load-bearing: existing `Binds to: ARCHITECTURE.md §N`
  lines, spec citations and **frozen `SPRINT-N` manifests** all name that path, and a frozen
  manifest is a historical record that must never be rewritten. Retire, don't delete.

- **The starter set:** `stack` (chosen stack + concrete provider bindings), `data` (data-model
  doctrine + unshipped DDL), `runtime` (concurrency/correctness contracts, RPC mechanisms,
  offline-write policy + outbox), `security` (posture, RLS/grant doctrine), `operations` (deploy,
  backups, scheduling infra, cost), `quality` (NFR realisation matrix). Split a concern out
  (e.g. `offline` from `runtime`) only when it outgrows its file.
- **Unshipped design distributes by concern too:** each subsystem gets a status-tagged
  per-subsystem `§` in every concern file it touches (`data.md §Star evolution`,
  `runtime.md §Star evolution`), tagged `designed — not built (Slice N)`; when the code ships,
  each tagged block retires to a pointer and the file structure does not change.
- **`Binds to:` forms** — day-0: `ARCHITECTURE.md §N`; sharded: `architecture/<concern>.md §N`.
  Shard = update every affected `Binds to:` pointer in the same pass (file a Definition handoff for
  the register edits); a pointer must never dangle.
- **H1 version convention (freeze-parsed):** every family file's H1 contains the word
  `Architecture` and ends `(vN.N)` — e.g. `# Lumo — Architecture (v0.5)`,
  `# Runtime — Architecture (v0.1)`. `scripts/snapshot-slice` parses exactly this to pin
  the family into each sprint freeze.
- **Never create mirror docs of evicted kinds** (a schema dump, an endpoint inventory, a decisions
  log). A concern file owns doctrine, contracts, bindings, and unshipped design — the moment it
  starts mirroring a richer SSOT it has gone wrong.

## Mode A — author / maintain (keep it thin from day 0)

1. **Start from the scaffold** `templates/starter-context/specs/ARCHITECTURE.md` (the same thin
   template `scripts/scaffold-context` seeds for new projects — one source, no drift). If the file
   exists, edit in place.
2. **Add only binding-shaped content.** A new concrete dependency → a `§` section keyed to its
   `INT-NN` — in `ARCHITECTURE.md`, or **in its concern file once sharded** (a new provider →
   `stack.md`; a new mutating operation → its offline-write class + idempotency guard in
   `runtime.md`'s policy table). Anything
   requirement-shaped or schema-shaped → **stop**: it belongs upstream (file a handoff) — do not
   record it here.
3. **Decisions → propose an ADR**, don't inline the rationale (mirror
   [`design-governance`](../design-governance/SKILL.md)'s propose-then-reference pattern).
4. Stamp/refresh the provenance header; re-run `scripts/sync-traceability` so every `INT-NN`
   `Binds to` pointer still resolves to a live `§`.

## Mode B — decompose an existing monolith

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
   repoints every affected `Binds to:` line to `architecture/<concern>.md §N`. *Single-file
   exception:* only if the residue (including retained unshipped design) genuinely fits a screen
   or two — state it, never default to it.
4. **Never delete before capture.** A block leaves the family only once it is in its destination
   register, a filed handoff payload, **or its concern file**.
5. **Close out.** Provenance bump; `scripts/sync-traceability` + `scripts/graph-compile --check` to
   confirm `Binds to` pointers and register FKs still resolve; report what was routed where.

## Rules

- **Write only the architecture family** (`specs/ARCHITECTURE.md` + `specs/architecture/<concern>.md`).
  Every eviction crosses a role boundary → `/handoff`, never a scope widening, never a silent
  switch mid-task.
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
  or area shard exists — the durable record, not a line in chat.
- Versioned into the sprint freeze: `snapshot-slice` pins **every `.md` under
  `specs/architecture/`** (index + concern files) via the H1 `(vN.N)` convention, falling back to
  `specs/ARCHITECTURE.md` only in the day-0 layout — a retirement stub carries no version and is
  never pinned. Keep `§` anchors stable so slice `Binds to` references don't dangle; bump the
  file's `(vN.N)` on any binding change.
- **Shard by concern, never as mirrors.** Decompose distributes into the index + per-concern files
  (stack/data/runtime/security/operations/quality); the single thin file is the day-0 authoring
  default, not the decompose outcome. No mirror docs of evicted kinds — shipped schema, endpoint
  inventories, and decision prose still evict.
