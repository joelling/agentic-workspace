<!-- artifact: product-context/specs/SPEC-<area>-<n>.md | mode: design-canvas | updated: [DATE] | evidence: screen-inventory.md@vN, interaction-model.md@vN, visual-language.md@vN, terminology.md@vN -->
<!-- sync-hash: [HASH — stamped on create; updated after every Develop-loop resolution] -->

<!--
  ┌─ HOW TO USE THIS TEMPLATE ────────────────────────────────────────────────┐
  │ This is the canonical per-screen SPEC scaffold. Copy it to                 │
  │   product-context/specs/SPEC-<area>-<n>.md   (one spec per screen)         │
  │ and fill every [BRACKETED] slot. A [GATE] comment marks a hard rule —      │
  │ leaving that slot empty means the spec is NOT build-ready.                  │
  │                                                                            │
  │ The spec must be SELF-CONTAINED: pull the relevant information IN from     │
  │ upstream artefacts — do not just link out. A reader builds the screen from │
  │ this document alone.                                                        │
  └────────────────────────────────────────────────────────────────────────────┘
-->

---
spec_id: SPEC-<area>-<n>
title: [Screen Name]
status: draft            # [GATE] stays `draft` until a HUMAN approves. The agent never self-ratifies.
owner: [name / role]
area: [functional area, e.g. MNP]
slice: [release slice this screen belongs to, e.g. 0 — optional]
see_also: []             # ClawVault wikilinks only, e.g. [[PER-001]], [[DS-011]]
---

# SPEC-<area>-<n> — [Screen Name]

## Upstream (traceability — required)

<!-- [GATE] A spec MUST cite its upstream requirement(s). If you cannot trace this screen to a
     requirement, FLAG THE GAP — do not invent one. Ungrounded specs are epistemic debt.
     Every id keeps its plain form (the FK for scripts/sync-traceability) plus an adjacent
     [[wikilink]] (the edge for scripts/clawvault-index). -->

- **Requirement(s):** `requirements/[area]/[file].md` — [what it asks for] · [[DS-NNN]]
- **Research:** `research/[topic]/[file].md` — [the evidence] · [[STU-NNN]] / [[RF-NNN]]

## Context

- **What this screen does / the user outcome it serves** — [from screen-inventory purpose]
- **Primary persona / serving archetype** — [PER-NNN [[PER-NNN]] — from IA + user models]
- **Entry / exit points** — [how the user arrives / leaves — from IA]

## Frame inventory

<!-- [GATE] mandatory. Every state/frame to visualize, numbered 1.1, 1.2, … States are sections
     of THIS file, not separate specs. -->

| # | Frame | Figma node | Description |
|---|-------|-----------|-------------|
| 1.1 | [Screen — State A (default)] | [node if known] | [what this frame shows] |
| 1.2 | [Screen — State B (e.g. empty / loading / error)] | | |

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

## Behaviour

<!-- Pull each sub-section IN from its owning artefact. This is the buildable body. -->

- **Layout & content hierarchy** — [primary / secondary / tertiary / actions — from IA]
- **Components needed** — [category · exists? · variants — from interaction model + IA. Flag any
  "needs creation": it is built via `figma-component` before the screen is assembled.]
- **States** — [frame · condition · what is shown · user action — from state-inventory]
- **Content specification** — [element → label/text → source. Every string comes from
  `design/content/`. If it says "Save changes", Figma uses "Save changes".]
- **Visual specification** — [density · key tokens · special treatments — from visual-language]
- **Accessibility specification** — [tab order · ARIA landmarks · key patterns · SR flow — from
  design/accessibility/. WCAG AA is the floor; keyboard-operable; contrast-compliant.]
- **Behavioural specifications** — given/when/then for each key interaction:
  - **Given** [context] **when** [action] **then** [outcome]

## Offline-write policy

<!-- [GATE] Classify EVERY mutating operation this screen sanctions. This is a hard gate — a spec
     that mutates server state and omits this table is NOT build-ready. If the screen sanctions no
     mutating operation, say so explicitly: "None — this screen is read-only." -->

| Operation | Class | Why (the test) | Offline behaviour | Idempotency mechanism |
|-----------|-------|----------------|-------------------|-----------------------|
| [e.g. mark habit done] | Unconditional / Refusable | [Unconditional = no server state can *newly* refuse it. Refusable = a balance/token/availability flag can decline it and that state can change offline.] | Queue / Block | [natural status-gate `if status='confirmed' then return`, else client-supplied idempotency key] |

<!-- Name the class here; keep the mechanics (retry, key, lock) in the exception register / an
     ARCHITECTURE.md patch, not in the story AC. A schema/RPC change needed for the class is written
     as an ARCHITECTURE.md patch for human approval (Design owns specs/, so this is in-scope but gated). -->

## Out of scope

- [What this spec deliberately does not cover — states, flows, or concerns handled elsewhere.]

## Acceptance criteria

<!-- Each objectively checkable — a reviewer or test can say pass/fail.
     AC TAG VOCABULARY (shared with Definition). Story-origin bullets carried from the story map stay
     UNTAGGED. Bullets you add or enrich here APPEND an origin tag:
       from Definition:  [BR-NN]  [EXC-NN]  [NOTIF-NNN]
       from Design here: [STATE]  [BEHAVIOR]  [A11Y]  [SPEC] (gap surfaced in synthesis)  [CANVAS]
     Tags are in-line references resolved by reading the owning file — never copies of its text. -->

- [ ] [criterion aggregated from the served stories + validation checklist]
- [ ] [state-coverage criterion] `[STATE]`
- [ ] [accessibility criterion — e.g. reachable and operable by keyboard alone] `[A11Y]`
- [ ] [behavioural criterion] `[BEHAVIOR]`

## Notes for implementation

- **Breakpoints / responsive** — [notes]
- **Architecture references** — [offline class + idempotency approach above map onto which
  `specs/ARCHITECTURE.md` decisions (RLS, RPC, schema); cite them rather than restate]
- **product-codebase/ pointers** — [modules the Develop role will touch, if known]
- **Edge cases** — [known edges the reviewer/tester should watch]

<!--
  ── AFTER WRITING ────────────────────────────────────────────────────────────
  • Cross-reference check (design-canvas Step 3): every story id exists in the story map;
    no orphans; every cited BR listed; every Host:-matching interaction spec listed;
    every component existing-or-flagged; every content string sourced; every state matches
    the state inventory.
  • Run  scripts/sync-status  (staleness) and  scripts/sync-traceability  (chain integrity —
    must return 0 errors / 0 warnings).
  • Leave  status: draft  until a HUMAN approves. Then it becomes a contract for Develop.
  • Develop-loop proposals from composition are appended BELOW this line as a commented-out
    block — never auto-applied:
    <!-- COMPOSITION PROPOSAL (pending designer approval): … -->
-->
