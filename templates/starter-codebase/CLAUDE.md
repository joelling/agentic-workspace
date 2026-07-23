# product-codebase

The code plane of this workspace. The **Develop** harness is the only role that writes
here; it reads the specs in the sibling `product-context/` repo (`specs/`,
`requirements/`) as read-only intent.

## Status

Greenfield — no code yet. This file grows with the codebase; keep it the honest,
operative map of what exists (status, stack, commands, conventions), never aspiration.

## Stack

Not chosen yet. When the first implementation spec lands, record the stack decision as
`ADR-1` in `product-context/decisions/` and mirror the operative table here
(reference the ADR; don't re-argue it).

## Commands

```bash
# Fill in as the stack lands, e.g.:
# npm install / npm run dev / npm test
# npm run verify:fast   # seconds-scale check the Develop post-edit hook runs
```

## Conventions the agent must know (fill these in — they are the memory)

This file is composed into the agent's boot context every session; what is recorded here
never has to be re-explained in chat. Keep it operative, not aspirational, and record at
minimum:

- **Identifier semantics.** The primary-key convention (e.g. "`id` is the PK on every
  table; `<entity>Id` is always a foreign key to `<entity>`") and any near-alike ID fields
  that must never be confused. Deep field semantics live in the data dictionary
  (`product-context/requirements/ia/data-dictionary.md`, `FLD-` register) — reference it,
  don't restate it.
- **The layer map.** The path a request walks (e.g. controller → service → repository) and
  which layer owns business logic vs data access, so cross-layer changes land in the right
  place.
- **Schema SSOT.** Where the schema lives (migrations dir, or the schema MCP server wired
  in the Develop adapters) — joins and key mappings are resolved against it, never
  recalled (Develop house rule).
- **Test fixture ranges.** The disjoint per-entity ID offsets fixtures use (e.g. units
  100+, platforms 200+), so a mis-joined key can never match by coincidence.
- **The fast check.** What `verify:fast` runs (package.json script, or
  `scripts/verify-fast`) — the Develop post-edit hook executes it after every codebase
  edit and feeds failures back.

## House style

- **Design tokens, not raw values.** Consume the generated token output (CSS
  variables / theme utilities); never hardcode hex/px. The token build is generated
  from the design tool — never hand-edit generated output.
- **Accessibility is a floor, not a feature:** keyboard-operable, focus managed,
  `prefers-reduced-motion` honoured, contrast ≥ AA.
- Co-locate tests with the code they cover.
- Every change traces to a spec (`SPEC-<area>-<n>`); if a spec is wrong, amend it via
  the Design harness — never diverge silently in code.
