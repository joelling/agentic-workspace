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
```

## House style

- **Design tokens, not raw values.** Consume the generated token output (CSS
  variables / theme utilities); never hardcode hex/px. The token build is generated
  from the design tool — never hand-edit generated output.
- **Accessibility is a floor, not a feature:** keyboard-operable, focus managed,
  `prefers-reduced-motion` honoured, contrast ≥ AA.
- Co-locate tests with the code they cover.
- Every change traces to a spec (`SPEC-<area>-<n>`); if a spec is wrong, amend it via
  the Design harness — never diverge silently in code.
