<!-- artifact: product-context/requirements/stories/<DS-NNN>.md | mode: design-stories | updated: <YYYY-MM-DD> | evidence: <journey or flow>@vN -->
# DS-001 — <title>
> **Backbone:** <activity> · **Origin:** <upstream ref> · **Slice:** <n> ·
> **Status:** `ready | partial | blocked` · **Persona:** PER-NNN [[PER-NNN]]

## Story
**As a** <persona>, **I want to** <goal> **so that** <outcome>.

## Acceptance criteria
1. <UX-focused, agnostic obligation> [BR-07] [[BR-07]]
2. When <exception> → <outcome> [EXC-02] [[EXC-02]]

## Edges  *(not AC — dependency and reference, for the snapshot closure)*
- **depends-on (stories):** DS-00N [[DS-00N]]
- **depends-on (integrations):** INT-NN [[INT-NN]]
- **moves-data:** DF-NN [[DF-NN]]
- **renders-on (screens):** SCR-NNN [[SCR-NNN]]
- **INT:** none — <reason>
  <!-- Declared N/A: when a story has no edge for a dimension, write ONE whole line
       `EXC: N/A — <reason>`, `INT: none` or `DF: N/A — <reason>` in place of that edge line.
       graph-compile reads it; the sprint gate counts it as resolved. Absence is declared, never missing. -->

## INVEST audit
| | Verdict | Note |
|---|---|---|
| Independent | ✓ / ⚠ | <one line> |
| Negotiable  | ✓ | AC state experience; mechanics live in the registers |
| Valuable    | ✓ | <one line> |
| Estimable   | ✓ / ⚠ | <one line — ⚠ means not build-ready: flag a split or the blocker> |
| Small       | ✓ | <one line> |
| Testable    | ✓ | <one line> |
**Audit outcome:** `ready | partial | blocked` — <one-line rationale>

## Provenance
<upstream trace → DS-NNN, including RC-NNN [[RC-NNN]] where a candidate drove it. No ungrounded AC.>
