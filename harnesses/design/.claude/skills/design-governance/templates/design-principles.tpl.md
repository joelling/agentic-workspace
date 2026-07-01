<!-- artifact: product-context/design/governance/design-principles.md | mode: design-governance | updated: [DATE] -->

# Design Principles

> Principles are codified by `design-governance` Phase B synthesis passes. They are not defined on day one — they emerge from accumulated design decisions across validation findings, audit results, spec patterns, and designer behaviour. This file starts empty and grows as the project matures.

## Principle lifecycle states

| State | Meaning |
|---|---|
| `emerging` | Codified from 3+ evidence sources; not yet tested at scale |
| `established` | Has held across 5+ subsequent decisions without contradiction |
| `canonical` | Explicitly ratified by the team; non-negotiable |
| `stressed` | A new screen type or scope change has revealed an edge case |
| `retired` | No longer applicable; archived with reason |

## Principle schema

```
## GP-[NNN] — [Principle statement — imperative, specific, actionable]

**State:** [lifecycle state]
**Emerged:** [YYYY-MM-DD]
**Confidence:** [emerging / established / canonical]
**Evidence:**
- [file@version] — [brief description of the signal]
- [file@version] — [brief description of the signal]
- [file@version] — [brief description of the signal]
**Downstream:** [which modes / Figma rules this affects]

**History:**
- [YYYY-MM-DD] → codified
```

## Principle ID sequence

Principle IDs (GP-NNN) are sequential and stable. Never reused. Retired principles retain their ID with a `[RETIRED]` marker and a reason. The next available ID when adding principles is noted below.

> A principle is a recurring convention. A one-off decision *with rationale* (a naming ruling, a breaking-change policy) belongs in an `ADR-<n>` under `product-context/decisions/`, proposed from governance — not recorded here.

Next ID: GP-001

---

<!-- Governance initialized: [DATE] -->
<!-- No principles yet. Run design-governance Phase B synthesis after sufficient design decisions have accumulated (3+ specs, or after the first validation or audit pass). -->
