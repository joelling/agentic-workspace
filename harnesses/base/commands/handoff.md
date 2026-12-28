---
description: File / list / resolve cross-role handoffs — durable tickets for work you find but do not own
argument-hint: [file "what" --ref IDs | list | close ID]
allowed-tools: Bash(scripts/handoff:*), Bash(git -C:*)
---

The `handoff` mode — a durable, **any-role → any-role** queue for work a session finds but does not
own. File it, then keep working the current thread; the owning role sees it via `scripts/handoff list` and the `harness use` nudge when it is next composed.

## When to file (vs act inline)

- File when the fix belongs to **another role's write-scope**: a wrong/missing spec → Design; a
  missing `EXC`/`INT`/`DF`/story gap → Definition; an untested research assumption → Discovery; a
  code change → Develop. The ticket is how the finding isn't lost.
- Don't file when the current task needs an existing file amended and the human can approve it
  now: make a cross-role write (base rules, **Write-scope**).
- The deciding test: file when the other role's existing work becomes wrong, or when it lacks
  something it must add. Don't file when the graph would surface the change anyway, such as a
  new `SCR` row for a screen nobody has drawn yet.
- Don't file for work inside your own scope — just do it. Don't file vague hunches: a handoff
  carries a **concrete finding** plus the artefact `ref` it concerns.

## Verbs

- **File** — `scripts/handoff file --what "<one line>" [--ref <IDs>] [--why "<consequence>"] [--needs "<what the fix unblocks>"] [--to <role>] [--kind action|context] [--blocked-by <IDs>] [--no-commit]`
  `--kind` defaults to `action`; `--no-commit` writes the record without committing it.
  The owning role is **auto-routed** from `--ref`: the prefix's home in the graph schema, matched
  against each role's scopes (`EXC-66` → definition, `SPEC-…` → design, `RC-…` → discovery,
  code/no-ref → develop). Pass `--to` only to override.
- **List** — `scripts/handoff list` shows open tickets addressed to the active role, ready
  (unblocked) first. `--all` for everything, `--from <role>` for what you filed, `--count` for totals.
- **Resolve** — `scripts/handoff claim <id>` while you work it; `scripts/handoff close <id> --resolved-by <ref>`
  once the real fix (the spec edit / the code) is committed.
- **Debug routing** — `scripts/handoff route --ref <IDs>`.

## How it stores (so nothing surprises you)

Tickets are committed markdown under each content repo's `handoffs/`. A ticket lives in the repo of
whoever **filed** it — the CLI writes only the active role's own repo, tagged `to: <owner>` — and
`list` reads **both** repos, pairing `file`↔`close` events to derive status. `ADR`/`decisions/` findings route to a **human**, not a role.

Method SSOT: [`harnesses/base/process/01-handoff.md`](../process/01-handoff.md).

$ARGUMENTS
