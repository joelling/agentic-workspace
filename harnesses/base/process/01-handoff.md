# Handoff — cross-role finding queue (base) — process chapter

> Method SSOT for the `handoff` mode: the durable, **any-role → any-role** queue for work a
> session discovers but does not own. Read-only reference — change it through the
> `workflow-update` skill, which propagates to the command + base `CLAUDE.md`.
>
> Unlike the other cross-cutting modes, handoff's runtime surface is a **command + CLI**
> (`/handoff` + [`scripts/handoff`](../../../scripts/handoff)), not a `skills/*/SKILL.md`.

## Why

A session in one role routinely finds work owned by another — Develop hits a wrong spec (Design)
or a missing `EXC`/`INT`/`DF` (Definition); Design finds a requirement gap (Definition); a code
finding can even implicate research (Discovery). The first rule was *flag the gap, switch roles* —
but a flag dropped in chat is forgettable, and switching mid-thread is expensive (role is
per-workspace filesystem state; brain and MCP only reload at session start). Handoff makes the
flag **durable**: file it as a ticket, keep working the current thread, and let the owning role
pick it up when it is next composed.

### Why there is a second route

Filing was once the only sanctioned route, and other instructions still said to switch roles. When a
conversation needed one line changed in another role's file, the human could ask for it and the
agent still could not do it, so sessions improvised. The separation protects against changes nobody
sees. An approved change with its own label and a note to the owner is seen, so it is allowed; new
artefacts still go to the role whose method produces them.

If one pair of roles crosses often (`git log --grep '^Cross-role:'`), the boundary between them is
probably in the wrong place.

## The model — append-only records, status derived at read

The queue lives in **both content repos** — `product-context/handoffs/` and
`product-codebase/handoffs/` — as committed markdown, one file per event. It is **not** a
git-ignored cache: the existing git-ignored dirs (`.audit/`, `.graph/`, `.clawvault/`) are
derived-only; a queue is authoritative, so it is committed where sources live.

Records are **append-only**; status is **derived by pairing** `file` ↔ `close` events on their
shared `handoff:` id at read time — never a mutated status field. This mirrors the codebase's own
balance-as-Σ-ledger pattern (`StarLedgerEntry` + `src/data/derive.ts`).

### The repo-isolation invariant (load-bearing)

> **Every actor writes only its own repo.** A ticket is written to the repo of the role that
> *files* it, never the role that owns it. A Develop session that finds Design work writes the
> ticket into `product-codebase/handoffs/` tagged `to: design`; the Design session later reads
> **both** repos and sees it. Closure is a separate record written to the *closer's* own repo.

So a ticket physically lives in the **finder's** repo, not the owner's — the aggregating reader
(`scripts/handoff list`, and the `harness use` nudge) hides the split. This is deliberate: it is
the only shape that preserves repo isolation while presenting one logical cross-repo queue.

`scripts/handoff` is the **sole writer**. Because it is a shell invocation
(`Bash(scripts/handoff:*)`), it writes *past* the per-role Write-tool scope globs (`scope-guard`
gates file-mutating *tools*, not bash) — the only way any role may write a repo-root `handoffs/`
dir without widening its scope. The CLI `mkdir -p`s the dir on first use and commits the one
record to the active role's own repo (`--no-commit` opts out).

The git-layer scope hook (`harnesses/base/hooks/git-scope-guard.sh`, the content-repo pre-commit
guard) carves out `handoffs/` **in the active role's own repo** for exactly this flow — the CLI's
auto-commit passes the commit check without any manifest widening. The carve-out is
own-repo-only: a `handoffs/` path staged into the *other* plane's repo is still blocked, which is
the invariant above, enforced.

## Two kinds — `action` and `context`

Not everything worth sending another role is work. A session that answers an open question produces
**decisions** that constrain how another role will do its own job — that role needs to *know* them,
but there is no task to complete. Filing those as ordinary tickets inflates every queue until the
compose-time nudge stops meaning anything.

| Kind | Meaning | In the queue |
|---|---|---|
| `action` (default) | Work the owning role must do. A gap, a defect, candidates ready to author. | Counted. Drives the `harness use` nudge. `--ready` when unblocked. |
| `context` | Advisory: a decision, constraint or consequence to weigh **when next working that area**. Nothing to complete. | Listed separately under a `context —` heading, flagged `fyi`, and **excluded** from `--count` and `--ready`. |

`--kind context` is set at file time. Records written before the flag existed carry no field and are
read as `action` — the conservative default.

**A context ticket is still a ticket.** It is append-only, it is addressed to a role, and it can be
closed once acknowledged. What it is not is a claim on anyone's time.

> **Choosing between them:** ask whether the receiving role would have to *do* something distinct
> from work already on its plate. "Author these confirmed candidates" is `action`. "The guidance
> modality is settled — no conversational surface, so don't reintroduce it as microcopy" is
> `context`: it changes how design work is done, but commissions none.

## Routing — finding → owning role

The `to:` field is derived from the finding's `ref` (an artefact id), and an explicit
`--to <role>` overrides it. The derivation reads configuration, never the corpus (only
`graph-compile` parses corpus structure):

1. The ref's prefix names a node kind in [`scripts/graph-schema.json`](../../../scripts/graph-schema.json),
   which gives the kind's home path (vocabulary: [`GRAPH-SCHEMA.md`](../GRAPH-SCHEMA.md)).
2. The role whose `scopes` manifest writes that home through a glob owns the ticket, matched with
   the same precedence as `hooks/scope-lib.sh`. A role that reaches the home only through an
   exact-path allow is a shared writer, and the ticket is flagged as shared.
3. A home no role may write goes to a human. An unknown prefix, or no ref, goes to Develop.

So a kind added to the schema routes correctly with no edit to the CLI. The fixture suite
`scripts/tests/run-handoff` fails if any schema kind falls through to the Develop default. With
today's schema and scopes the result is:

| Ref prefix(es) | Home | Owning role |
|---|---|---|
| `PER`, `JOB`, `STU`, `ELI`, `RC`, `OQ` | `research/` | Discovery |
| `DS`, `BR`, `EXC`, `INT`, `DF`, `NOTIF`, `FLD` | `requirements/` | Definition |
| `SCR` | `requirements/ia/screen-inventory.md` | Definition, flagged shared-write with Design (which sets `figma-readiness`) |
| `SPEC`, `RF`, `SCN`, `GP`, `PA` | `specs/` · `design/` | Design |
| `CMP`, `TKC`, `TKN`, `STY`, `ICN`, `ILL` | `design/foundation-library/inventory.md` | Design |
| `ADR` | `decisions/` | **human** — no role owns `decisions/`, so this is never an actionable role ticket |
| _no ref, a code path, or an unknown prefix_ | `product-codebase/` | Develop |

## Verbs (`/handoff` → `scripts/handoff`)

- `file --what <text> [--ref <ids>] [--to <role>] [--kind action|context] [--blocked-by <ids>] [--no-commit]` —
  route + write a `file` record into the active role's own repo.
- `list [--to <role>] [--from <role>] [--all] [--ready] [--kind <kind>] [--count]` — read **both**
  repos, pair events, show open tickets (default: those addressed to the active role), ready
  (unblocked) first, blocked flagged, `context` tickets in their own trailing section; `--count`
  prints **actionable** totals (used by the nudge).
- `claim <id>` / `close <id> [--resolved-by <ref>]` — append a `claim` / `close` record to the
  actor's own repo.
- `route --ref <ids>` — dry-run: print the role each ref resolves to.

## The rule — amend with approval, or file; don't switch

Work outside the role's write-scope takes one of two routes, and the base rules
([`base/CLAUDE.md`](../CLAUDE.md), *Write-scope*) say which. A small amendment the current task
needs is a **cross-role write**: the human approves it, and `scripts/cross-role` commits it and
files the owner a `context` handoff. Everything else is filed here:
**file a handoff, then continue the current thread**. Never switch roles mid-task. The target role's
compose-time nudge surfaces its queue. This is the durable form of the base "flag the gap, surface
the consequence" rule — the finding becomes a record that cannot be forgotten, not a line in chat.

### The companion rule — decisions fan out as `context`

The same logic covers the other direction. When a session **settles** something — an open question
answered, a study concluded — the consequences land in roles that were not in the room. Naming them
in a register the owning role has no reason to open is the same failure as flagging in chat.

So:
**whenever a decision is recorded, fan out a `--kind context` handoff to every role it constrains**,
at the moment it is recorded, not in a batch at the end. Each one states what was
decided, what it rules in or out for that role, and — where the decision is provisional — that it is
open to revision rather than settled architecture.

The concrete step is in the Discovery role brain,
[`discovery/CLAUDE.md`](../../discovery/CLAUDE.md) (*Every mode: close out*), which both
decision-recording modes run: `design-elicitation` when an open question is answered and
`design-discovery` when a study concludes. Their chapters,
[`01b-elicitation.md`](../../discovery/process/01b-elicitation.md) and
[`01-discovery.md`](../../discovery/process/01-discovery.md), explain why.

### When a change warrants a ticket

Most edits touch something another role reads. Filing on every one would bury the queue, so one test
decides:

**File when the other role's existing work becomes wrong, or when it lacks something it must add.
Do not file when the graph would surface the change anyway.**

The graph surfaces a change when the other role's next routine pass finds it unprompted. A new
`SCR-NNN` row for a screen nobody has drawn is the standard case: it appears in the screen inventory
as `figma-readiness: not-started`, and `/spec-now` and `design-lint` report it. A ticket would only
repeat that. A changed acceptance criterion on a story whose spec is already approved is the opposite
case: the spec still reads as current, and nothing tells Design it is now wrong.

The role chapters carry the concrete triggers for the Design ↔ Definition ↔ Develop edges:

| Edge | Kind | Chapter |
|---|---|---|
| Design → Definition: a spec or composed screen needs a register entry that does not exist | `action` | [`design/process/13-canvas.md`](../../design/process/13-canvas.md), [`design/process/15-screen-compose.md`](../../design/process/15-screen-compose.md) |
| Definition → Design: a changed row already has a composed frame or a spec | `action` | [`definition/process/04-process-flows.md`](../../definition/process/04-process-flows.md), [`05-stories.md`](../../definition/process/05-stories.md), [`06-ia.md`](../../definition/process/06-ia.md) |
| Design → Develop: a foundation or pattern decision changes how code must render something | `context` | [`design/process/17-foundation-library.md`](../../design/process/17-foundation-library.md) |

## Where outputs land

Writes only the **active role's own content-repo** `handoffs/` dir, via the CLI. Never the root
framework repo, never the other plane's repo, never a role's product artefacts. Status is derived,
never stored.
