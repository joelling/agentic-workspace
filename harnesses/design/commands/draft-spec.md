---
description: Draft a traceable specification from requirements into specs/
argument-hint: [area or requirement source]
allowed-tools: Read, Grep, Glob, Write, Edit, Bash(git -C:*)
---

Draft a specification in `product-context/specs/`.

1. Read `product-context/INDEX.md`, the relevant `requirements/`, and supporting `research/`.
2. Copy the shipped scaffold `harnesses/design/.claude/skills/design-canvas/templates/spec.tpl.md`
   → `product-context/specs/SPEC-<area>-<n>.md`. Assign a stable ID `SPEC-<area>-<n>`.
3. **Cite the upstream requirement(s)** and research. If a spec cannot be traced to a
   requirement, **flag the gap** — do not invent one to fill it.
4. Write bounded behaviour (only what the requirement supports) and objective acceptance
   criteria. **Reference Figma for visual truth** (`## Figma reference` — canonical frame name + file
   id); do not transcribe layout/visual. Save to `product-context/specs/SPEC-<area>-<n>.md` —
   **specs/ (or design/) only**.
5. Optionally run the `design-critic` sub-agent over the draft.
6. Commit to the product-context repo (`git -C product-context ...`) referencing the spec ID.
   **A human approves the spec before it becomes a contract.**

$ARGUMENTS
