<!-- artifact: specs/architecture/INDEX.md | mode: design-architecture | updated: <DATE> | evidence: requirements/ia/integration-register.md, requirements/ia/data-flows.md -->

# Architecture — the product's concrete technical layer (v0.1)

> **The index over the concern family.** This file holds context, the topology map, and the concern
> map — nothing else. Every engineering fact lives in the concern file that owns it, from day 0.
> Owned by the Design harness's **`design-architecture`** mode.

## Where a fact goes — the routing question

Ask what question the fact answers. That names its file; no deliberation needed.

| File | Answers | Owns |
|---|---|---|
| [`stack.md`](stack.md) | *What are we using?* | chosen stack, concrete provider bindings (one `§INT-NN` each), platform capabilities |
| [`data.md`](data.md) | *What's true of data at rest?* | data-model doctrine, structural invariants, lifecycle; designed-but-unshipped schema |
| [`runtime.md`](runtime.md) | *What happens when it runs?* | concurrency & correctness contracts, operation mechanisms, offline-write policy |
| [`security.md`](security.md) | *Who can do what, and why is that safe?* | posture, access-control doctrine, secrets handling |
| [`operations.md`](operations.md) | *How do we run and pay for it?* | deploy, environments, backups, scheduling infra, run cost |
| [`quality.md`](quality.md) | *How do we know it's good enough?* | the NFR realisation matrix — **pointers only, never prose** |

**Tie-break when a fact spans files:** *the artefact goes where its noun lives; the behaviour goes
where its verb lives.* A table → `data`; the function that writes it → `runtime`; the grant that
protects it → `security`.

**Layering, not duplication.** A topic may legitimately appear in several files at different
altitudes (a provider tier in `stack`, its run cost in `operations`, its NFR row in `quality`).
State each fact **once**, concretely, in its owning file; everywhere else references it.

## Conventions (all family files)

- **Anchors are stable, never positional.** A binding section is keyed by its integration id —
  `## §INT-NN — <name>` — and cited as `architecture/<concern>.md §INT-NN`. Doctrine sections use
  named headings cited by slug (`runtime.md#idempotency`). **Never cite by ordinal** (`§2`, `§3a`):
  these files are designed to grow, and any insertion would break a positional pointer.
- **H1 version convention (freeze-parsed):** every family file's H1 contains `Architecture` and ends
  `(vN.N)`. `scripts/snapshot-slice` parses exactly this to pin the family into each sprint freeze.
  Bump the file's version on any binding change.
- **Reference the richer SSOT *that exists*; never mirror it** — see the eviction table below.
- **Designed-but-unshipped design stays here, status-tagged** (`designed — not built (Slice N)`), in
  each concern file it touches. It is the SSOT-of-record until the code lands; then the tagged block
  retires to a pointer at the migrations. A handoff is a queue entry, never a home.

## Does NOT belong in this family → its real home

| Content | Real home | Owning role |
|---|---|---|
| Field / entity catalog, data-at-rest semantics | `requirements/ia/data-dictionary.md` (`FLD-`) | Definition |
| Physical schema / DDL **that shipped** | code **migrations** / the schema MCP — point, don't copy | Develop |
| Integration / data-flow *requirement* detail | `integration-register.md` (`INT-`) · `data-flows.md` (`DF-`) | Definition |
| Endpoint / API / route inventory | the code's OpenAPI / route source | Develop |
| A decision + its rationale | an `ADR-<n>` in `decisions/` — point to it, never inline the argument | human (propose-only) |

Before adding anything, ask: **does a tool or register already own this truth *today*?** If yes it
is a mirror that will drift — evict it and keep the pointer. If nothing owns it yet (design with no
code behind it), it belongs here, status-tagged.

## 1 · Context

<!-- A short paragraph: what this product is, and the constraints the architecture answers to. -->

## 2 · Topology map

<!-- One screen: the components/services and how they connect. A diagram + a sentence each.
     Not a subsystem manual — the detail lives in the concern files. -->
