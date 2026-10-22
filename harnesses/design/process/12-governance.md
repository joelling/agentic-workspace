# Governance

> **Design role** | Skill: [`design-governance`](../skills/design-governance/SKILL.md) | Write-scope: `product-context/design/governance/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps every Design mode shares live in the role
brain, [`CLAUDE.md`](../CLAUDE.md), which every Design session loads.

## Why this matters

Design systems rarely drift because the first rules were wrong. They drift because implicit
conventions accumulate faster than explicit rules, and nobody watches the accumulation. Governance
has two jobs: set up the framework on day one (Phase A), and periodically read what the project has
learned and write it down as principles (Phase B).

## The mental model

**Phase A** writes the constitution: who can change what, through which process, with what
documentation. **Phase B** is the institutional memory. It watches validation findings, audit
violations, spec patterns and designer overrides, and asks what has become a convention nobody has
written down. When it finds one, it codifies it, tracks its lifecycle and feeds it back.

## Why three independent sources

A principle written from one observation is an opinion. Requiring three independent sources keeps
the principles grounded in what the project actually does, and makes each one traceable to its
evidence.

## Declared and earned principles

Drafting screens cannot wait for evidence to accumulate, so a product's composition principles
(density, hierarchy, where actions sit, domain conventions) are **declared** up front in
`FOUNDATION.md`, with the designer. Governance's principles are **earned**: codified from three or more
sources once the project has history. The two meet in Phase B, which tests each declared principle
against what screens and research show, and confirms, refines or flags it. A declared principle is a
bet; evidence settles it.

## Where decisions land

Principles (`GP-NNN`) and patterns (`PA-NNN`) are method scaffolding under the workspace's `SPEC-`
and `ADR-` chain. A one-off decision with a rationale (a naming ruling, a breaking-change policy) is
different: it belongs in an `ADR-<n>` in `decisions/`, proposed from here and recorded by a human.

## The principle lifecycle

```
EMERGE       — implicit convention spotted in 3+ independent sources
CODIFIED     — written with evidence, "emerging"
ESTABLISHED  — held across 5+ later decisions without contradiction
CANONICAL    — the team has explicitly ratified it
STRESSED     — a new screen type or scope change reveals an edge case
DECOMPOSED   — too broad; two narrower principles replace it, the original retires
RECOMPOSED   — two principles kept firing together; merged into one
RETIRED      — project direction changed; archived with a reason, never deleted or reused
```

Decomposition and recomposition are healthy: they show the project learning.

## Feeds into

- **Figma library mode and audit**: rules and principles shape organisation and checks
- **[Canvas → Spec](13-canvas.md)**: principles inform behaviour and accessibility sections
- **`design-validation`**: principles become review criteria
- **`design-interaction`**: the pattern library informs new screens
