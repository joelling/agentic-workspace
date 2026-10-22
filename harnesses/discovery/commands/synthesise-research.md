---
description: Write or refresh a study's per-type synthesis and the project rollups through design-discovery
argument-hint: [STU-NNN or study name]
allowed-tools: Read, Grep, Glob, Write, Edit, Bash(git -C:*), Bash(scripts/graph-compile:*), Bash(scripts/sync-status:*), Bash(scripts/sync-retirement:*), Bash(scripts/handoff:*)
---

Synthesise **$ARGUMENTS** in `product-context/research/studies/`.

1. Find the study in `research/studies/_registry.md`. Raw inputs that belong to no study are not
   synthesised here: route them first (`/triage-inbox`, or `design-discovery` Stage A).
2. Follow **Tier 2 synthesis** in the `design-discovery` skill
   (`harnesses/discovery/skills/design-discovery/SKILL.md`): one synthesis per input type, citing
   only this study's cleaned inputs, noting contradictions as well as agreements, then regenerate
   the project rollups. The `research-synthesiser` sub-agent can draft each one.
3. If the study is ready to conclude, offer Stage C rather than stopping at the synthesis.
4. Run the role rules' close-out, then commit to the product-context repo with a Conventional
   Commit naming the study.

$ARGUMENTS
