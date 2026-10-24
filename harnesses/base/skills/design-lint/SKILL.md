---
name: design-lint
description: >
  Health check of the product context. Runs the sync scripts and the graph check, then reads for
  broken research → requirement → spec → code links, orphaned business rules, uncovered states,
  over-claimed personas and principle drift, and reports findings by severity without fixing
  anything. Use before specs, a Figma session or a build. Triggers on: "health check", "what's out
  of sync", "are we ready to build", "validate traceability". Not for failing builds or code bugs.
---

# Design Lint — health check across the product context

## What this mode does

Design lint reads the product context and reports on its health. It classifies each finding
by severity and offers a fix for it. It never edits an artefact on its own. That is what
**advisory** means here: lint reports, and the human decides what to change.

Persisting a report is optional. Where you do persist one, it lands only inside the active
role's write-scope. Otherwise the findings are presented in chat.

Three modes divide this work between them. Leave each other mode's checks to it rather than
repeating them here.

| Mode | Covers |
|---|---|
| `design-lint` | cross-role semantic health of the product context |
| `figma-audit` | mechanical checks inside Figma |
| `design-validation` | usability heuristics |

## Dependency check

Lint has no hard upstream dependency. Lint is itself the upstream check, and it reads
whatever exists. The more of the product context that exists, the richer the run.

Everything in the table below is a **soft input**, meaning a file lint reads when it is
present and skips when it is not. Paths sit under `product-context/` unless stated
otherwise.

| Path | What lint checks with it |
|---|---|
| `research/user-models/personas/` | confidence-tier checks |
| `research/studies/` | study hygiene: objective and outcome, staleness, registry |
| `research/elicitation/` | register hygiene: stalled candidates, ownerless questions, promotion links |
| `inbox/` | captures waiting for Discovery's triage |
| `requirements/process-flows/business-rules-register.md` | BR orphan checks |
| `design/interaction/state-inventory.md` | state-coverage checks |
| `design/accessibility/` | accessibility propagation checks |
| `design/research/research-findings.md` | research propagation checks |
| `design/governance/design-principles.md` | principle-violation checks |
| `specs/` | spec (canvas-brief) coverage, plus traceability to requirements |
| `specs/architecture/` | architecture-family sprawl and positional-anchor checks |
| `specs/` and `design/` | colour literals (hex, `rgb()`, `hsl()`) written into markdown, via `scripts/sync-spec-conformance` |
| `product-codebase/src` (`.css`, `.ts`, `.tsx`) | code material conformance, via `scripts/sync-token-conformance` |

## Workflow

### Step 0 — structural scripts

Run the workspace sync scripts and collect their issues:

```bash
scripts/sync-status          # artefacts missing a provenance header, or older than their evidence
scripts/sync-traceability    # specs citing no requirement; requirements citing no research (loose text match)
scripts/sync-spec-conformance   # material: colour literals (hex, rgb[a], hsl[a]) in specs/ and design/
scripts/sync-token-conformance  # material: hex colours in CSS outside var() fallbacks; Tailwind
                                #   arbitrary values in .ts/.tsx (under product-codebase/src)
scripts/graph-compile --check  # typed-graph health: dangling targets, FK/wikilink drift,
                               # unknown tokens, retired-still-cited (see GRAPH-SCHEMA.md)
```

Fold the findings from `graph-compile --check` into the report. Its `error`-severity findings
cover reference integrity inside `requirements/` and `specs/`. Classify those as 🔴 or 🟡,
the same way you classify any other finding. Classify its advisories as 🟢. This stays
advisory here: lint reports, and it never fails the session.

#### Material conformance across both planes

**Material conformance** asks whether a value is written out literally instead of being
named. It applies to both planes: the markdown in `product-context/` and the code in
`product-codebase`.

Fold the two conformance canaries into the report by severity. A **canary** here is a check
that needs no build tooling, so it works before the blocking gate is installed, and it
reports rather than blocking. `sync-spec-conformance` finds a colour value transcribed into a spec.
`sync-token-conformance` finds a value hardcoded in code. Either finding is 🟡, or 🔴 once
build has started.

Also report whether the code-side blocking gate exists and when it last passed. The
**blocking gate** is `lint:design`, a script that lives in the UI codebase and fails the
build; check `product-codebase` for it. Report on that gate; do not reimplement it here.
Three responsibilities stay separate:

| Concern | Owner |
|---|---|
| reporting material conformance across both planes | `design-lint` |
| the checks themselves | `design-conformance` |
| the fix | the role that produces that plane |

This check and the chain-integrity check in Step 1 belong to the same lint family. They
differ in check-kind, which is the kind of thing a check inspects. Chain integrity inspects
the links between artefacts. Material conformance inspects the values inside them.

### Step 1 — semantic checks (LLM)

Read the relevant files and evaluate each of the following.

#### Persona confidence against evidence

Check each persona's confidence tier against the evidence it cites. A **confidence tier** is
the persona's own claim about how well evidenced it is. A persona claiming
`evidence-grounded` must cite at least one concluded study, meaning a
`research/studies/STU-NNN_*/study-outcome.md`. A persona citing only an objective caps at
`evidence-thin`. Flag any tier higher than the evidence supports.

#### Study hygiene

Check each study folder under `research/studies/STU-NNN_*/` against these conditions.

| Condition | Severity |
|---|---|
| `study-objective.md` is missing | 🔴 |
| `status: concluded` with no `study-outcome.md` | 🔴 |
| `status: active` past `expected_end_date` | 🟡 |
| `pending_elicitation:` is non-empty | 🟢 |

Also validate the rows in `_registry.md`, along with the `continues:` and `series:` pointers.

#### Elicitation register hygiene

Check `research/elicitation/requirement-candidates.md` and `open-questions.md`.

| Condition | Severity |
|---|---|
| An `OQ` with no owner (an explicit "unassigned — needs assigning" counts as an owner) | 🔴 |
| A candidate `promoted` with an empty `Promoted to` | 🔴 |
| A candidate still `raised` after two or more sessions in its track | 🟡 |
| An `OQ` marked `answered` with neither a handoff nor "constrains nobody" recorded under its session in `_register.md` | 🟡 |

#### Inbox

Report captures waiting in `inbox/` as 🟢: Discovery's triage has not reached them yet.

#### Business-rule orphans

Every `BR-NN` in the register should be cited by at least one spec. Flag each one that no
spec cites. This is 🟡, or 🔴 once build has started.

#### Interaction-state coverage

Every state in `state-inventory.md` should be referenced by at least one spec.

#### Accessibility coverage

Every ARIA pattern and every keyboard pattern should be referenced by the accessibility
section of at least one spec.

#### Research propagation

Check that each research finding that challenged a persona or a story has landed. Design files
those as `action` handoffs citing the finding (`scripts/handoff list --from design --all`). Each
should be closed, or its persona or story should show a version bump dated after the finding.

#### Principle drift

Spot-check three to five recent specs against the established principles. Flag anything that
looks like a violation.

#### Chain integrity

Every spec should cite at least one requirement, and every requirement should cite at least
one research note. Flag any link that is ungrounded. This is the workspace's core
traceability rule.

#### Architecture-family sprawl

Scan `specs/architecture/**`, which is the `INDEX.md` together with its concern files.
**Sprawl** is content sitting in those files when a richer SSOT already owns it. Four kinds
turn up:

| Content found | Where it belongs |
|---|---|
| schema or DDL dumps, field catalogs | the schema MCP or the migrations, plus the `FLD-` data dictionary |
| `INT`-shaped or `DF`-shaped requirement rows defined inline rather than referenced | the registers |
| endpoint or API inventories | the code's API source |
| decision rationale | an `ADR-` record |

Subsystem design that has been done but not yet shipped is not sprawl. It is status-tagged,
and it has no richer home until the code lands. It stays where it is.

Flag each piece of sprawl as 🟡 and name the home it belongs in. Recommend eviction via
`/handoff` to `design-architecture`.

Also flag a **positional anchor** as 🟡. A positional anchor is a citation that points at a
position within a file, such as `§2` or `§3a`. These files grow, so bindings key on
`§INT-NN` and doctrine keys on a named slug instead.

This is a semantic read rather than a new parser. It rides the existing lint pass, so the
one-parser rule holds. The **one-parser rule** is that structure gets parsed out of the
markdown in exactly one place.

A `specs/ARCHITECTURE.md` only ever exists as a retirement stub, meaning a file left in
place that points at its replacement. `scaffold-context` seeds the architecture family and
never creates one. A live monolith there means the corpus predates day-0 sharding. Flag it
🟡 and route it to `design-architecture`, which seeds the family and evicts block by block.

### Step 2 — classify

| Severity | When |
|---|---|
| 🔴 Critical | blocks build or creates an unresolvable traceability gap |
| 🟡 Warning | risk to resolve before Figma/code execution |
| 🟢 Info | worth knowing; no action required |

### Step 3 — present

Present a severity-grouped summary. Each finding carries four things: an id of the form
`LNT-NNN`, the file, the issue, and a suggested fix.

For each 🔴, offer to help resolve it now. Ask before changing anything.

If the user wants the report persisted, write it only within the active role's write-scope,
and say where you put it. A role README appendix or a note the role owns are both suitable.
Otherwise leave the report in chat.

## Rules

- Lint never edits an artefact by itself. Lint reports, and the human decides.
- Resolve every 🔴 before starting specs or build. Review every 🟡 before any Figma or code
  session.
- Run lint after any research or governance synthesis pass. Those passes often leave
  propagation gaps.
- A finding that persists across three or more runs signals a structural gap rather than an
  oversight. Escalate it.
- Lint is idempotent and read-only by default. Its history lives in git rather than in a
  persisted report.
