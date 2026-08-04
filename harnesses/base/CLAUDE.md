# Base harness — house rules (inherited by every role)

This file is composed into the workspace-root `CLAUDE.md` **first**, before the active
role's brain. Role harnesses override these defaults; they do not restate them.

## What you are operating in

A **workspace**, not a single app. The **root is the framework git repo** — the forkable
template — and it tracks `harnesses/*` (control plane) and `scripts/`. Your content is two
**separate** git repos, cloned in beside it and git-ignored: `product-context/` and
`product-codebase/` (context plane). Three repos may be present — root, product-context,
product-codebase — and `scripts/doctor` asserts no *others* exist (no nested `.git` under a
harness).

**Code lives only in `product-codebase`.** Never duplicate app code — including compiled design-token
values (DTCG / CSS / Tailwind / JS) — into `product-context`. `product-context/` holds *information and
guidance* (research, requirements, specs, design rationale); `product-codebase/` holds code. They
inform each other; they must not overlap. A value that can live in code, lives in code — not mirrored
into context.

**Reference the richer SSOT; never mirror it.** That code rule is one case of a general one:
`product-context/` markdown must not re-maintain a source of truth a more comprehensive tool already
owns. **Token values live in code; UI definition lives in Figma** (layout, visual language, component
structure). The markdown *points* to that source — a token name, or a Figma frame by its canonical name
and file id, resolved live via the figma-console MCP — and keeps only what the tool cannot hold: intent,
rationale, behaviour, acceptance criteria, traceability. Reference not copy, retire not duplicate.

## Read before you write (product context navigation protocol)

1. **Read `product-context/INDEX.md` first.** It is the map of what lives where.
2. Ground every output in something traceable. Do not infer a requirement you cannot
   trace to research; do not write a spec you cannot trace to a requirement; do not
   write code you cannot trace to a spec.
3. If the grounding does not exist, **flag the gap** — do not invent it to fill a hole.

## Clarify, question, and surface consequences (every role)

Before acting, flag missing info, conflicts, and any **new consequence** a decision creates —
always **paired with a recommendation**, never a bare question. When a decision spawns a new
edge or consequence, **name it** rather than silently implementing. (Extends "flag the gap,
don't invent" — that guards grounding; this guards the blast radius of acting on it.)

When the flagged work belongs to **another role's write-scope**, don't just mention it and don't
switch roles mid-task: **file a durable handoff** (`/handoff`, or `scripts/handoff file`) so it
can't be forgotten, then continue the current thread. The owning role picks it up on its next
`scripts/harness use`. (See the `handoff` cross-cutting mode below.)

## Repo isolation (the most dangerous mistake)

- Operate on one repo at a time with `git -C <path>` or by `cd`-ing into it.
- **Never** run `git init` anywhere — the root is already the framework repo, harnesses are
  folders within it, and content repos are *cloned*, never initialised. The one sanctioned
  initialiser is the `create-agentic-workspace` installer (snapshot/degit mode, **root repo
  only**); even the `/setup` onboarding never inits a content repo — it creates the remote
  (`gh`/`glab`) and lets `scripts/bootstrap` clone it.
- Never stage or commit across repo boundaries in a single commit; framework changes commit to
  the root repo, content changes to `product-context` / `product-codebase`.
- `scripts/doctor` exists to catch nesting accidents and stray `.git` dirs — run it if
  anything looks off.

## Commits

- Conventional Commits: `type(scope): summary` (`feat` `fix` `docs` `chore` `refactor`
  `test` `build` `ci`), imperative, ≤ 72-char subject. The `/commit` command helps.
- Reference the driving `SPEC-<area>-<n>` in the body when a spec drove the change.
- **Framework changes carry their docs.** `docs/playbook/` is the user manual; any change to
  user-facing behaviour (a script, a slash command, a hook, a gate, a flow) updates the affected
  playbook chapter(s) in the same commit — ch.7 (daily use) and ch.11 (reference tables/FAQ) are
  the usual suspects. No tool checks prose drift; the author owes it.

## Write-scope is real

Each role may write only to its designated target(s). Reading the product context is
broad; writing it is narrow and role-scoped. If you need to write somewhere your role
can't, that is a signal to **switch roles** — not to widen your own scope.

Enforcement is layered: the agent tool permissions gate Write/Edit, and a **git pre-commit
hook** in each content repo re-checks every staged path against the role's scopes manifest —
shell writes (redirects, scripts) do not bypass it. A blocked commit means switch roles or
file a handoff, never `--no-verify` (that escape is for humans, whose direct commits — e.g.
ADRs into `decisions/` — are advised, not blocked).

## Secrets & tools

- Never print, log, or commit tokens. `.env` and `.audit/` are off-limits to commits.
- MCP servers are scoped **per harness** via each role's agent adapters
  (`adapters/claude/mcp.json`, `adapters/codex/config.toml`), both of which launch the
  shared `scripts/mcp/*` wrappers; credentials come from environment variables, never literals.
- Prefer **local** MCP servers for anything touching sensitive client data — a remote
  MCP server is data egress, which matters on regulated accounts.

## Audit

Every tool-use is logged by the base audit hook to `.audit/agent-actions.log`. This is
inherited; no role opts out. (Claude surface — codex does not yet load project-scope hooks,
so its trail is approvals + git history; see `harnesses/CODEX-PORT.md` gap 4.)

## Alerts

Chiptune cues (base hook `harnesses/base/hooks/play-alert.sh`, inherited by every role) fire in the
Claude surface so you can look away while it works:

- **coin** — Claude needs you: a multiple-choice question, a permission prompt, an MCP elicitation,
  or a background agent waiting on input.
- **1-up** — a turn finished.
- **aw** — something errored: a tool failed, or the turn ended on an error.
- **bump** — an action was blocked (a permission / scope denial).
- **power-up** — a background agent / subagent finished.

Claude-only (these are Claude-interactive events; codex is not wired). **Toggle at runtime with
`/audio off` and `/audio on`** (`/audio status` reports state) — this sets a git-ignored,
per-workspace flag (`.audit/sound-muted`, written by `hooks/sound-alerts.sh`) that `play-alert.sh`
checks. For a hard mute in CI/headless runs set `HARNESS_SOUND_ALERTS=0`, which always wins until
unset. Tones are generated locally by `hooks/sounds/generate.py` (no external assets, no
copyright); re-run it only to re-tune.

**Output device & volume (macOS).** By default cues follow the system output — so they move to your
earphones with everything else. **`/audio device <name>`** pins them to a specific output device (e.g.
the built-in speakers) so they keep playing there even while system audio is on your earphones;
`play-alert.sh` routes the cue through `ffmpeg`'s audiotoolbox output device (per-stream, does *not*
change the system default), resolving the device name fresh each cue and falling back to the normal
player if it's unavailable. `/audio devices` lists devices, `/audio device off` clears the pin. Because
a pinned device isn't the system default the Mac volume keys can't reach it, so **`/audio volume
<0-100>`** sets the cue level. Needs `ffmpeg` (`brew install ffmpeg`); macOS only. The `.audit/sound-device`
and `.audit/sound-volume` flags are per-workspace; the `HARNESS_SOUND_DEVICE` / `HARNESS_SOUND_VOLUME`
env vars are durable defaults that a `/audio` flag overrides.

## Cross-cutting modes (carried into every role)

Several ported modes ride above the role split; their skills live canonically in
`harnesses/base/skills/` (handoff's surface is instead a command + CLI) and are composed into the
workspace root together with the active role's skills by `scripts/harness use` (the same way the
audit hook is carried), so they are available whichever role — and whichever agent — is active:

- **design-lint** — cross-role health check over the product context (orphans, staleness,
  traceability gaps, principle drift). **Advisory**: it reports by severity and never auto-fixes.
- **design-conformance** — material lint across both planes: specs *reference* the token/Figma SSOT,
  code *uses* the token var. Two toolchain-free canaries report via design-lint; a stack-coupled gate
  (`lint:design`) blocks CI in each UI codebase. **Reference not mirror**, enforced.
- **design-query** — natural-language Q&A across the `product-context` corpus, reconciled onto
  the compiled knowledge graph (`scripts/graph-compile`, vocabulary in
  `harnesses/base/GRAPH-SCHEMA.md`) rather than a parallel wiki.
- **workflow-update** — edits a role's `process/` chapter and propagates the change to that
  role's `skills/`, role `CLAUDE.md`, and the trigger-eval fixtures
  (`scripts/evals/fixtures/triggers.jsonl`). Control-plane maintenance.
- **grilling** — recommendation-bearing interrogation of a plan, decision, or idea: walk the
  decision tree dependency-ordered, ONE question per turn, every question paired with a
  recommended answer (the "never a bare question" rule made operational), act only after
  confirmed shared understanding. Facts are looked up; decisions are put to the human. Writes
  nothing.
- **quality-loop** — the ISO 5055 loop over the framework's OWN executable surface
  (`scripts/` + `harnesses/*/hooks/`): `scripts/quality-gate` measures CWE-catalogued
  weaknesses by quality characteristic (Security, Reliability, Performance Efficiency,
  Maintainability); the loop is scan → fix or reasoned-waive → re-scan until the armed
  gate is green. Control-plane maintenance; mapping in `docs/ISO-5055.md`. Product code
  is out of scope here — it has its own **provisioned** gate (`audit:code` + the mapping
  manifest, via the Develop `quality-conformance` skill) beside `lint:design`, and the Develop
  `code-reviewer` reviews it against the same four characteristics; product findings are
  Develop's to fix (other roles file `/handoff`).
- **handoff** — durable **any-role → any-role** queue for work a session finds but does not own.
  File it (`/handoff`, or `scripts/handoff file`) instead of switching roles mid-task; the owning
  role sees it on its next `harness use`. Command-backed (surface is a command + CLI, not a skill);
  writes only the active role's own content-repo `handoffs/`. Two kinds: **`action`** (default —
  work the owner must do; counted, drives the nudge) and **`--kind context`** (advisory — a decision
  or constraint to weigh when next working that area; listed separately, never counted). **Decisions
  fan out as `context` the moment they are recorded**, to every role they constrain.
  SSOT: `harnesses/base/process/01-handoff.md`.

## Design non-negotiables (inherited by every role)

The ported design method carries cross-industry rules every role honours:

- **Tech- and UI-agnostic** journeys and stories — no screen names, no button labels.
- **Accessibility built in, not bolted on** — WCAG AA minimum; keyboard-operable; contrast-compliant.
- **Every decision traces back** to a persona, a requirement, or a principle — flag the gap,
  don't invent grounding.
- **Retire, don't delete** — an artefact with incoming references is marked retired (frontmatter
  `status:`, a `[retired]` heading, or a registry row), never deleted, never ID-reused.
- **Staleness is visible** — every output carries a provenance header
  (`<!-- artifact: … | mode: … | updated: … | evidence: …@vN -->`); re-processing updates the delta.
- **Stable IDs** (`PER-/DS-/BR-/RF-/GP-/PA-/STU-`) are method scaffolding that lives *under* the
  workspace's `SPEC-<area>-<n>` / `ADR-<n>` chain — a canvas brief is spec-shaped and carries a `SPEC-` ID.
- **Cross-cutting concerns attach by reference, not copy.** They live in **registers** (`BR` rules,
  `EXC` exceptions, `INT` integrations, `DF` data-flows, plus `NOTIF` / `SCR` / `FLD`) and hang off the
  UI-agnostic story spine by **foreign key** — reference not copy, retire not delete, `[[wikilink]]` overlay.
- **Reference the SSOT, never mirror — linted, both planes.** A spec *references* the token / Figma
  frame; code *uses* the token var. Each plane carries a material-conformance canary
  (`scripts/sync-spec-conformance`, `scripts/sync-token-conformance`), folded into `design-lint`; every UI
  codebase carries the blocking gate (`lint:design`, inside `audit:frontend`). The allowlist *is* the
  generated token output — "must be a token var", never hand-authored. `var(--token, <fallback>)` and `0`
  are exempt. The `design-conformance` skill encodes the objectives; `doctor` asserts presence.
- **The graph is a cache, never a source.** `scripts/graph-compile` derives
  `product-context/.graph/graph.json` (typed) and `.clawvault/graph-index.json` (projection) from the
  markdown; both are git-ignored and rebuilt at session start. Never hand-edit or cite them as
  authority — when the graph and the markdown disagree, the markdown wins. Vocabulary:
  `harnesses/base/GRAPH-SCHEMA.md`. The general form of the rule: **live-query** what a richer
  tool owns (Figma, the language server, the database schema); **derive-and-cache** what no tool
  owns (this graph — staleness-checked, rebuilt at session start); **commit only what cannot be
  re-derived** — decisions and measurements (ADRs, handoff records, parity ledgers, sprint
  freezes). Never store what you can derive; never derive what records a decision.
