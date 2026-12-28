# Architecture — why this workspace is built the way it is

> This explains the *framework's* design decisions. It is not the same file as your product's
> `product-context/specs/ARCHITECTURE.md`, which describes the architecture of the thing you
> are building. This one describes the workshop; that one describes the product.

This document is written for both audiences at once: if you build software, the technical
terms are all here; if you don't, each one is introduced with a plain-language meaning the
first time it appears.

---

## 1. What this is

A workspace that lets an AI coding agent work on a product the way a disciplined team would:
research before requirements, requirements before specifications, specifications before code.
The agent doesn't get one giant "build my product" prompt — it works through the same
professional stages a good product team does, and it leaves an auditable paper trail from
every line of code back to the evidence that justified it.

## 2. Two planes, three repositories

The workspace separates *how the agent works* from *what it works on*:

- **Control plane — `agentic-workspace` (this repository).** The shared, forkable framework:
  the role definitions, skills, scripts, and guardrails. "Forkable" means you take your own
  copy but stay connected to the original, so improvements flow both ways.
- **Context plane — your two private repositories.** `product-context` is your knowledge base
  (research, requirements, specs — all as plain markdown text files, readable as an
  [Obsidian](https://obsidian.md) vault). `product-codebase` is your code.

Why the separation? Your knowledge and code stay private and yours; the method is shared and
improves upstream. And because the framework never contains your content, updating one never
risks the other.

## 3. Roles and the double diamond

The agent always wears exactly one hat: **Discovery** (research), **Definition**
(requirements), **Design** (specifications), or **Develop** (code) — the classic
"double diamond" of problem-finding then solution-building.

The mechanism that keeps this honest is **write-scope asymmetry**: each role may *read*
almost everything but freely *write* only its own territory, enforced by the harness's permission
rules (not by trust). Changing another role's file takes a human's approval, a separate labelled
commit and a note to the owner (`scripts/cross-role`). If code disagrees with a spec, the agent
amends the spec that way rather than silently diverging. That asymmetry is what makes the chain
*research → requirement → spec → code* trustworthy: no link can be edited unseen by the role that
merely consumes it.

## 4. Why everything is markdown in git

Every artefact is a plain-text markdown file, version-controlled in git ("tracked changes"
for entire folders: every change is recorded, reviewable, and reversible, with an approval
step before anything merges).

- **Everything can read it** — the agent, any text editor, GitHub, Obsidian. No exports, no
  vendor lock-in.
- **Git is the memory** — history, side-by-side diffs of any change, branches to try ideas,
  and pull-request review gates where a human approves before a change lands.
- **One source of truth** — the house rule "reference the richer SSOT, never mirror it"
  (SSOT = *single source of truth*, the one copy everyone trusts). Token values live in code;
  UI definition lives in Figma; the markdown points at them and keeps only what those tools
  can't hold: intent, rationale, acceptance criteria, traceability.

## 5. The knowledge graph

### It already existed — implicitly

Every artefact carries a stable ID (`DS-012` a story, `BR-04` a business rule, `SCR-001` a
screen…), and artefacts reference each other by those IDs. In graph terms — a *graph* being
just things (nodes) plus relationships between them (edges) — the vault has always been a
knowledge graph. The problem was that the graph was *latent*: every tool re-derived it with
its own fragile text-matching, edges carried no type, and nothing checked that references
actually pointed at something.

### The decision: compile it, don't store it elsewhere

`scripts/graph-compile` reads the whole vault and writes the graph out as a derived file,
`product-context/.graph/graph.json`: typed nodes, typed edges (`depends-on`, `renders-on`,
`cites`, …), and a diagnostics list (dangling references, drift between an ID and its
`[[wikilink]]` twin, citations of retired artefacts). The same run also writes the untyped
ClawVault projection (`product-context/.clawvault/graph-index.json`) and rewrites the generated
block of `product-context/INDEX.md`. Think of it as a **search index** or a
**compiled binary**: the markdown is the source nobody bypasses; the graph file is a build
artefact nobody edits, rebuilt from scratch in seconds. It is deliberately *not* committed to
git — a derived file in version control invites hand-edits and drift.

Why not a real graph database (Neo4j and friends)? Those are best in class when the graph
*is* the primary, live data — millions of relationships, many concurrent writers. Here the
primary data is markdown in git, so a database could only ever be a **copy**, and two copies
of the same knowledge means a synchronization job forever. This workspace has the scar to
prove it: an earlier parallel wiki index was retired for exactly that drift, leaving the rule
*"the artefact IS the node."* A database would also break everything file-native — the
role permissions, git review, Obsidian, the fork-and-go install — for query power that a
few-thousand-node graph simply doesn't need.

### What auto-build does

A session-start hook (a small command the harness runs automatically when the agent boots)
recompiles the graph, so every session begins with a fresh index and a fresh generated
summary block inside `product-context/INDEX.md` — the map the agent reads first. Nobody has
to remember anything. The vocabulary of node and edge types lives in
[`harnesses/base/GRAPH-SCHEMA.md`](harnesses/base/GRAPH-SCHEMA.md); `graph-compile` is the
only tool allowed to parse graph structure out of the markdown, so a convention change now
touches one parser instead of five.

## 6. How it grows

The graph layer ratchets up as the corpus grows — each stage adopted only when its threshold
bites, never speculatively:

| Stage | Roughly | What turns on |
|---|---|---|
| 0 | < 100 notes | one compiler, typed index, auto-build, everything advisory |
| 1 **(built — arms itself)** | 100–500 notes | `doctor` starts *failing* on broken references and the `/spec-now` freeze gate refuses to ratify a slice with dangling edges — both via `scripts/graph-gate`, which auto-arms at ≥ 100 notes (`AW_GRAPH_STRICT=1/0` forces/defers, always visibly in its status line) |
| 2 | 500–2,000 notes | incremental compilation; compiler-assisted synthesis pages to keep the agent's reading load flat; optional pre-commit checks |
| 3 | beyond, or multi-product | one graph per vault with a small cross-vault edge file; a local semantic-search index for raw research prose — the one corpus where ID lookup genuinely fails |

Equally important is what stays *off* the roadmap: an external graph database (see §5), and
GraphRAG-style summarization layers — the agent can already walk the typed graph and read the
actual artefacts with citations, which summaries would only blur. Enforcement follows the
same ladder — advisory report → `doctor` failure → freeze-gate refusal → opt-in pre-commit —
and strictness applies only where artefacts are canonical (`requirements/`, `specs/`), never
in drafting spaces like `inbox/`.

## 7. Canonical content + per-agent adapters (dual-agent harnesses)

The harnesses drive more than one CLI agent (Claude Code and OpenAI Codex CLI) without
duplicating the method. The split is **content vs. adapter**:

```
harnesses/<role>/
  ROLE.md · CLAUDE.md · process/ · skills/ · commands/ · agents/   ← canonical, ONE copy
  scopes                                                            ← canonical write-scope manifest
  adapters/
    claude/  settings.json · mcp.json          ← thin: permission globs, hooks wiring, MCP list
    codex/   config.toml · hooks.json          ← thin: sandbox/approvals, hooks wiring, MCP list
```

`scripts/harness use <role> [--agent claude|codex]` composes **both agent surfaces** at the
workspace root on every run: an assembled `.claude/` + `.mcp.json` + `CLAUDE.md` (via
`@`-imports) for Claude Code, and `.codex/` + `.agents/skills` + a generated `AGENTS.md`
(base and role brains inlined by concatenation; the volatile `product-context/INDEX.md` and
`product-codebase/CLAUDE.md` are directive-read, not inlined, so they can never go stale) for
Codex. Skills are agent-portable as-is — `name`/`description` frontmatter with progressive
disclosure works identically in both runtimes — so the root `.claude/skills` and
`.agents/skills` are the same base ∪ role symlink union.

**Composition replaces propagation.** The retired `sync-base` script used to copy base
skills/commands into every role because activation symlinked only the active role's tree.
Now activation assembles the union directly, so cross-cutting machinery exists exactly once
in `harnesses/base/` and cannot drift between roles.

**Write-scope has one source of truth, two working enforcement layers, and a stated limit.** Each role's `scopes`
manifest is canonical (precedence: exact-path allow > deny > ask > glob allow > default deny within
the content planes). Claude Code enforces it natively via the mirrored `Write(...)`/`Edit(...)` globs
in `adapters/claude/settings.json`; `harnesses/base/hooks/scope-guard.sh` (a PreToolUse hook)
enforces the same manifest wherever an agent runtime fires project hooks. Beneath both tool
layers, `harnesses/base/hooks/git-scope-guard.sh` — a pre-commit hook installed into each content
repo by `scripts/install-git-hooks` (run by `scripts/bootstrap`) — re-checks every **staged path**
against the manifest through the same shared matcher (`hooks/scope-lib.sh`), so a path allowed at
tool time is exactly a path allowed at commit time. The matcher resolves `..` segments and
ignores case before matching, so `product-codebase/../product-context/…` and
`Product-Context/…` (the same folder on macOS) meet the same rules. The commit is the one
chokepoint every runtime shares, so shell writes (redirects, `tee`, npm scripts) that slip past
the tool layer are caught when they are committed. It blocks **agent** sessions (detected by
environment: `CLAUDECODE` / `CODEX_SANDBOX`, or opt-in `AW_SCOPE_ENFORCE=1`) and only advises
**humans**, whose sanctioned flows — like committing an ADR into `decisions/`, which no role
owns — stay friction-free. `scripts/doctor` fails when the settings mirror drifts
(comparing the allow, ask and deny globs with the matching lines, so a glob moved from
one list to another is caught) or the git hook is missing, and also asserts adapter parity for MCP
server ids and hook wiring.

**An `ask` path is another role's file, or `decisions/`.** Claude Code prompts on the edit, because
an ask rule wins over any allow rule and still applies in auto mode. It prompts again on
`scripts/cross-role commit`, which catches a change made through the shell that never met the first
prompt. The pre-commit hook refuses an `ask` path from any other agent commit. The command also
refuses new artefacts, deletions, mixed owners and an approved artefact whose meaning changed but
whose status did not. The rule itself is in `harnesses/base/CLAUDE.md`, *Write-scope*.

**The limit.** These layers are guard-rails against an agent drifting out of its lane, not a
security boundary against one trying to escape. A git hook can be skipped and an environment
variable unset, so every Claude role also denies the common bypass commands: `git … --no-verify`,
`git commit -n`, `core.hooksPath` overrides, clearing `CLAUDECODE` (`env -u`, `env -i`, `unset`,
`CLAUDECODE=`), setting `AW_CROSS_ROLE_COMMIT` by hand, and `gh api` (which writes to the remote without a commit). Claude Code's own docs say such rules match the command
text Claude writes, not every way of invoking a program, so a determined workaround (a script
that runs git itself, for example) is still possible. Where the boundary must hold, run the
agent in Claude Code's sandbox, which enforces file access at the OS level.

**Mid-project agent swap** is `scripts/harness agent codex` — both surfaces are always
composed, so only the `.harness` record (`role agent`, consumed by the audit log) changes.
Project memory is the git-tracked content planes, never an agent's chat history.

**Honest degradations on Codex** (each mitigated, none hidden):

| Gap | Mitigation |
|---|---|
| No per-path write globs | `workspace-write` sandbox + git-layer pre-commit scope hook (both agents) + doctor parity |
| Project-scope hooks not loaded (user-level only, experimental flag, Bash tool only, no `SessionStart`) | `.codex/hooks.json` kept as parity-checked declared intent; enforcement lives in the git-layer hook; refresh graph/`AGENTS.md` via `harness use` — see `CODEX-PORT.md` gap 4 |
| Shell-redirect writes bypass tool-path checks | caught at commit time by the git-layer scope hook (both agents); approvals cover the working tree (gap partially exists on Claude too) |
| No subagent isolation | `agents/*.md` listed in `AGENTS.md` as read-and-follow playbooks |
| Command `allowed-tools` pre-authorization lost | commands surface as generated `cmd-<name>` skills; approvals prompt instead |
| `AGENTS.md` has no `@import` | stable brains inlined; volatile maps directive-read; `harness use`, `agent` and `refresh` regenerate it (nothing runs at Codex session start) |

Port dispositions per surface are recorded in `harnesses/CODEX-PORT.md`.

## 8. Design decisions at a glance

| Decision | Reason |
|---|---|
| Graph is **derived**, markdown is source | two sources of truth always drift; a cache can be deleted and rebuilt |
| Graph output is **git-ignored** | committed derived files invite hand-edits and merge conflicts; freeze-point snapshots (`SPRINT-<n>.md`) are the exception, pinned deliberately |
| **When graph and markdown disagree, the markdown wins** | the graph might be stale; the source can't be |
| One compiler, one schema file pair | convention changes touch one parser, not five |
| `snapshot-slice` **consumes** the compiled graph | sprint policy (what a build manifest pulls) runs over the compiler's typed edges — the last second parser retired; two closure walkers can no longer disagree at the freeze gate |
| `plan-tasks` consumes it too; only the **frozen manifest** is read as a file | build-order inputs (acceptance criteria, needs-creation flags, frame pointer) are spec-node attrs from the compiler, so no second spec parser exists. The manifest is the deliberate exception: a freeze is a pinned decision record, and reading its closure from the live graph would defeat the freeze |
| `mentions` fallback edge type | unmodeled prose degrades to an untyped edge, never to an invisible one |
| Dual representation (`DS-017` + `[[DS-017]]`) is now machine-checked | plain ID feeds scripts, wikilink feeds Obsidian; drift between them was previously undetectable |
| Strictness only in `requirements/` and `specs/`, only at gates | drafting must stay cheap; correctness is enforced where artefacts become canonical |
| Fixture vault as a permanent regression test | the compiler is the single point of parsing; a golden test keeps it honest |
