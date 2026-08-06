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

> This mode enforces one house rule mechanically, at the two planes where it can leak:
> *reference the richer SSOT, never mirror it*. A spec that transcribes `#14161f` is the markdown
> twin of a component that hardcodes `#14161f`.
>
> **Material lint** is the name for this check. It asks whether a value is tokenised, which makes
> it the sibling of `design-lint`'s traceability-chain check: the same lint family, a different
> check-kind. The two canaries report, and the code-side gate blocks. A **canary** here is a check
> that needs no build tooling, so it works before the blocking gate is installed.

## Objectives (stack-neutral — carried into every fork)

1. Product code carries no hardcoded design values. That covers colour, radius, spacing, shadow
   and type.
2. Specs carry no transcribed design values. A spec names the token, or points at the Figma frame.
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

Both canaries are `#!/bin/sh` scripts. They are report-only, meaning they exit 0, and they are safe
on an absent or partial corpus. That is the same contract as `sync-traceability`.

The two canaries are the **toolchain-free floor**: they need no build tooling, so they run in any
workspace. The Stylelint gate is the **stack-coupled ceiling**: it depends on the installed stack and
the compiled tokens. The token canary catches raw hex outside a `var()` fallback in CSS, and
arbitrary Tailwind values such as `rounded-[13px]` and `bg-[#fff]` in components. The spec canary
catches literal hex/rgb()/hsl() in markdown that should be a token reference.

## Provisioning the blocking gate (per UI product-codebase)

When a product-codebase acquires a UI stack, provision the gate. Do not hand-author an allowlist.

1. Add dev deps: `stylelint`, `stylelint-declaration-strict-value`.
2. In `.stylelintrc.json`, require a `var()` on colour and shadow properties. That is tier 1.
   Requiring a `var()` delegates the allowlist to the token system: any `var(--…)` passes and a raw
   value fails, so it can never drift from the generated tokens. Exempt `0` and the keywords
   `transparent`, `currentColor`, `inherit` and `none`.
3. Scripts: `"lint:design": "stylelint \"src/**/*.css\" --max-warnings=0"` and
   `"audit:frontend": "npm run typecheck && npm run lint:design && npm test"`.
4. Tier 2 covers spacing, radius and font-size. Promote it once tier-1 drift is cleared, which
   avoids `margin: 0`-style noise.
5. Tokenise a composite value such as `box-shadow` wholesale, as one `--shadow-overlay` token,
   rather than tokenising its parts.
6. On an unknown stack, the canary and the policy still enforce. Flag "blocking gate not yet wired for this stack"
   rather than faking one. React with Tailwind is the recipe v1 targets.

## Reporting & ownership

- design-lint reports both canaries, at its Step 0, along with the gate's status. It owns neither.
  Its job is cross-plane *visibility*; the *fix* belongs to the plane owner.
- Each material lint is owned by the producing role of its plane. Design fixes a spec that mirrors a
  value; Develop fixes hardcoded code. A role lints its own output against its own inputs, which
  keeps write-scope clean.
- `doctor` enforces presence. The two canaries must exist and be executable. A UI product-codebase
  without `lint:design` is flagged, and that check is staged: it warns before it blocks.

## Rules

- **Reference, never mirror** is the house rule: the value lives in the token SSOT, and the artefact
  points at it.
- Never hand-author the allowlist. The rule "must be a token var" delegates it to the generated tokens.
- A canary reports and the gate blocks. Do not make the toolchain-free canary a hard CI gate. That is
  the Stylelint gate's job, where the stack and the compiled tokens live.
- A finding that persists across runs signals a structural gap rather than an oversight. Escalate it.
