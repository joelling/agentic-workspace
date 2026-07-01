<!-- artifact: product-context/design/governance/deprecation-policy.md | mode: design-governance | updated: [DATE] -->

# Deprecation Policy

> **Retire, don't delete.** An artefact (component, token, principle) with incoming references is
> marked retired — never deleted, never ID-reused. This policy operationalizes that workspace rule
> for the design system.

## Process

1. **Mark as deprecated** — add `[DEPRECATED — use [Alternative] instead]` to the component description
2. **Provide alternative** — document what to use instead (required before marking deprecated)
3. **Set sunset date** — based on the timeline below
4. **Provide migration path** — step-by-step instructions or a script
5. **Remove** — after the sunset date, remove from the library, bump major version, update the changelog

## Deprecation notice format

```
[DEPRECATED — use [Alternative] instead]
Sunset date: [YYYY-MM-DD]
Migration: [link or inline instructions]
```

## Sunset timeline

<!-- PROJECT-SPECIFIC -->
[N sprints / N weeks] between deprecation notice and removal

## Migration support commitment

<!-- PROJECT-SPECIFIC -->
[Migration script provided / One-to-one replacement documented with step-by-step / Notice only]

## Non-negotiables

- Never deprecate without a documented alternative
- Never deprecate without a migration path
- Never deprecate without a sunset timeline
- Notify all consumers before the sunset date

## Token deprecation

Tokens follow the same process. A replacement token must be defined and published before the deprecation notice is issued for the old token.
