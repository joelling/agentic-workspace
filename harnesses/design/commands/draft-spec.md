---
description: Draft a traceable per-screen spec (SPEC-<area>-<n>) into specs/ through design-canvas
argument-hint: [screen, area or requirement source]
allowed-tools: Read, Grep, Glob, Write, Edit, Bash(git -C:*), Bash(scripts/graph-compile:*), Bash(scripts/sync-traceability:*), Bash(scripts/handoff:*)
---

Draft the spec for **$ARGUMENTS** in `product-context/specs/`.

1. Follow **Job 1** of the `design-canvas` skill
   (`harnesses/design/skills/design-canvas/SKILL.md`): pick the screen, copy the scaffold, fill
   it, cross-check it. Its hard rules apply in full: cite upstream or flag the gap, point at Figma
   rather than transcribing it, key every acceptance criterion `AC-NN`, and classify every
   mutating operation for offline.
2. Optionally run the `design-critic` sub-agent over the draft and address its findings.
3. Commit to the product-context repo (`git -C product-context …`) naming the spec ID. The spec
   stays `status: draft`: **a human approves it before it becomes a contract.**

$ARGUMENTS
