---
name: design-architecture
description: >
  Owns product-context/specs/ARCHITECTURE.md — the product's concrete technical layer — and keeps
  it THIN. Two modes. Author/maintain: record the concrete provider bindings the integration
  register points at, the cross-cutting behavioural contracts with no richer home (offline-write
  policy, RPC idempotency), a one-screen topology map, and decisions by ADR reference — nothing a
  richer SSOT already owns. Decompose: distribute a monolithic ARCHITECTURE.md into the area
  family — evict mirrors to their existing richer SSOTs via the handoff queue (shipped schema →
  data-dictionary + code migrations; integration/data-flow detail → INT/DF registers; decisions →
  ADRs), keep designed-but-unshipped subsystem design in its area shard (the shard is the SSOT
  until the code lands — a handoff is a build obligation, never the design's only home), and shard
  the residue by area — ARCHITECTURE.md becomes the index over per-area binding files under
  specs/architecture/. Triggers
  on: "system architecture", "architecture doc", "ARCHITECTURE.md", "provider bindings", "concrete
  provider", "offline-write policy", "decompose the architecture", "refactor the architecture doc",
  "thin the architecture doc", "the architecture doc is a monolith", "split up the architecture doc",
  "shard the architecture by area", "area binding file".
---

# Design Architecture — the thin concrete layer + its decomposition

> **Role: Design** | Write-scope: the **architecture family** — `product-context/specs/ARCHITECTURE.md`
> plus `product-context/specs/architecture/<area>.md` once sharded — and nothing else. Everything this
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
   implements yet. Until the code SSOT exists, the **area shard is its SSOT-of-record**; when the
   code lands, retire the section to a pointer at the migrations. (Never let a handoff be the only
   home of living design.)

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
**stays in its area shard as the SSOT-of-record**, and the handoff filed to Develop is a *build
obligation referencing the shard* — never the design's only home. A handoff is a queue entry,
not a library.

## The family shape — the index over area shards

**One thin file is the day-0 *authoring* default** (Mode A): while a young product's bindings fit
**a screen or two**, keep everything in `specs/ARCHITECTURE.md`. But **decompose (Mode B) targets
the family shape** — distributing engineering context across per-area files *is* the point of the
pass; shrinking the monolith in place is not a decomposition. After a decompose, a single file is
the *exception*, taken only when the residue (including retained unshipped design) genuinely still
fits a screen or two — and stated, never defaulted to. The family mirrors the `SPEC-<area>-<n>`
grammar:

```
specs/ARCHITECTURE.md            ← the INDEX: topology map + the global contracts
                                   (offline-write, idempotency) + a section map of areas
specs/architecture/<area>.md     ← per-area binding files: that area's §-bindings, contracts,
                                   and any retained designed-but-unshipped subsystem design
```

- **`Binds to:` forms** — unsharded: `ARCHITECTURE.md §N`; sharded: `architecture/<area>.md §N`.
  Shard = update every affected `Binds to:` pointer in the same pass (file a Definition handoff for
  the register edits); a pointer must never dangle.
- **H1 version convention (freeze-parsed):** every family file's H1 contains the word
  `Architecture` and ends `(vN.N)` — e.g. `# Architecture — <product> (v1.2)`,
  `# <Area> — Architecture bindings (v0.3)`. `scripts/snapshot-slice` parses exactly this to pin
  the family into each sprint freeze.
- **The closure payoff:** a story's sprint slice touches only the area files its `INT-NN`s bind
  into — the context load scales with the slice, not the product.
- Never shard by *kind* into sibling architecture docs (a schema doc, an endpoints doc) — those
  kinds were evicted to richer SSOTs above; kind-sharding just rebuilds the monolith in pieces.

## Mode A — author / maintain (keep it thin from day 0)

1. **Start from the scaffold** `templates/starter-context/specs/ARCHITECTURE.md` (the same thin
   template `scripts/scaffold-context` seeds for new projects — one source, no drift). If the file
   exists, edit in place.
2. **Add only binding-shaped content.** A new concrete dependency → a `§` section keyed to its
   `INT-NN` — in `ARCHITECTURE.md`, or **in its area's binding file once sharded**; a new mutating
   operation → its offline-write class + idempotency guard (always the index file — global). Anything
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
   **Designed-but-unshipped subsystems are not evictions** — mark each for its area shard, and file
   the `--to develop` handoff as a *build obligation referencing the shard `§`*, not carrying the
   design as its only home.
3. **Distribute by area** (the family shape above): create `specs/architecture/<area>.md`
   (freeze-parsed H1) carrying that area's `§`-bindings, contracts, and retained unshipped design;
   leave `ARCHITECTURE.md` as the **index** — topology map, the *global* contracts (offline-write,
   idempotency), `ADR-<n>` references, and the area map, with a one-line pointer where each evicted
   block stood. File the Definition handoff that repoints every affected `Binds to:` line to
   `architecture/<area>.md §N`. *Single-file exception:* only if the residue (including retained
   unshipped design) genuinely fits a screen or two — state it, never default to it.
4. **Never delete before capture.** A block leaves the family only once it is in its destination
   register, a filed handoff payload, **or its area shard**.
5. **Close out.** Provenance bump; `scripts/sync-traceability` + `scripts/graph-compile --check` to
   confirm `Binds to` pointers and register FKs still resolve; report what was routed where.

## Rules

- **Write only the architecture family** (`specs/ARCHITECTURE.md` + `specs/architecture/<area>.md`).
  Every eviction crosses a role boundary → `/handoff`, never a scope widening, never a silent
  switch mid-task.
- **Reference the richer SSOT *that exists*; never mirror it.** Shipped schema lives in
  migrations/the schema MCP and the data-dictionary; endpoints in code; decisions in ADRs. The
  family points, it does not copy.
- **A handoff is a queue entry, never a home.** Living design (unshipped subsystems) lives in an
  area shard; the handoff to Develop references the shard as a build obligation. Content whose only
  remaining home is a handoff body or a git blob was lost, not decomposed.
- **The requirement is agnostic; the binding is not.** This family owns only the concrete side of
  the `INT-NN` seam — keep the agnostic requirement in the register.
- **A thin *index* is the goal.** `ARCHITECTURE.md` shrinks to topology + global contracts + the
  area map; the family as a whole may hold more than the monolith did — distributed context is the
  point, and the closure loads only the shards a slice touches.
- **Capture-then-thin.** No content is removed until its destination register row, handoff payload,
  or area shard exists — the durable record, not a line in chat.
- Versioned into the sprint freeze: `snapshot-slice` pins the whole family — `specs/ARCHITECTURE.md`
  plus every `specs/architecture/<area>.md` — via the H1 `(vN.N)` convention. Keep `§` anchors stable
  so slice `Binds to` references don't dangle; bump the file's `(vN.N)` on any binding change.
- **Shard by area, never by kind.** Decompose distributes into the index + per-area binding files;
  the single thin file is the day-0 authoring default, not the decompose outcome. No sibling
  schema/endpoint/decision docs — those kinds evict.
