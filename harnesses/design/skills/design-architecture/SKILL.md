---
name: design-architecture
description: >
  Owns product-context/specs/ARCHITECTURE.md — the product's concrete technical layer — and keeps
  it THIN. Two modes. Author/maintain: record the concrete provider bindings the integration
  register points at, the cross-cutting behavioural contracts with no richer home (offline-write
  policy, RPC idempotency), a one-screen topology map, and decisions by ADR reference — nothing a
  richer SSOT already owns. Decompose: refactor a monolithic ARCHITECTURE.md by inventorying each
  block and routing evicted content to its real home via the handoff queue (schema → data-dictionary
  + code migrations; integration/data-flow detail → INT/DF registers; decisions → ADRs). Triggers
  on: "system architecture", "architecture doc", "ARCHITECTURE.md", "provider bindings", "concrete
  provider", "offline-write policy", "decompose the architecture", "refactor the architecture doc",
  "thin the architecture doc", "the architecture doc is a monolith", "split up the architecture doc".
---

# Design Architecture — the thin concrete layer + its decomposition

> **Role: Design** | Write-scope: `product-context/specs/ARCHITECTURE.md` only. Everything this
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

**Does NOT belong — evict to the richer SSOT (reference, never mirror):**

| Content found in ARCHITECTURE.md | Real home | Owning role |
|---|---|---|
| Field / entity catalog, data-at-rest semantics | `requirements/ia/data-dictionary.md` (`FLD-`) | Definition |
| Physical schema / DDL (tables, columns, keys) | code **migrations** / the schema MCP (the develop-plane schema SSOT) — a pointer, not a copy | Develop |
| Integration / data-flow *requirement* detail (contract, failure modes, lifecycle) | `integration-register.md` (`INT-`) · `data-flows.md` (`DF-`) | Definition |
| Endpoint / API / route inventory | the code's OpenAPI / route source | Develop |
| A decision + its rationale ("why Postgres", "why event-driven") | `ADR-<n>` in `decisions/` | human (propose-only) |

The test for every block: **does a tool or register already own this truth?** If yes, it is a
mirror that will drift — evict it and keep at most the pointer. Only intent, the concrete binding,
and the cross-cutting contracts stay.

## Mode A — author / maintain (keep it thin from day 0)

1. **Start from the scaffold** `templates/starter-context/specs/ARCHITECTURE.md` (the same thin
   template `scripts/scaffold-context` seeds for new projects — one source, no drift). If the file
   exists, edit in place.
2. **Add only binding-shaped content.** A new concrete dependency → a `§` section keyed to its
   `INT-NN`; a new mutating operation → its offline-write class + idempotency guard. Anything
   requirement-shaped or schema-shaped → **stop**: it belongs upstream (file a handoff) — do not
   record it here.
3. **Decisions → propose an ADR**, don't inline the rationale (mirror
   [`design-governance`](../design-governance/SKILL.md)'s propose-then-reference pattern).
4. Stamp/refresh the provenance header; re-run `scripts/sync-traceability` so every `INT-NN`
   `Binds to` pointer still resolves to a live `§`.

## Mode B — decompose an existing monolith

Capture-then-thin, so nothing is lost across the role boundary (Design cannot write the registers or
`decisions/` — the **handoff record is the durable capture** until the owning role absorbs it).

1. **Inventory.** Walk ARCHITECTURE.md section by section; classify each block against the table
   above (belongs / schema / INT-DF / endpoints / decision). Present the inventory + the planned
   routing before moving anything (`grilling`-style: recommendation-paired, one pass).
2. **Route each eviction via `/handoff`**, carrying the extracted content as the payload:
   - field/entity + data-flow + integration detail → `--to definition` (lands in the
     `FLD-`/`DF-`/`INT-` registers — see the receive note in `design-ia`);
   - physical schema / endpoint inventory → `--to develop` (lands in migrations / the schema SSOT /
     the API source — a pointer replaces the mirror);
   - decision + rationale → `--to <human>` as an ADR proposal (`decisions/` is human-gated).
3. **Thin the file** to: the topology map, the `§` provider bindings (keyed to `INT-NN`), the
   offline-write + idempotency contracts, and `ADR-<n>` references. Replace each evicted block with
   at most a one-line pointer to its new home.
4. **Never delete before capture.** A block leaves ARCHITECTURE.md only once it is either already in
   its destination register or written into a filed handoff payload.
5. **Close out.** Provenance bump; `scripts/sync-traceability` + `scripts/graph-compile --check` to
   confirm `Binds to` pointers and register FKs still resolve; report what was routed where.

## Rules

- **Write only `specs/ARCHITECTURE.md`.** Every eviction crosses a role boundary → `/handoff`, never
  a scope widening, never a silent switch mid-task.
- **Reference the richer SSOT; never mirror it.** Schema lives in migrations/the schema MCP and the
  data-dictionary; endpoints in code; decisions in ADRs. ARCHITECTURE.md points, it does not copy.
- **The requirement is agnostic; the binding is not.** This file owns only the concrete side of the
  `INT-NN` seam — keep the agnostic requirement in the register.
- **A thin diff is the goal.** If a decompose pass grows ARCHITECTURE.md, it went the wrong way.
- **Capture-then-thin.** No content is removed until its handoff payload (or destination register
  row) exists — the durable record, not a line in chat.
- Versioned into the sprint freeze (`snapshot-slice` records `specs/ARCHITECTURE.md`): keep `§`
  anchors stable so slice `Binds to` references don't dangle.
