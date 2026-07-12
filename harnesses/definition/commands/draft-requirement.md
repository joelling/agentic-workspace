---
description: Draft a traceable requirement from research into requirements/
argument-hint: [area or research source]
allowed-tools: Read, Grep, Glob, Write, Edit, Bash(git -C:*)
---

Draft a requirement in `product-context/requirements/`.

1. Read `product-context/INDEX.md`, then the relevant `research/` for the area ($ARGUMENTS).
2. State the requirement: lead with the user/customer/citizen outcome, then the functional
   need. Keep it atomic and testable.
3. **Cite the upstream research** it derives from. If there is none, flag the gap rather
   than inventing it.
4. Write to `product-context/requirements/<area>/<slug>.md` — **requirements/ only**.
5. Commit to the product-context repo (`git -C product-context ...`) with a Conventional Commit.

$ARGUMENTS
