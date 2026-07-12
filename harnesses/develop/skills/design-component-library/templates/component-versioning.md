<!-- artifact: product-codebase/src/design-system/versioning.md | mode: design-component-library | spec: SPEC-<area>-<n> | updated: [DATE] -->

# Code Library Versioning

How the **code** design-system mirror is versioned. The Figma library's own versioning is owned
upstream by the Design harness; this policy governs the code counterpart so consumers can reason
about breaking vs. additive changes.

## Scheme

Semantic versioning: **major.minor.patch**

| Increment | When | Example |
|---|---|---|
| **Major** | Breaking — existing usage breaks | Prop renamed/removed, variant removed, structural change that breaks consumers |
| **Minor** | Additive — existing usage unaffected | New variant, new prop, new state, new token |
| **Patch** | Fix — no behavioural or structural change | Visual fix, token rebinding, doc update |

## Library versioning

- The library follows the same semver scheme as individual components.
- A library bump is triggered by the highest-level component bump in a release.
- Version history is tracked in `changelog.md` alongside this file (generated/appended, not
  hand-edited).

## When to bump

| Change type | Bump |
|---|---|
| New component added | Minor |
| Component prop renamed | Major |
| Component prop removed | Major |
| New variant added | Minor |
| New state added | Minor |
| Visual fix (no structural change) | Patch |
| Token value adjusted (rebuilt from Figma) | Patch |
| New token added | Minor |
| Token removed | Major |
| Component removed | Major (but retire-don't-delete while consumers remain) |

## Traceability

A version bump that implements or follows a spec change references the `SPEC-<area>-<n>` in the
commit and the changelog row. Code traces to the spec it implements.

<!-- PROJECT-SPECIFIC: append real bumps as they accumulate — "[Date] [Component] — [change] was a [major/minor/patch] bump because [reason] (SPEC-<area>-<n>)". -->
