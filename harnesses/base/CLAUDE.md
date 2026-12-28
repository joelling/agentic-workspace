# House rules (every role inherits these)

This file is composed into the workspace-root `CLAUDE.md` before the active role's brain.
Role harnesses override these defaults rather than restating them.

## Writing standard

Everything you produce follows the house writing standard in
`harnesses/base/output-styles/plain.md`: replies in chat, documents, commit messages, code
comments, and artifacts written by subagents. On the Claude surface it loads as the active
output style; on Codex it is inlined into `AGENTS.md`. Two of its rules apply to every
sentence: split a sentence that runs past roughly 30 words, and use at most one em-dash per
paragraph.

## What you are operating in

A workspace holding three separate git repositories.

The root directory is the framework repository, the forkable template. It tracks
`harnesses/` and `scripts/`. Those files configure how the agent behaves, and together they
are called the **control plane**.

Two content repositories sit beside it, cloned in and git-ignored by the root:

- `product-context/` holds information and guidance: research, requirements, specs, and
  design rationale.
- `product-codebase/` holds code.

Those two together are the **context plane**. `scripts/doctor` asserts that no others exist,
and that no `.git` directory is nested inside a harness.

Code lives only in `product-codebase`. Never copy application code into
`product-context`, including compiled design-token values in DTCG, CSS, Tailwind or
JavaScript form. The two planes inform each other but must not overlap. A value that can
live in code lives in code and nowhere else.

One exception: Design's coded validation prototype, under `product-context/design/prototype/`.
It is throwaway code that tests the experience. `product-codebase` never imports it, and it
never becomes the production build.

### Reference the richer SSOT; never mirror it

**SSOT** means single source of truth: the one place a given fact is authoritative. Point at
it rather than copying its values.

A more capable tool usually owns a given piece of truth already. Token values live in code.
UI definition lives in Figma: layout, visual language, and component structure. Markdown in
`product-context/` should name that source and stop there.

Name a token by its token name. Name a Figma frame by its canonical frame name and file id,
which the figma-console MCP resolves live. Keep in markdown only what those tools cannot
hold: intent, rationale, behaviour, acceptance criteria, and traceability.

A copied value goes stale as its original moves; a reference always resolves to the current
value.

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

Sometimes the work you find belongs to another role. Do not switch roles mid-task, and do not
simply mention it in passing. **Write-scope** below says when to make the change with the
human's approval and when to file a handoff.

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
  ones. Where a chapter quotes a harness file verbatim, update the quote too.
  `scripts/prose-lint` reports register drift over the corpus; the content stays the
  author's responsibility.

## Write-scope

**Write-scope** is the set of paths a role is allowed to write to. Each role has its own,
and they are deliberately narrow. Reading the product context is unrestricted; writing it
is not.

| The path | What you do |
|---|---|
| Your role's own files | Write them. |
| Another role's existing file, where the current task needs it changed | Make a **cross-role write**, below. |
| New artefacts or substantial work for another role | File a handoff and carry on. |
| `product-context/decisions/` | A cross-role write, and only for a decision the human made. Propose any other. |
| `product-context/process/`, and files no role owns, such as `INDEX.md` | Leave them to humans and scripts. |

A **cross-role write** is an amendment to another role's file that a human approves:

1. Run `scripts/cross-role check <path>`. It names the owner and the rules to read. Read them,
   because the owner's rules are not loaded in your session.
2. Show the human the change and the reason, and get their approval. Where nobody can answer, as
   in a sub-agent or an unattended run, file a handoff instead.
3. Edit the file. If the meaning of an approved artefact changes, set it back to `status: draft`.
   Only a human approves it again, and they may do so in the same conversation.
4. Run `scripts/cross-role commit -m "<subject>" --why "<reason>" [--ref IDs] <path>`. It commits
   only those paths, labels the commit and files a `context` handoff to the owner.

If the human declines, file a handoff. Never switch roles to get around a block: the new role's
rules and tools load only when a session starts. Switch when the human wants to work as that role.

Decision records follow two more rules. Recording a decision nobody made fabricates one, so the
human must have made it and approved the wording. A settled record is never rewritten: a new ADR
supersedes it.

Two layers enforce all this. The agent's tool permissions prompt or block on Write and Edit. A git
pre-commit hook in each content repository then re-checks every staged path against the role's
scopes manifest, so writes made through the shell do not slip past.

A blocked commit names the route to take. Never `--no-verify`, never unset `CLAUDECODE` or point
`core.hooksPath` elsewhere, and never set `AW_CROSS_ROLE_COMMIT` yourself; every role's permissions
deny those commands. The hook only advises a human who commits directly.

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

A base hook plays short sound cues on Claude-surface events, such as a question for the human
or a finished turn, so the human can look away. `/audio on`, `/audio off` and `/audio status`
control them; playbook chapter 7 has the detail.

## Cross-cutting modes (carried into every role)

The base skills (`design-lint`, `design-conformance`, `design-query`, `grilling`,
`quality-loop`, `workflow-update`) are composed into every role. Their descriptions say when to
use each. A finding in product code is Develop's to fix; **Write-scope** above says how.

**Handoff** is the durable queue for work a session finds but does not own. Any role can file
to any role with `/handoff` or `scripts/handoff file`. An `action` handoff (the default) is work the owner must do and drives the reminder. A `context`
handoff (`--kind context`) is advisory and never counted. When you record a decision, file it
as `context` to every role it constrains. File when the other role's existing work becomes
wrong or lacks something it must add, and not when the graph would surface the change anyway.
The full specification is `harnesses/base/process/01-handoff.md`.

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
  token or the Figma frame; code uses the token variable. In UI codebases a hardcoded value
  fails the build through `lint:design`. The `design-conformance` skill holds the checks, the
  exemptions and the gate setup.

- The knowledge graph is a cache, and the markdown is the source. `scripts/graph-compile`
  derives the typed `product-context/.graph/graph.json` and its projection at
  `.clawvault/graph-index.json` from the markdown. Both are git-ignored and rebuilt at
  Claude session start. Never hand-edit them and never cite them as authority. Where the graph and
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
