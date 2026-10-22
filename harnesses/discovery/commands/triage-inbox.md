---
description: File raw human captures from inbox/ into studies or elicitation sessions through the routing gate
allowed-tools: Read, Grep, Glob, Write, Edit, Bash(git -C:*), Bash(scripts/handoff:*), Bash(scripts/graph-compile:*)
---

Triage the human quick-capture intake in `product-context/inbox/`.

For each item:

1. Read it, and route it through the **routing gate** in the Discovery role rules
   (`harnesses/discovery/CLAUDE.md`). Evaluation of something already designed is Design's: file a
   handoff to Design and leave the item for its owner to collect. A mixed item is split; a
   low-confidence one gets one clarifying question.
2. **Evidence about the world** goes into a study through the `design-discovery` skill
   (`harnesses/discovery/skills/design-discovery/SKILL.md`): Stage B into the study it belongs to,
   or Stage A (the light variant for a one-off) when none fits. The capture moves into the study's
   `inputs/<type>/` and is cleaned from its template.
3. **Stakeholders settling what to build** goes through `design-elicitation`
   (`harnesses/discovery/skills/design-elicitation/SKILL.md`), Stage A.
4. Remove the triaged item from the inbox (`git -C product-context rm inbox/<file>`).

A capture too thin to place stays in the inbox and is flagged; never fabricate detail it does not
contain. Run the role rules' close-out, then commit to the product-context repo with a Conventional
Commit.
