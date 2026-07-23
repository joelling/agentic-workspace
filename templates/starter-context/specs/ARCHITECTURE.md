<!-- artifact: specs/ARCHITECTURE.md | mode: design-architecture | updated: <DATE> | evidence: requirements/ia/integration-register.md, requirements/ia/data-flows.md -->

# Architecture — the product's concrete technical layer (v0.1)

> **Keep this file THIN.** It is the *concrete* counterpart to the agnostic `INT-NN`/`DF-NN`
> registers: they stay tech-agnostic and point *into here* via `Binds to: ARCHITECTURE.md §`.
> Owned by the Design harness's **`design-architecture`** mode. Before adding anything, ask
> **"does a tool or register already own this truth?"** — if yes, it is a mirror that will drift.
>
> **H1 version convention:** the H1 above ends `(vN.N)` — `scripts/snapshot-slice` parses it to pin
> this file (and, once sharded, each `specs/architecture/<area>.md`) into every sprint freeze. Bump
> it on any binding change.
>
> **When the residue outgrows a screen or two, shard by area — never by kind:** this file becomes
> the index (topology + global contracts + area map) over per-area binding files
> `specs/architecture/<area>.md` (H1: `# <Area> — Architecture bindings (vN.N)`), and `Binds to:`
> pointers become `architecture/<area>.md §N`. Run the `design-architecture` mode to shard.
>
> **Does NOT belong here → its real home:**
> - Field/entity catalog, data-at-rest → `requirements/ia/data-dictionary.md` (`FLD-`, Definition)
> - Physical schema / DDL → code **migrations** / the schema MCP (the develop-plane schema SSOT) — point, don't copy
> - Integration / data-flow *requirement* detail → `integration-register.md` (`INT-`) · `data-flows.md` (`DF-`)
> - Endpoint / API / route inventory → the code's OpenAPI / route source
> - A decision + its rationale → an `ADR-<n>` in `decisions/` (point to it; don't inline the argument)
>
> A giant ARCHITECTURE.md is an anti-pattern; if this file has sprawled, run `design-architecture`'s
> **decompose** mode to route the strays out.

## 1 · Topology map

<!-- One screen: the components/services and how they connect. A diagram + a sentence each. -->

## 2 · Provider bindings

<!--
One `§` per INT-NN the integration register binds. Owns ONLY the concrete realisation the agnostic
requirement omits — provider, version, region, connection topology. Keyed so `Binds to:
ARCHITECTURE.md §N` resolves.

### §1 — INT-01 <agnostic name>
- **Provider:** <concrete service + version>
- **Topology / region / connection:** <…>
- **Notes:** <only what the register cannot hold>
-->

## 3 · Cross-cutting contracts (no richer home)

### Offline-write policy
<!-- Per mutating operation: unconditional → queue / refusable → block. Develop consumes this. -->

### RPC idempotency
<!-- Natural status-gate where the state machine allows, else a client-supplied idempotency key. -->

## 4 · Decisions (by reference)

<!-- ADR-<n> pointers only — never the rationale prose. The decision lives in decisions/ADR-<n>.md. -->
