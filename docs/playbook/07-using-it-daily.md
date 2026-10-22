<!-- artifact: playbook ch.07 | mode: operating | updated: 2026-10-22 | evidence: README.md, scripts/*, harnesses/*/commands/*, harnesses/base/commands/*, harnesses/base/CLAUDE.md, harnesses/base/ROLE.md, harnesses/base/hooks/git-scope-guard.sh, harnesses/develop/hooks/verify-edit.sh -->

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
| `scripts/harness use <role>` | Recompose the workspace root for `<role>` (symlinks + regenerated `CLAUDE.md`). Your own files in `.claude/`, such as `settings.local.json` with its "always allow" grants, are kept |
| `scripts/harness status` | Show the active role and the resolved symlink targets |
| `scripts/harness list` | List the four roles |

Switching is instant and reversible — nothing is built or merged. After switching, the agent (when
launched or reloaded) boots with base rules → the new role's brain → your knowledge map → your code
conventions.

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
| `/setup` | all (base), **until onboarded** | First run in a fresh scaffold — the guided onboarding conversation (env check, content repos, credentials walk-through, role choice, green doctor). Safely re-runnable; it resumes where it stopped. Composed out once onboarding is complete (see below); returns by itself if the workspace regresses. |
| `/commit` | all (base) | A unit of work is done — Conventional Commits, single-repo, never commits `.env`/`.audit/` |
| `/handoff` | all (base) | You found work another role owns — file a durable ticket instead of switching roles mid-task (`file` / `list` / `claim` / `close`; auto-routes from the `--ref` id). `--kind context` files an advisory note instead of a task |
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
surfaces. The gate is re-evaluated on every `scripts/harness use` / `refresh`, so `/setup` comes
back on its own if the workspace regresses (a content repo goes missing, `.env` is lost). The
`look` path counts as *not* onboarded, since those users still have repos to connect.

`scripts/harness status` reports which side of the gate you're on. To force it back on a finished
workspace — say, to add `FIGMA_TOKEN` later or relink a repo:

```sh
HARNESS_WITH_SETUP=1 scripts/harness use <role>
```

## The maintenance scripts

All of the `sync-*` scripts are lean, **report-only** passes over `product-context` — safe to run any
time, including on an empty or partial corpus ([`README.md`](../../README.md):116–126):

| Script | What it checks / does |
|---|---|
| `scripts/doctor` | Structural invariants (repo isolation, symlink glue, no stray `.git`); exits 0 when healthy |
| `scripts/sync-status` | Provenance-header staleness sweep over the corpus |
| `scripts/sync-traceability` | research → requirement → spec → code chain integrity |
| `scripts/sync-retirement` | "retire-don't-delete" pointer integrity (superseded artefacts) |
| `scripts/sync-composition` | Figma composition-log ↔ spec ↔ inventory consistency (Design) |
| `scripts/sync-templates` | Drift between `templates/starter-*` and the files `scaffold-context` seeded. Report-only by default; `--diff` shows the diffs; `--apply` refreshes **only** the *managed* templates listed in `templates/MANAGED` — starter content you have edited is reported and never rewritten |
| `scripts/graph-compile` | Compile the corpus into the typed graph index (`.graph/graph.json`) + the ClawVault projection; `--check` reports diagnostics; `--closure DS-NNN` lists a story/slice closure |
| `scripts/graph-gate` | The staged strictness switch over `--check` — advisory below 100 notes, **failing** at/over (doctor goes red; `/spec-now` refuses to freeze); `--status` names the stage; `AW_GRAPH_STRICT=1/0` forces/defers visibly |
| `scripts/clawvault-index` | **Retired shim** — now calls `graph-compile --projection-only`; kept for old habits |
| `scripts/harness use <role> [--agent <a>]` | Recompose the root for a role/agent (base ∪ role union; replaces `sync-base`) |
| `scripts/scaffold-context` | (Optional) lay the destination taxonomy into content repos — folders, starter entry files, and each plane's `.gitignore` (what makes `.graph/` / `.clawvault/` actually ignored) |
| `scripts/snapshot-slice` | FK-closure walker feeding `/spec-now` — **consumes the compiled graph** (sprint policy over typed edges; computes, never writes a manifest) |
| `scripts/plan-tasks` | Build-order compiler over a sprint manifest — **consumes the compiled graph** for spec inputs (only the frozen manifest is read as a file). `--markdown` seeds the `## Build order` at freeze, `--status` derives the live board from codebase evidence (commits referencing task keys + the parity ledger; never stored), `--delta` names added/removed/**invalidated** tasks after a revision (computes, never writes) |
| `scripts/install-git-hooks` | (Re)wire the write-scope pre-commit hook into both content repos — idempotent; `bootstrap` runs it for you |
| `scripts/parity-diff` | Frame-vs-running-screen pixel diff for `implement-screen` — diff image + numeric drift, OS-chrome bands excluded visibly, `--ledger` appends the evidence row (stdlib-only, no installs) |
| `scripts/tests/run` | Fixture-vault regression tests for `graph-compile` |
| `scripts/tests/run-scope` | Fixture tests for both write-scope enforcement layers (tool payloads + real commits) |
| `scripts/tests/run-compose` | Smoke every role × agent composition against committed HEAD (commit first) |
| `scripts/evals/run` | Trigger evals over the skill routing surface — tier 1 deterministic (CI-gated); `--model` asks a real model to route every fixture (advisory) |
| `scripts/tests/run-evals` | Meta-tests for the eval harness itself (synthetic skills, mock model) |
| `scripts/tests/run-parity` | Fixture tests for `parity-diff` (synthetic PNGs, exact-count assertions) |
| `scripts/tests/run-gate` | Fixture tests for the stage-1 strictness ladder (arms, holds, fixes) |
| `scripts/tests/run-slice` | Golden tests for `snapshot-slice` (legacy-equivalent output, policy-subset, readiness fallback) |
| `scripts/tests/run-plan` | Fixture tests for `plan-tasks` (ordering + ∥ markers, markdown emission, status evidence, revision delta) |
| `scripts/quality-gate` | The **ISO 5055 gate** over the framework's own sh+python surface — armed by default, exit 1 on any error-severity weakness; `--status` names the stage; `AW_QUALITY_STRICT=0` holds it advisory during a triage ([`docs/ISO-5055.md`](../ISO-5055.md)) |
| `scripts/iso5055-scan` | The scanner underneath the gate — shellcheck (info severity) + stdlib-AST python checks, findings tagged CWE × quality characteristic; `--json` for tooling; reasoned waivers via `# iso5055: allow CWE-<n> <reason>` |
| `scripts/tests/run-quality` | Fixture tests for the scanner + gate (seeded weak/clean files, waiver semantics, the live-tree regression) |
| `scripts/tests/run-handoff` | Fixture tests that a filed handoff commits only its own record |
| `scripts/tests/run-audit` | Fixture tests for audit-log redaction, truncation, and file mode |
| `scripts/tests/run-composition` | Fixture tests for `sync-composition` (spec, inventory, proposals, spec commit) |
| `scripts/tests/run-token-names` | Token names in the harness follow the `figma-tokens` schema |

**The routing surface is tested.** The agent picks a skill from each skill's frontmatter
name+description — `scripts/evals/run` keeps that surface honest against a fixture set of
utterances ([`scripts/evals/README.md`](../../scripts/evals/README.md)). Editing a skill's
`description` and losing a documented trigger phrase turns CI red; run `scripts/evals/run --model`
occasionally to hear what a real model does with the same menu (58/58 at introduction) —
**from a plain terminal**, since the default `claude -p` will not launch inside a Claude Code
session.

**The framework's own code has a quality loop.** After editing anything under `scripts/` or
`harnesses/*/hooks/`, run `scripts/quality-gate` (the `quality-loop` skill walks the
scan → fix/waive → re-scan cycle). CI runs the same gate blocking, so a weakness found locally
is strictly cheaper than one found at the PR ([`docs/ISO-5055.md`](../ISO-5055.md)).

**The graph rebuilds itself.** A `SessionStart` hook runs `graph-compile --quiet` when the agent
boots, so every session starts on a fresh index and a refreshed generated block in `INDEX.md` — you
rarely run it by hand ([`harnesses/base/GRAPH-SCHEMA.md`](../../harnesses/base/GRAPH-SCHEMA.md),
[`ARCHITECTURE.md`](../../ARCHITECTURE.md)). Run `graph-compile --check` when you want to *see* the
diagnostics (dangling references, FK↔wikilink drift, retired-still-cited).

**Codebase edits verify themselves (Develop, opt-in by convention).** In the Develop harness a
`PostToolUse` hook ([`harnesses/develop/hooks/verify-edit.sh`](../../harnesses/develop/hooks/verify-edit.sh))
runs the product's *declared* fast check after every Write/Edit under `product-codebase/` — a
`verify:fast` script in `package.json`, or an executable `scripts/verify-fast` — and feeds failures
straight back to the agent. Nothing declared, nothing enforced; keep it seconds-scale (typecheck /
lint / affected tests). The full suite still closes `/implement-spec` — the hook narrows the
feedback loop, it doesn't replace the close. Claude surface only, like the sound cues.

**When to run the sweep:** after any synthesis pass or build, the process chapters prescribe running
`sync-status`, `sync-traceability`, `sync-retirement`, and a graph rebuild "to keep the chain
walkable" (e.g. [`harnesses/develop/process/00-overview.md`](../../harnesses/develop/process/00-overview.md):96–103).
That rebuild is `scripts/graph-compile`, which refreshes both the typed graph and the ClawVault
projection; the old `clawvault-index` shim refreshes only the projection.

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
| **The agent** (any runtime) | `git-scope-guard: commit blocked` (exit 1) | Working as designed. Unstage, then **switch roles** (`scripts/harness use <owner>`) or **file a handoff** (`/handoff`). Never bypass. |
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
