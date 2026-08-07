# Base harness — house rules (inherited by every role)

This file is composed into the workspace-root `CLAUDE.md` before the active role's brain.
Role harnesses override these defaults rather than restating them.

## How to write

This applies to everything you produce: replies in chat, documents, commit messages, and
code comments.

Write the way a careful colleague explains something to a peer who is competent but new to
this project. State the point first, then support it.

Three rules you can check:

1. If a sentence runs past roughly 30 words, split it.
2. Use at most one em-dash per paragraph. A comma, a colon, or a full stop is usually better.
3. Define a coined term the first time you use it, in an ordinary sentence of its own. Not
   inside a parenthesis, and not in an aside. The exception is a term another file already
   owns the definition of: reference that file instead of restating it, so the definition
   has one home.

Prefer a plain statement to a memorable one.
"Point at the source of truth rather than copying its values" is more useful than
"reference not copy", because the reader can act on it without decoding it first. An epigram that needs a paragraph of explanation afterwards
has saved nobody anything.

One exception. Some short phrases are defined terms that other files cite by name, such as
"never a bare question" or "toolchain-free canary". Keep the term and put a plain definition
beside it. Renaming it silently breaks whatever cites it.

Frame instructions positively where the wording is yours to choose: describe the behaviour
you want rather than listing what to avoid. This governs phrasing only. It is not a licence
to soften an existing prohibition. Where a rule says never, it still says never.

Match length to what the task needs. Cover the substance and then stop. Do not pad with
restated summaries, and do not compress two ideas into one clause to save a line.

## What you are operating in

A workspace holding three separate git repositories, not a single application.

The root directory is the framework repository, the forkable template. It tracks
`harnesses/` and `scripts/`. Those files configure how the agent behaves, and together they
are called the **control plane**.

Two content repositories sit beside it, cloned in and git-ignored by the root:

- `product-context/` holds information and guidance: research, requirements, specs, and
  design rationale.
- `product-codebase/` holds code.

Those two together are the **context plane**. `scripts/doctor` asserts that no others exist,
and that no `.git` directory is nested inside a harness.

**Code lives only in `product-codebase`.** Never copy application code into
`product-context`, including compiled design-token values in DTCG, CSS, Tailwind or
JavaScript form. The two planes inform each other but must not overlap. A value that can
live in code lives in code and nowhere else.

### Reference the richer SSOT; never mirror it

**SSOT** means single source of truth: the one place a given fact is authoritative. Point at
it rather than copying its values.

A more capable tool usually owns a given piece of truth already. Token values live in code.
UI definition lives in Figma: layout, visual language, and component structure. Markdown in
`product-context/` should name that source and stop there.

Name a token by its token name. Name a Figma frame by its canonical frame name and file id,
which the figma-console MCP resolves live. Keep in markdown only what those tools cannot
hold: intent, rationale, behaviour, acceptance criteria, and traceability.

A copied value drifts away from its original. A reference does not.

## Read before you write

1. Read `product-context/INDEX.md` first. It maps what lives where.
2. Ground every output in something traceable. A requirement traces to research, a spec to a
   requirement, and code to a spec.
3. Where that grounding does not exist, flag the gap. Say so explicitly and carry on without
   it. Do not invent it to fill the hole.

## Clarify before you act

Before acting, raise anything missing, anything that conflicts, and any new consequence a
decision would create. Pair each of these with a recommendation. **Never a bare question**:
the human should be choosing between options you have set out, not answering an open prompt.

When a decision creates a new consequence, name it rather than implementing it silently.

Sometimes the work you find belongs to a part of the repo your role cannot write to. Do not
switch roles mid-task, and do not simply mention it in passing. File a handoff with
`/handoff` or `scripts/handoff file`, then carry on with what you were doing. The owning
role picks it up on its next `scripts/harness use`. The handoff mode is described below.

## Repo isolation

This is the easiest mistake to make here and the most disruptive to undo.

- Work on one repository at a time. Use `git -C <path>`, or `cd` into it first.
- Never run `git init`. The root is already the framework repository, harnesses are folders
  inside it, and content repositories are cloned rather than created. The only sanctioned
  initialiser is the `create-agentic-workspace` installer, in snapshot (degit) mode, for the
  root repository only. Even `/setup` does not initialise a content repository: it creates the
  remote with `gh` or `glab` and lets `scripts/bootstrap` clone it.
- Never stage or commit across repository boundaries in one commit. Framework changes go to
  the root repository. Content changes go to `product-context` or `product-codebase`.
- Run `scripts/doctor` if anything looks wrong. It catches nesting accidents and stray
  `.git` directories.

## Commits

- Use Conventional Commits: `type(scope): summary`, imperative mood, 72 characters or fewer
  in the subject. The types are `feat`, `fix`, `docs`, `chore`, `refactor`, `test`, `build`
  and `ci`. The `/commit` command helps.
- Name the driving `SPEC-<area>-<n>` in the body when a spec prompted the change.
- Framework changes carry their documentation. `docs/playbook/` is the user manual. Any
  change to behaviour a user can see, such as a script, a slash command, a hook, a gate or a
  flow, updates the affected playbook chapters in the same commit. Chapter 7 covers daily
  use and chapter 11 holds the reference tables and the FAQ, so those two are usually the
  ones. Where a chapter quotes a harness file verbatim, update the quote too. No tool checks
  for prose drift, so the author is responsible for it.

## Write-scope

**Write-scope** is the set of paths a role is allowed to write to. Each role has its own,
and they are deliberately narrow. Reading the product context is unrestricted; writing it
is not.

If you need to write outside your scope, that is the signal to switch roles. Do not widen
your own.

Two layers enforce this. The agent's tool permissions gate Write and Edit. A git pre-commit
hook in each content repository then re-checks every staged path against the role's scopes
manifest, so writes made through the shell, such as redirects or scripts, do not slip past.

A blocked commit means switch roles or file a handoff. Never `--no-verify`. That escape
exists for humans committing directly, for example when adding an ADR to `decisions/`, where
the rule is advice rather than a gate.

## Secrets and tools

- Never print, log, or commit tokens. Never commit `.env` or `.audit/`.
- Each role scopes its own MCP servers through its agent adapters,
  `adapters/claude/mcp.json` and `adapters/codex/config.toml`. Both launch the shared
  wrappers in `scripts/mcp/`. Credentials come from environment variables, never from
  literals in the config.
- Prefer a local MCP server for anything touching sensitive client data. A remote MCP server
  sends that data off the machine, which matters on regulated accounts.

## Audit

The base audit hook logs every tool use to `.audit/agent-actions.log`. Every role inherits
this and none may opt out.

This covers the Claude surface only. Codex does not yet load project-scope hooks, so its
trail is the approval prompts plus git history. See gap 4 in `harnesses/CODEX-PORT.md`.

## Alerts

Chiptune cues let you look away while the agent works. The base hook
`harnesses/base/hooks/play-alert.sh` plays them and every role inherits it. These fire on
the Claude surface only, because they signal Claude-interactive events; codex is not wired
for them.

- **coin** — Claude needs you: a multiple-choice question, a permission prompt, an MCP
  elicitation, or a background agent waiting on input.
- **1-up** — a turn finished.
- **aw** — something errored: a tool failed, or the turn ended on an error.
- **bump** — an action was blocked by a permission or scope denial.
- **power-up** — a background agent or subagent finished.

Turn them off with `/audio off` and on with `/audio on`. `/audio status` reports the current
state. `hooks/sound-alerts.sh` writes a git-ignored, per-workspace flag at
`.audit/sound-muted`, which `play-alert.sh` reads. To mute in CI or headless runs, set
`HARNESS_SOUND_ALERTS=0`; that overrides the flag until you unset it.

Tones are generated locally by `hooks/sounds/generate.py`, so there are no external assets
and no copyright question. Re-run it only if you want to re-tune them.

On macOS you can also pin the cues to one output device and set their volume, using
`/audio device`, `/audio devices` and `/audio volume`. The `HARNESS_SOUND_DEVICE` and
`HARNESS_SOUND_VOLUME` environment variables set durable defaults that a `/audio` flag then
overrides. Chapter 7 of the playbook carries the detail.

## Cross-cutting modes (carried into every role)

Some modes apply in every role rather than belonging to one. Their skills live in
`harnesses/base/skills/`, except handoff, whose surface is a command and a CLI.
`scripts/harness use` composes them into the workspace root alongside the active role's own
skills, the same way it carries the audit hook. They are available whichever role and
whichever agent is active.

- **design-lint** checks the health of the product context across roles: orphaned artefacts,
  staleness, gaps in traceability, and drift from stated principles. It reports findings by
  severity and never fixes anything itself.

- **design-conformance** checks that values are referenced rather than copied, in both
  planes. A spec should name the token or Figma frame; code should use the token variable.
  Two **toolchain-free canaries** report through design-lint. A canary here is a check that
  needs no build tooling, so it works before the blocking gate is installed. Canaries report;
  they never block. The blocking gate is `lint:design`, which is stack-specific and fails CI
  in each UI codebase.

- **design-query** answers natural-language questions across the `product-context` corpus.
  It reconciles answers onto the compiled knowledge graph built by `scripts/graph-compile`,
  rather than maintaining a separate wiki. The vocabulary is in
  `harnesses/base/GRAPH-SCHEMA.md`.

- **workflow-update** edits a role's `process/` chapter, then propagates that change to the
  role's `skills/`, its `CLAUDE.md`, and the trigger-eval fixtures at
  `scripts/evals/fixtures/triggers.jsonl`. This is control-plane maintenance.

- **grilling** interrogates a plan, decision, or idea before you commit to it. It walks the
  decision tree in dependency order, asks one question per turn, and pairs every question
  with a recommended answer, which is the "never a bare question" rule made operational.
  Facts get looked up; decisions get put to the human. It acts only once you have confirmed a
  shared understanding, and it writes nothing.

- **quality-loop** runs the ISO 5055 quality loop over the framework's own executable files,
  meaning `scripts/` and `harnesses/*/hooks/`. `scripts/quality-gate` measures CWE-catalogued
  weaknesses across four characteristics: Security, Reliability, Performance Efficiency, and
  Maintainability. The loop is scan, then fix or waive with a stated reason, then scan again
  until the gate passes. The gate is **armed**, meaning it fails the build rather than only
  warning. The mapping is in `docs/ISO-5055.md`.

  Product code is out of scope here. It has its own provisioned gate: `audit:code` plus the
  mapping manifest, set up by the Develop role's `quality-conformance` skill and sitting
  alongside `lint:design`. The Develop
  `code-reviewer` reviews product code against those same four characteristics. Develop
  fixes what these find; other roles file a handoff.

- **handoff** is a durable queue for work a session finds but does not own. Any role can
  file to any role. Use `/handoff` or `scripts/handoff file` instead of switching roles
  mid-task, and the owning role sees it on its next `harness use`. It writes only to the
  active role's own `handoffs/` directory in its content repository.

  There are two kinds. An `action` handoff, the default, is work the owner must do; these
  are counted and drive the reminder. A `context` handoff, filed with `--kind context`, is
  advisory: a decision or constraint to weigh when next working in that area. These are
  listed separately and never counted.

  When you record a decision, file it as `context` to every role it constrains, at the
  moment you record it. The full specification is `harnesses/base/process/01-handoff.md`.

## Design non-negotiables (inherited by every role)

The design method this framework ports carries rules that hold across industries. These are
non-negotiable: a role may not trade one away for convenience.

- Journeys and stories stay independent of technology and user interface. No screen names,
  no button labels.

- Accessibility is part of the design from the start. WCAG AA is the minimum: keyboard
  operable, and contrast compliant.

- Every decision traces back to a persona, a requirement, or a principle. Where that
  grounding is missing, say so rather than inventing it.

- Retire artefacts instead of deleting them. An artefact that other artefacts still
  reference gets marked as retired, through frontmatter `status:`, a `[retired]` heading, or
  a row in a registry. It is never deleted, and its ID is never reused.

- Every output carries a provenance header, which is what makes staleness visible:
  `<!-- artifact: … | mode: … | updated: … | evidence: …@vN -->`. Re-processing updates it.

- Stable IDs such as `PER-`, `DS-`, `BR-`, `RF-`, `GP-`, `PA-` and `STU-` are method
  scaffolding. They sit underneath the workspace's own `SPEC-<area>-<n>` and `ADR-<n>`
  chain. A canvas brief is a kind of spec and so carries a `SPEC-` ID.

- Cross-cutting concerns attach by reference. They live in registers: `BR` for business
  rules, `EXC` for exceptions, `INT` for integrations, `DF` for data flows, plus `NOTIF`,
  `SCR` and `FLD`. The **story spine** is the ordered set of user stories, kept independent
  of any user interface. Each register entry hangs off it by its ID, the way a foreign key
  points at a row in another table. Reference them rather than copying them, retire them
  rather than deleting them, and let `[[wikilink]]` provide the overlay.

- Specs reference the source of truth, code uses it, and both are checked. A spec names the
  token or the Figma frame. Code uses the token variable.
  `scripts/sync-spec-conformance` reports specs that write out a value instead of naming its
  token, and `scripts/sync-token-conformance` reports code that hardcodes a value. Both
  report through design-lint.

  In UI codebases the same rule is a build failure rather than a warning, enforced by
  `lint:design` inside `audit:frontend`. The allowlist is the generated token output itself,
  not a list derived from it and then edited by hand. Two things are exempt.
  `var(--token, <fallback>)` is exempt because the fallback is a safety net rather than a
  hardcoded choice. Plain `0` is exempt because it has no token. The `design-conformance` skill holds the detail, and
  `doctor` checks that the pieces are present.

- The knowledge graph is a cache, and the markdown is the source. `scripts/graph-compile`
  derives `product-context/.graph/graph.json`, which is typed, and its projection at
  `.clawvault/graph-index.json`, from the markdown. Both are git-ignored and rebuilt at
  session start. Never hand-edit them and never cite them as authority. Where the graph and
  the markdown disagree, the markdown is right. The vocabulary is in
  `harnesses/base/GRAPH-SCHEMA.md`.

  The general rule about where truth lives has three parts. Query a richer tool live for
  what it owns, such as Figma, the language server, or the database schema. Derive and cache
  what no tool owns, such as this graph, checking it for staleness and rebuilding it each
  session. Commit only what cannot be re-derived, which means decisions and measurements:
  ADRs, handoff records, parity ledgers, and sprint freezes.

  That rule cuts both ways. Never store what you can derive, and never derive what records a
  decision. Generating an ADR or a handoff record from other data would fabricate a decision
  nobody made.
