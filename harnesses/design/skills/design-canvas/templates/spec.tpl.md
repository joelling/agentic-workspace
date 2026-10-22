<!-- artifact: product-context/specs/SPEC-<area>-<n>.md | mode: design-canvas | updated: [DATE] | evidence: screen-inventory.md@vN (canonical frame + figma-readiness), interaction-model.md@vN, terminology.md@vN -->
<!-- sync-hash: [HASH; stamped on create, updated after every Develop-loop resolution] -->

<!--
  How to use this template: copy this canonical per-screen spec scaffold to
  product-context/specs/SPEC-<area>-<n>.md (one spec per screen) and fill every [bracketed]
  slot. A [GATE] comment marks a hard rule; an empty slot means the spec is not build-ready.

  The spec is self-contained for the contract and points to Figma for the pixels: pull the
  behavioural, traceability, accessibility and offline content in, so a reader builds the
  contract from this document alone, and point to the frame (## Figma reference) instead of
  transcribing layout or visual prose.
-->

---
spec_id: SPEC-<area>-<n>
title: [Screen Name]
status: draft            # [GATE] stays `draft` until a human approves. The agent never self-ratifies.
owner: [name / role]
area: [functional area, e.g. MNP]
slice: [release slice, e.g. 0; optional]
figma_frame: [canonical frame name; must match the screen-inventory row; resolved live via figma-console]
figma_file: [Figma file key, from the file's URL]
see_also: []             # ClawVault wikilinks only, e.g. [[PER-001]], [[DS-011]]
---

# SPEC-<area>-<n> — [Screen Name]

## Upstream (traceability, required)

<!-- [GATE] A spec must cite its upstream requirement(s). If you cannot trace this screen to a
     requirement, flag the gap; do not invent one. Ungrounded specs are epistemic debt.
     Every id keeps its plain form (the foreign key scripts match) plus an adjacent
     [[wikilink]] (the edge scripts/graph-compile walks). -->

- **Requirement(s):** DS-NNN [[DS-NNN]] — [what it asks for]; BR-NN [[BR-NN]] where a rule drives it
- **Research:** PER-NNN [[PER-NNN]] / STU-NNN [[STU-NNN]] / RF-NNN [[RF-NNN]] — [the evidence]

## Context

- **What this screen does / the user outcome it serves:** [from screen-inventory purpose; 2–3 sentences]
- **Primary persona / serving archetype:** [PER-NNN [[PER-NNN]], from IA + user models]
- **Entry / exit points:** [arrival and exit, from IA; one line each]

## Figma reference

<!-- [GATE] The visual source of truth: point here rather than re-describing layout or visual
     style. The frame name must match the canonical name on the screen-inventory row (that row
     also carries `figma-readiness`) and follows the convention `SCR-NNN · <descriptor>`, appending
     a trailing ` · <Breakpoint>` only when the screen has >1 breakpoint (see process/15 › Frame
     naming). Node ids are session-scoped and go stale: store the name plus file id, and resolve to
     a live node through the figma-console MCP at access time. If the bridge is down, prompt to
     open the Figma Desktop Bridge (figma-connect) rather than guessing. -->

- **Frame:** `[SCR-NNN · <descriptor>]` · file `[figma_file]` · readiness: `[figma-readiness from screen-inventory]`
- **Resolve:** figma-console MCP (by name); open the Desktop Bridge if not connected.

## Frame inventory

<!-- [GATE] mandatory. Every state/frame to reason about, numbered 1.1, 1.2, … States are sections
     of this file rather than separate specs. Name the state and its condition and point to its
     Figma frame; do not re-describe the pixels. -->

| # | State | Condition (when shown) | Figma frame |
|---|-------|------------------------|-------------|
| 1.1 | [Default] | [entry / happy path] | [frame name] |
| 1.2 | [e.g. empty / loading / error] | [condition] | [frame name] |

## Traceability

<!-- [GATE] mandatory. Validate every story id against requirements/stories/story-map.md.
     No orphans: every story that screen-inventory.md maps to this screen must appear here. -->

### Stories served *(validated against the story map)*

| Story | Link | Description | Business rules | Interaction spec |
|-------|------|-------------|----------------|------------------|
| DS-NNN | [[DS-NNN]] | [from story map] | BR-NN [[BR-NN]] | [interaction spec file] |

### Process-flow coverage

| Flow step | Business rule | What this screen implements |
|-----------|---------------|-----------------------------|
| [step] | BR-NN [[BR-NN]] | [the screen's part of the flow] |

### Interaction specs referenced *(matched via the `Host:` header)*

| Spec file | Component | Stories |
|-----------|-----------|---------|
| [design/interaction/…] | [component] | DS-NNN |

## Behaviour & accessibility (the contract)

<!-- The buildable contract: everything Figma cannot hold. Layout and visual live in the
     ## Figma reference; pull each sub-section in from its owning artefact. -->

- **States:** [frame · condition · what changes · user action, from state-inventory; one line per
  state]. Cross-references the Frame inventory above.
- **Components needed:** [category · exists? · variants, from interaction model + IA. Flag any
  "needs creation": it is built via `figma-component` before the screen is assembled. This is a
  build-gate; keep it as a checkable list even though the component's visual lives in the Figma
  library.]
- **Content specification:** [element → label/text → `design/content/` source; one line each.
  Strings live in `design/content/` (their SSOT); Figma renders them. Cite the source, don't
  restate the string as canon.]
- **Accessibility specification:** [tab order · ARIA landmarks · key patterns · SR flow, from
  design/accessibility/. WCAG AA is the floor; keyboard-operable; contrast-compliant.]
- **Behavioural specifications:** given/when/then for each key interaction, one line each:
  - **Given** [context] **when** [action] **then** [outcome]

## Offline-write policy

<!-- [GATE] Classify every mutating operation this screen sanctions. This is a hard gate: a spec
     that mutates server state and omits this table is not build-ready. If the screen sanctions no
     mutating operation, say so explicitly: "None — this screen is read-only." -->

| Operation | Class | Why (the test) | Offline behaviour | Idempotency mechanism |
|-----------|-------|----------------|-------------------|-----------------------|
| [e.g. mark habit done] | Unconditional / Refusable | [Unconditional = no server state can *newly* refuse it. Refusable = a balance/token/availability flag can decline it and that state can change offline.] | Queue / Block | [natural status-gate `if status='confirmed' then return`, else client-supplied idempotency key] |

<!-- Name the class here; keep the mechanics (retry, key, lock) in the exception register or a
     patch to the owning architecture concern file rather than in the story AC. A schema/RPC change
     needed for the class is written as a patch to specs/architecture/data.md (the schema) or
     runtime.md (the operation's contract), for human approval (Design owns specs/, so this is
     in-scope but gated). -->

## Out of scope

- [What this spec deliberately does not cover: states, flows, or concerns handled elsewhere; one
  line each.]

## Acceptance criteria

<!-- Each objectively checkable: a reviewer or test can say pass/fail.
     AC keys: every criterion leads with a stable local key AC-NN (GRAPH-SCHEMA's artefact-local
     counter rather than a graph node). Never renumber: retire a criterion by striking it through
     and keep its number; append new ones. scripts/plan-tasks keys build tasks on them
     (SPEC-<area>-<n>:AC-NN), and Develop references that key in commits and tests; a renumber
     silently orphans the evidence trail.
     AC tag vocabulary (shared with Definition). Story-origin bullets carried from the story map
     stay untagged. Bullets you add or enrich here append an origin tag:
       from Definition:  [BR-NN]  [EXC-NN]  [NOTIF-NNN]
       from Design here: [STATE]  [BEHAVIOR]  [A11Y]  [SPEC] (gap surfaced in synthesis)  [CANVAS]
     Tags are in-line references resolved by reading the owning file, never copies of its text. -->

- [ ] AC-01 — [criterion aggregated from the served stories + validation checklist]
- [ ] AC-02 — [state-coverage criterion] `[STATE]`
- [ ] AC-03 — [accessibility criterion, e.g. reachable and operable by keyboard alone] `[A11Y]`
- [ ] AC-04 — [behavioural criterion] `[BEHAVIOR]`

## Notes for implementation

- **Breakpoints / responsive:** [notes; the Figma frame is authoritative for the visual at each breakpoint]
- **Architecture references:** [which `specs/architecture/<concern>.md` decisions the offline class
  and idempotency approach above map onto: `security.md` for RLS/grants, `runtime.md` for the RPC
  contract, `data.md` for schema; cite them by `§INT-NN` or named slug rather than restate]
- **product-codebase/ pointers:** [modules the Develop role will touch, if known]
- **Edge cases:** [known edges the reviewer/tester should watch; one line each]

<!--
  After writing:
  • Cross-reference check (design-canvas): every story id exists in the story map;
    no orphans; every cited BR listed; every Host:-matching interaction spec listed;
    every component existing-or-flagged; every content string sourced to design/content/;
    every state matches the state inventory; the ## Figma reference resolves to a live frame
    through the figma-console bridge (frame name matches the screen-inventory row).
  • Run scripts/graph-compile --check (no reference from this spec resolves to nothing) and
    scripts/sync-traceability (it must not list this spec).
  • Leave status: draft until a human approves. Then it becomes a contract for Develop.
  • Develop-loop proposals from composition are appended below this line as a commented-out
    block, never auto-applied:
    <!-- COMPOSITION PROPOSAL (pending designer approval): … -->
-->
