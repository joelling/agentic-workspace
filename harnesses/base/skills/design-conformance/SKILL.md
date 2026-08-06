---
name: design-conformance
description: >
  Material-conformance lint across both planes — a spec REFERENCES the token/Figma SSOT (never
  transcribes a value), and code USES the token var (never hardcodes it). Two toolchain-free
  canaries (scripts/sync-spec-conformance, scripts/sync-token-conformance) report material drift; a
  stack-coupled blocking gate (Stylelint `lint:design` inside `audit:frontend`) is provisioned
  into each UI product-codebase. The allowlist IS the generated token output — "must be a token
  var" — never a hand-authored list. Scope is whether a value is tokenised at all, never whether
  a token's own value is current. Reported through design-lint; the fix is owned by each
  plane's producing role. Triggers on: "design-conformance", "token lint", "no hardcoded values",
  "hardcoded hex", "design-system lint", "conformance gate", "audit:frontend", "raw tailwind value".
---

# Design Conformance — material lint, both planes

> One house rule — *reference the richer SSOT, never mirror it* — enforced mechanically at the two
> planes it can leak. A **spec** that transcribes `#14161f` is the markdown twin of a **component**
> that hardcodes `#14161f`. This mode is the material sibling of `design-lint`'s traceability-chain
> check: same lint family, a different check-kind. The canaries **report**; the code-side gate **blocks**.

## Objectives (stack-neutral — carried into every fork)

1. No hardcoded design values — colour, radius, spacing, shadow, type — in product code.
2. No transcribed design values in specs — a spec names the token / points at the Figma frame.
3. **The allowlist IS the generated token output** ("must be a token var"), never a hand-maintained list.
4. The sanctioned fallback idiom (`var(--token, <fallback>)`) is exempt; `0` and CSS keywords are exempt.
5. One CI-blocking gate composes the checks: `audit:frontend` = typecheck → lint:design → test/a11y.
6. A toolchain-free canary stays available on both planes even before the blocking gate is installed.

## The two arms

| Arm | Plane / owner | Tool | Blocking? |
|---|---|---|---|
| `scripts/sync-spec-conformance` | context / **Design** | POSIX grep over `specs/`, `design/` | advisory (via design-lint) |
| `scripts/sync-token-conformance` | code / **Develop** | POSIX grep over `product-codebase/src` | advisory (via design-lint) |
| `lint:design` (Stylelint) | code / **Develop** | provisioned into the product-codebase | **blocks CI** |

Both canaries are `#!/bin/sh`, report-only (exit 0), and safe on an absent/partial corpus — the same
contract as `sync-traceability`. They are the toolchain-free floor; the Stylelint gate is the
stack-coupled ceiling. The canary catches raw hex outside a `var()` fallback in CSS and arbitrary
Tailwind values (`rounded-[13px]`, `bg-[#fff]`) in components; the spec canary catches literal
hex/rgb()/hsl() in markdown that should be a token reference.

## Provisioning the blocking gate (per UI product-codebase)

When a product-codebase acquires a UI stack, provision the gate — **do not hand-author an allowlist**:

1. Add dev deps: `stylelint`, `stylelint-declaration-strict-value`.
2. `.stylelintrc.json` — require a `var()` on colour/shadow properties (tier 1). This delegates the
   allowlist to the token system: any `var(--…)` passes, a raw value fails, so it can never drift from
   the generated tokens. Exempt `0` and keywords (`transparent`, `currentColor`, `inherit`, `none`).
3. Scripts: `"lint:design": "stylelint \"src/**/*.css\" --max-warnings=0"` and
   `"audit:frontend": "npm run typecheck && npm run lint:design && npm test"`.
4. Tier 2 (spacing / radius / font-size) is promoted once tier-1 drift is cleared, to avoid
   `margin: 0`-style noise.
5. Composite values (e.g. `box-shadow`) are cleanest tokenised wholesale (`--shadow-overlay`) rather
   than partially.
6. Unknown stack → the canary + policy still enforce; flag "blocking gate not yet wired for this stack"
   rather than faking one. React + Tailwind is the recipe v1 targets.

## Reporting & ownership

- **design-lint reports both canaries** (its Step 0) and the gate's status; it owns neither. It is the
  cross-plane *visibility*; the *fix* is the plane owner's.
- **Each material lint is owned by the producing role of its plane** — Design fixes a mirroring spec;
  Develop fixes hardcoded code. A role lints its own output against its own inputs (write-scope clean).
- **Presence is enforced by `doctor`** — the two canaries must exist and be executable; a UI
  product-codebase without `lint:design` is flagged (staged: it warns before it blocks).

## Rules

- **Reference, never mirror.** The value lives in the token SSOT; the artefact points at it.
- **Never hand-author the allowlist** — "must be a token var" delegates it to the generated tokens.
- **Canaries report; the gate blocks.** Don't make the toolchain-free canary a hard CI gate — that is
  the Stylelint gate's job, where the stack and the compiled tokens live.
- A finding that persists across runs signals a structural gap, not an oversight — escalate it.
