<!-- artifact: playbook ch.07 | mode: operating | updated: 2026-10-23 | evidence: README.md, scripts/*, harnesses/*/commands/*, harnesses/base/commands/*, harnesses/base/CLAUDE.md, harnesses/base/ROLE.md, harnesses/base/hooks/git-scope-guard.sh, harnesses/develop/hooks/verify-edit.sh -->

# 7 · Operating It Day-to-Day

← [The design method](06-the-design-method.md) · [Index](00-index.md) · next → [When to use what](08-when-to-use-what.md)

This is the hands-on reference: the commands you type, the modes you invoke, and the maintenance you
run to keep the corpus healthy. For *which* role or mode to reach for, see
[Chapter 8](08-when-to-use-what.md).

## The daily shape of work

```
scripts/harness use <role>        # 1. put on the right role
scripts/doctor                    # 2. confirm the wiring (optional but cheap)
# 3. launch the agent from the workspace root
#    → read INDEX.md, invoke a mode by natural language, let gaps surface
/commit                           # 4. commit within one repo when a unit of work is done
scripts/sync-status && scripts/sync-traceability   # 5. keep the chain walkable
```

## Switching roles

`scripts/harness` is the control surface ([`scripts/harness`](../../scripts/harness)):

| Command | Effect |
|---|---|
| `scripts/harness use <role> [--agent claude\|codex]` | Recompose the workspace root for `<role>`: both the Claude and the Codex surfaces (symlinks, regenerated `CLAUDE.md` and `AGENTS.md`), whichever agent you name. Your own files in `.claude/`, such as `settings.local.json` with its "always allow" grants, are kept |
| `scripts/harness agent <agent>` | Swap the agent and keep the active role (re-runs `use`) |
| `scripts/harness refresh` | Regenerate `CLAUDE.md` and `AGENTS.md`, rebuild the composed commands, and re-evaluate the `/setup` gate, without a full switch |
| `scripts/harness status` | Show the active role and agent, the open-handoff reminder, the link targets, and the onboarding state |
| `scripts/harness list` | List the four roles |

Switching is instant and reversible — nothing is built or merged. After switching, the agent (when
launched or reloaded) boots with base rules → the new role's brain → your knowledge map → your code
conventions.

## Changing another role's file

You do not need to switch roles for a small change that the current task depends on, such as fixing
a wrong rule in a spec while you build it. Ask for it, or say yes when the agent proposes it:

1. The agent shows you the change and the reason. Claude Code prompts you on the edit.
2. If the meaning of an approved spec changes, the agent sets it back to `status: draft`. You can
   approve the new wording in the same conversation.
3. The agent commits with `scripts/cross-role commit`, which prompts you once more. The second
   prompt shows the reason and catches changes made through the shell. The commit holds only the
   files you approved and ends with a line such as `Cross-role: develop -> design`.
4. The owning role gets a `context` handoff, so its next session knows what changed.

A decision you make in conversation can be recorded in `decisions/` the same way, whatever role is
active. The agent records only decisions you made; it proposes the rest. A settled record is not
rewritten: a new ADR supersedes it.

`scripts/cross-role` refuses new artefacts and deletions in another role's area. Those are filed with
`/handoff`, or you switch roles when you want to work as that role. To see how often roles cross, run
`git -C product-context log --grep '^Cross-role:'`. If one pair keeps crossing, the boundary between
them is probably in the wrong place.

## Invoking modes by natural language

You do not call skills by name with a special syntax — you describe what you want, and the matching
skill triggers. Examples of the trigger vocabulary per role:

- **Discovery:** "start discovery", "new study", "process these interviews", "conclude STU-001",
  "build personas", "behavioral archetypes"; and for stakeholder sessions — "process this workshop
  transcript", "requirement gathering", "what did we agree", "what's still open", "requirement
  candidates", "open questions".
- **Definition:** "map the journey", "business rules", "exception register", "story map", "INVEST
  audit", "MVP scope", "information architecture", "RBAC", "integration register", "data flows".
- **Design:** "interaction model", "colour rationale", "voice & tone", "WCAG", "screen spec",
  "compose the screen", "build the prototype", "design system", "tokens".
- **Develop:** "build the code tokens", "sync the design system to code", "generate component
  code", "build the screen", "screenshot diff", "tdd", "diagnose" / "debug this", "deep module" /
  "where should the seam go", "quality conformance" / "wire the code audit into ci".
- **Any role (cross-cutting):** "health check" / "what's out of sync" (`design-lint`), "run a
  token lint" (`design-conformance`), "what do we know about…" (`design-query`), "grill me" /
  "stress-test my thinking" (`grilling`), "run the quality gate" (`quality-loop`), "update the
  process" (`workflow-update`), "/handoff".

Full trigger lists live in each role's `CLAUDE.md` and `process/00-overview.md`.

## Slash commands

Commands live in `harnesses/<role>/commands/`; the base commands (`harnesses/base/commands/`) are
composed into **every** role, the rest are role-specific:

| Command | Role(s) | When to reach for it |
|---|---|---|
| `/setup` | all (base), **until onboarded** | First run in a fresh scaffold — the guided onboarding conversation (env check, content repos, credentials walk-through, role choice, green doctor). Safely re-runnable; it resumes where it stopped. Composed out once onboarding is complete (see below); if the workspace regresses, it returns on the next `scripts/harness use` or `refresh`. |
| `/commit` | all (base) | A unit of work is done — Conventional Commits, single-repo, never commits `.env`/`.audit/` |
| `/handoff` | all (base) | You found work another role owns — file a durable ticket and keep working (`file` / `list` / `claim` / `close`; auto-routes from the `--ref` id). `--kind context` files an advisory note instead of a task |
| `/audio` | all (base) | Toggle/route the chiptune alert cues — `/audio off`, `/audio on`, `/audio status`, `/audio device <name>`, `/audio volume <0-100>` (Claude surface, macOS device pinning) |
| `/synthesise-research` | Discovery | Write or refresh a study's per-type synthesis and the project rollups |
| `/triage-inbox` | Discovery | File human quick-captures from `inbox/` through the routing gate into a study or an elicitation session |
| `/draft-requirement` | Definition | Draft a requirement from a stakeholder candidate (`RC-NNN`) or from research, through the mode that owns it |
| `/draft-spec` | Design | Draft a `SPEC-<area>-<n>` from requirements |
| `/spec-now` | Design | Snapshot the next release slice into a frozen `SPRINT-<slice>` (readiness-gated), or **revise** a frozen one: re-walk, bump `version:`, human re-freezes — never an in-place edit |
| `/implement-spec` | Develop | Branch per spec, cover AC with tests, open a PR linking the spec; for a sprint, work the frozen `## Build order` frontier via `scripts/plan-tasks --status`, and start a revision from `--delta` |

> **Tip — the handoff habit:** the moment a session says "this really belongs to Definition/Design/…",
> that's a `/handoff file --what "…" --ref <id>` — not a role switch. The owning role sees the queue
> nudge on its next `scripts/harness use`, and `scripts/handoff list` shows what's addressed to you.

### Two kinds of handoff — work, and things to know

Not everything worth telling another role is a task. A session that answers an open question or
concludes a study produces **decisions** that change how another role does its own job — but
commission no work. Filing those as ordinary tickets inflates every queue until the nudge stops
meaning anything.

| Kind | Use it for | Queue behaviour |
|---|---|---|
| `action` (default) | Work the owner must do — a gap, a defect, candidates ready to author | Counted; drives the `harness use` nudge; `--ready` when unblocked |
| `--kind context` | A decision, constraint or consequence to weigh **when next working that area** | Listed separately as `fyi`, **never counted**, never in `--ready` |

```bash
scripts/handoff file --to design --kind context \
  --what "Guidance modality settled: no conversational surface — PROVISIONAL" \
  --ref "ELI-002, OQ-001" \
  --why "Guidance must be carried by layout and state; don't reintroduce it as microcopy" \
  --needs "Unblocks the ambient guidance layer; deprioritises the determinism-seam question"
```

**Discovery fans out automatically.** Answer an open question or conclude a study and the mode files
these for you — one per role the decision constrains, carrying the evidence ceiling where the source
is a study. See `scripts/handoff list --kind context`, and the *"decisions fan out"* rule in
`harnesses/base/process/01-handoff.md`.

The test for which kind:
**would the receiving role have to do something distinct from work already on its plate?** "Author
these confirmed candidates" is `action`. "The guidance modality is settled,
don't reintroduce chat as microcopy" is `context` — it changes how the work is done, but commissions
none of it.

### When a change earns a handoff

Most edits touch something another role reads, so one test decides whether to file:
**file when the other role's existing work becomes wrong, or when it lacks something it must add.
Don't file when the graph would surface the change anyway.**

Design and Definition carry concrete triggers for their edges, filed at the moment they arise:

| A session in… | Finds… | Files to | Kind |
|---|---|---|---|
| Design (spec, canvas, screen composition) | A screen or spec needs a field, exception, rule, screen, notification or register state that `requirements/` lacks | Definition | `action`, citing the `SCR`/`DS`/register ID and the interim design choice |
| Definition (stories, process flows, IA) | It changed a story, `BR`, `EXC`, `SCR`, `FLD` or `NOTIF` row that a spec cites or a composed frame renders | Design | `action`, citing the now-stale `SPEC` or `SCR` |
| Design (foundation library) | A foundation or pattern decision changes how code must render something beyond a token value | Develop | `context` |

A new register row for a screen nobody has drawn yet is the standard non-trigger. It shows as
`figma-readiness: not-started`, and `/spec-now` and `design-lint` report it, so a ticket would only
repeat that. The interim design choice matters on the first row: Definition confirms or overturns
a stated choice instead of reconstructing the context.

```bash
scripts/handoff file --ref SCR-012 \
  --what "Task name has no FLD row. Interim: free text, required, no length limit"
```

### Alert cues: muting, output device, and volume

The chiptune cues tell you what the agent is doing while you look away. A coin means it needs
you, 1-up means a turn finished, aw means something errored, bump means an action was blocked,
and power-up means a background agent finished. These fire on the Claude surface only.

`/audio off` and `/audio on` mute and unmute them, and `/audio status` reports the current state.
Those write a git-ignored, per-workspace flag at `.audit/sound-muted`. For CI or headless runs
set `HARNESS_SOUND_ALERTS=0` instead, which overrides the flag until you unset it.

By default the cues follow your system output, so they move to your earphones along with
everything else. `/audio device <name>` pins them to one output device instead, which is useful
when you want the cues on the built-in speakers while system audio stays on your earphones.
`play-alert.sh` routes each cue through `ffmpeg`'s audiotoolbox output. That is per-stream, so it
does not change your system default. The device name is resolved fresh on every cue, and if the
device is unavailable the cue falls back to the normal player. `/audio devices` lists what is
available and `/audio device off` clears the pin.

A pinned device is not the system default, so the Mac volume keys cannot reach it. Use
`/audio volume <0-100>` to set the cue level. Device pinning needs `ffmpeg`
(`brew install ffmpeg`) and works on macOS only.

The `.audit/sound-device` and `.audit/sound-volume` flags are per-workspace. The
`HARNESS_SOUND_DEVICE` and `HARNESS_SOUND_VOLUME` environment variables set durable defaults,
which a `/audio` flag then overrides.

### Composition is conditional on state, not just role

Every composed command costs agent context on **every session**: the agent loads each command's
`description` (and `argument-hint`) up front so it knows what exists, and only reads the body when
the command is invoked. So a command that can no longer do anything useful is pure overhead.

`/setup` is the one genuinely one-shot command, so `scripts/harness` gates it on workspace state:
once `.env`, `workspace.manifest.local.yaml`, `product-context/` and `product-codebase/` are all
present — the artefacts `/setup` itself creates — it is left out of both the Claude and codex
surfaces. The gate is re-evaluated on every `scripts/harness use` / `refresh`, and only then. If the
workspace regresses (a content repo goes missing, `.env` is lost), `/setup` comes back on the next
`use` or `refresh`; nothing runs `refresh` at session start. The `look` path counts as *not* onboarded, since those users still have repos to connect.

`scripts/harness status` reports which side of the gate you're on. To force it back on a finished
workspace — say, to add `FIGMA_TOKEN` later or relink a repo:

```sh
HARNESS_WITH_SETUP=1 scripts/harness use <role>
```

## The maintenance scripts

What each script does, its flags, and which ones write files are in the scripts table in
[Chapter 11](11-reference.md#scripts-scripts). This chapter covers when to run them.

The checks change nothing, so run them any time, including on an empty or partial corpus. That
covers every `sync-*` script without `--apply`, plus `doctor`, `graph-compile --check` and
`graph-gate`. A few scripts do write: `sync-templates --apply` overwrites managed template files, a plain `graph-compile` rewrites the graph caches and the
`INDEX.md` block, and `scaffold-context` and `install-git-hooks` add files to the content repos.
Run `scripts/tests/run-compose` only after committing, because it composes from committed HEAD.

**The routing surface is tested.** The agent picks a skill from each skill's frontmatter
name+description — `scripts/evals/run` keeps that surface honest against a fixture set of
utterances ([`scripts/evals/README.md`](../../scripts/evals/README.md)). Editing a skill's
`description` and losing a documented trigger phrase turns CI red; run `scripts/evals/run --model`
occasionally to hear what a real model does with the same menu,
**from a plain terminal**, since the default `claude -p` will not launch inside a Claude Code
session.

**The framework's own code has a quality loop.** After editing anything under `scripts/` or
`harnesses/*/hooks/`, run `scripts/quality-gate` (the `quality-loop` skill walks the
scan → fix/waive → re-scan cycle). CI runs the same gate blocking, so a weakness found locally
is strictly cheaper than one found at the PR ([`docs/ISO-5055.md`](../ISO-5055.md)).

**The graph rebuilds itself on Claude Code.** A `SessionStart` hook in each role's Claude adapter
runs `graph-compile --quiet` when the agent boots, so every session starts on a fresh index and a
refreshed generated block in `INDEX.md`. You rarely run it by hand ([`harnesses/base/GRAPH-SCHEMA.md`](../../harnesses/base/GRAPH-SCHEMA.md),
[`ARCHITECTURE.md`](../../ARCHITECTURE.md)). Run `graph-compile --check` when you want to *see* the
diagnostics (dangling references, FK↔wikilink drift, retired-still-cited). Codex has no
`SessionStart` event, so on Codex run `scripts/graph-compile` yourself after editing the corpus.

**Codebase edits verify themselves (Develop, opt-in by convention).** In the Develop harness a
`PostToolUse` hook ([`harnesses/develop/hooks/verify-edit.sh`](../../harnesses/develop/hooks/verify-edit.sh))
runs the product's *declared* fast check after every Write/Edit under `product-codebase/` — a
`verify:fast` script in `package.json`, or an executable `scripts/verify-fast` — and feeds failures
straight back to the agent. Nothing declared, nothing enforced; keep it seconds-scale (typecheck /
lint / affected tests). The full suite still closes `/implement-spec` — the hook narrows the
feedback loop, it doesn't replace the close. Claude surface only, like the sound cues.

**When to run the sweep:** after any synthesis pass or build. Design's method index lists the
scripts to run after producing or updating artefacts: `sync-status`, `sync-traceability`,
`sync-composition`, `graph-compile --check` and `snapshot-slice`
([`harnesses/design/process/00-overview.md`](../../harnesses/design/process/00-overview.md)).
The Discovery, Definition and Design brains end every mode with `graph-compile --check`. A plain
`scripts/graph-compile` run refreshes the typed graph, the ClawVault projection and the `INDEX.md`
block; the old `clawvault-index` shim refreshes only the projection.

## Commits: single-repo, conventional, spec-referenced

The base commit rules ([`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)):

- **Conventional Commits** — `type(scope): summary` (`feat` `fix` `docs` `chore` `refactor` `test`
  `build` `ci`), imperative, ≤ 72-char subject. `/commit` helps.
- **Reference the driving `SPEC-<area>-<n>`** in the body when a spec drove the change.
- **Never commit across repo boundaries** — framework changes commit to the root repo; content
  changes to `product-context` / `product-codebase`. Operate one repo at a time with `git -C <path>`.
- **Never commit `.env` or `.audit/`.**

## When a commit is blocked — the write-scope guard

Both content repos carry a pre-commit hook
([`harnesses/base/hooks/git-scope-guard.sh`](../../harnesses/base/hooks/git-scope-guard.sh), wired by
`scripts/install-git-hooks`, which `bootstrap` runs for you) that re-checks every **staged path**
against the active role's `scopes` manifest. It exists because the tool-layer permissions can't see
shell writes (redirects, `tee`, npm scripts) — the commit is the chokepoint every runtime shares.

What you'll see, and what it means:

| You are | Out-of-scope staged path → | What to do |
|---|---|---|
| **The agent** (any runtime) | `git-scope-guard: commit blocked` (exit 1) | Working as designed. The message names the route: `scripts/cross-role commit` for a change you approve ([above](#changing-another-roles-file)), otherwise `/handoff`. Never bypass. |
| **A human in a normal shell** | `git-scope-guard: warning — … (human commit allowed)` (commit proceeds) | Nothing, if intentional — human flows like committing an `ADR-<n>` into `decisions/` are sanctioned. The warning is a nudge to double-check the path. |
| **A human who wants strictness** | set `AW_SCOPE_ENFORCE=1` in your shell | The hook blocks you like an agent; unset to return to advisory. |

Two paths are deliberately exempt: `handoffs/` in the active role's **own** repo (the `/handoff` CLI
commits there for every role) and `product-context/INDEX.md` (its graph block is regenerated by
`graph-compile`). If a content repo manages its own hooks (husky et al.), the hook is not installed
over them — `scripts/install-git-hooks` prints the one-line chaining instruction instead, and
`scripts/doctor` notes the state.

## The two human gates you will hit constantly

Two decisions always return to you, not the agent
([`harnesses/base/ROLE.md`](../../harnesses/base/ROLE.md)):

1. **Spec approval** — a new/changed spec becomes a *contract* only after a human reviews it. Until
   then it stays `status: draft`. The agent proposes; you ratify.
2. **Merge approval** — code PRs are human-merged; the agent never self-merges to a protected branch.
   `/implement-spec` opens the PR; you merge it.

`/spec-now` follows the same principle: `snapshot-slice` computes the release-slice closure and its
coverage audit, but a human freezes the manifest — the agent never self-ratifies a sprint.

## A note on secrets

The agent cannot read `.env` or `.audit/` (denied in base settings). Credentials reach MCP servers
only through environment variables named in each harness's `.mcp.json` — never as literals in any
tracked file. For sensitive client data, prefer a **local** MCP server: "a remote MCP server is data
egress, which matters on regulated accounts"
([`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)).

---

**Next:** [When to use what →](08-when-to-use-what.md)
