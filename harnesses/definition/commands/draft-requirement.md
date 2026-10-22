---
description: Draft a requirement from a stakeholder candidate (RC-NNN) or from research, through the Definition mode that owns it
argument-hint: RC-NNN[, RC-NNN…] or a research source
allowed-tools: Read, Grep, Glob, Write, Edit, Bash(git -C:*), Bash(scripts/handoff:*), Bash(scripts/graph-compile:*), Bash(scripts/sync-status:*), Bash(scripts/sync-traceability:*)
---

Draft the requirement(s) for **$ARGUMENTS** in `product-context/requirements/`.

1. **Find the source.** For an `RC-NNN`, read its row in
   `product-context/research/elicitation/requirement-candidates.md`. It must be `confirmed` with an
   empty `Blocked by`; otherwise say what blocks it and stop. For a research source, read it and
   `product-context/INDEX.md`.
2. **Pick the mode** that owns the requirement, using the candidate's `Type` or the nature of the
   research, per the candidate table in the Definition role rules:
   stories (`story`, `non-functional`), process flows (`business-rule`, `exception`) or IA
   (`screen/IA`, `integration`, `data-flow`). A `scope-decision` or `governance` candidate is not a
   requirement: propose an `ADR-<n>` to a human and stop.
3. **Run that skill** to write the requirement into its home register or file, citing the source
   (`RC-NNN [[RC-NNN]]`, `ELI-NNN [[ELI-NNN]]`, or the research path). Never write a free-standing
   requirement file outside the modes' homes.
4. **Close out** as the role rules describe, including the `action` handoff that tells Discovery
   which ID each candidate became, so it can set `Promoted to`.
5. **Commit** to the product-context repo (`git -C product-context …`) with a Conventional Commit
   naming the new IDs and their sources.

$ARGUMENTS
