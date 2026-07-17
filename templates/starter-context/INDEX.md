# Product context — map

The knowledge base for your product: the traceable chain **research → requirements →
specs → design**. Each role harness writes only into its own slice (see the workspace
README). This file is the map — the base house rules say to read it first.

## Where things live

| Area | Path | Owned by role | Contents |
|---|---|---|---|
| Inbox | `inbox/` | Discovery (intake) | quick-capture intake buffer; Discovery triages it into research |
| Research | `research/` | Discovery | **generative** research — studies, personas, empathy maps |
| Requirements | `requirements/` | Definition | journeys, service blueprints, process flows, stories, IA |
| Specs | `specs/` | Design | product/system specifications |
| Design | `design/` | Design | interaction · visual · content · accessibility · research · governance · wireframes · prototype · foundation-library · figma |
| Decisions | `decisions/` | shared-write | `ADR-<n>` architecture/design decision records (proposed by any role) |

> **Two `research/` folders, on purpose.** `research/` (above) holds **generative**
> research — the pre-design inputs Discovery produces. `design/research/` holds
> **evaluative** research — the Design role's usability instruments and findings.
> Different phase, different owner; not a duplicate.

## Current artifacts

None yet — this is a fresh product context. As the roles produce artifacts, list the
load-bearing ones here (the PRD, the architecture spec, registers and indexes, ADRs)
so every session starts oriented.

<!-- graph:begin -->
<!-- graph:end -->

## Conventions

- Every artifact carries provenance: what upstream input it derives from.
- New artifacts are created by the role skills into the folders above, inside that
  role's write-scope.
- The codebase lives in the sibling `product-codebase/` repo; specs here are its
  source of truth.
- UI truth lives in the design tool (e.g. Figma), token values live in code — this
  repo *references* those SSOTs, it never mirrors them.
