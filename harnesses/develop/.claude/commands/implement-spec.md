---
description: Implement a product-context spec in the codebase on a spec-named branch
argument-hint: SPEC-<area>-<n>
allowed-tools: Read, Grep, Glob, Write, Edit, Bash(git -C:*), Bash(gh:*)
---

Implement the spec **$ARGUMENTS** in `product-codebase/`.

1. Read the spec `product-context/specs/$ARGUMENTS.md` (**read-only** — you cannot edit it),
   plus `product-codebase/CLAUDE.md` and the relevant existing code.
2. Create a branch named for the spec: `git -C product-codebase switch -c spec/$ARGUMENTS`.
3. Implement **only** what the spec sanctions. If the spec is wrong or incomplete, **stop
   and switch to the Design harness to amend it** — do not silently diverge in code.
4. Add/adjust tests so each acceptance criterion is covered (the `test-author` sub-agent
   helps). Run the project's tests.
5. Commit to the codebase repo with Conventional Commits that **reference $ARGUMENTS** in
   the body.
6. Open a PR that links $ARGUMENTS (the `code-reviewer` sub-agent can pre-review). **A human
   gates the merge** — never self-merge to a protected branch.

$ARGUMENTS
