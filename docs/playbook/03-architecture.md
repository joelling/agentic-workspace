<!-- artifact: playbook ch.03 | mode: enablement | updated: 2026-10-23 | evidence: scripts/harness, scripts/doctor, scripts/snapshot-slice, scripts/graph-compile, harnesses/base/GRAPH-SCHEMA.md, ARCHITECTURE.md, CLAUDE.root.template.md, harnesses/*/adapters/*, harnesses/*/scopes -->

# 3 · Architecture Deep-Dive

← [Why it's built this way](02-why-it-exists.md) · [Index](00-index.md) · next → [Onboarding](04-onboarding.md)

This chapter explains the machinery: how three repos stay isolated, how a role is composed at
activation, how write-scope is enforced, how the corpus becomes a graph, and how a sprint is
computed. It is the "how the theses in [Chapter 2](02-why-it-exists.md) are actually delivered"
chapter.

## Topology: three repos, one wall

```
agentic-workspace/              ← THIS repo (the shared framework you fork)
├── harnesses/                  ← control plane — edit & PR back upstream
│   ├── base/                   ← shared machinery + cross-cutting skills every role inherits
│   ├── discovery/ definition/ design/ develop/   ← each: CLAUDE.md · ROLE.md · process/ · skills/ · adapters/
├── scripts/                    ← harness · doctor · bootstrap · mcp/* · sync-* · graph-compile · snapshot-slice
├── workspace.manifest.yaml     ← template; copy → .local and point at YOUR repos
├── CLAUDE.root.template.md     ← how the root context is composed on each switch
├── .env.example  ·  README.md
│   ── git-ignored, yours, brought in at runtime ──
├── product-context/            ← YOUR knowledge base (research → requirements → specs)
└── product-codebase/           ← YOUR code
```
— [`README.md`](../../README.md#topology)

**Three repos may be present**: the framework root, `product-context`, and `product-codebase`. The
base rules call repo confusion "the most dangerous mistake" and give three hard rules:

- Operate on one repo at a time with `git -C <path>` or by `cd`-ing into it.
- **Never** run `git init` anywhere — the root is already the framework repo, harnesses are folders
  within it, and content repos are *cloned*, never initialised.
- Never stage or commit across repo boundaries in a single commit.
  ([`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md))

`scripts/doctor` actively hunts for violations of this — see *Invariants* below.

## Composition: how a role is activated ("Pattern A")

Role switching is not a build step; it is symlinks plus text generation.
`scripts/harness use <role> [--agent claude|codex]` composes **both agent surfaces** on every run
([`scripts/harness`](../../scripts/harness)):

1. Assemble root `.claude/`. It symlinks the role's `adapters/claude/settings.json`, the shared
   `harnesses/base/hooks`, the base `output-styles/` (with the role's own styles unioned in when
   it has any), the role's `agents/`, and a per-entry union of base ∪ role `skills/` and
   `commands/` (role wins on a name clash). `/setup` is left out once the workspace is onboarded.
2. Symlink `adapters/claude/mcp.json` → root `.mcp.json`; regenerate root `CLAUDE.md` from
   `CLAUDE.root.template.md` (via `sed "s/__ROLE__/$role/g"`).
3. Assemble root `.codex/` (symlinks to `adapters/codex/config.toml` + `hooks.json`) and
   `.agents/skills`. The skills are the same base ∪ role union, plus a generated `cmd-<name>`
   skill for each base ∪ role command (role wins on a name clash). Generate root `AGENTS.md` by
   concatenation: base brain, the `plain` output style and role brain inlined, volatile maps
   directive-read, and a sub-agent playbook footer.
4. Write `role agent` to `.harness`. A mid-project agent swap is
   `scripts/harness agent codex`, which re-runs `use` for the active role with the new agent.

The composed `CLAUDE.md` is built from `@`-imports in a fixed order
([`CLAUDE.root.template.md`](../../CLAUDE.root.template.md):10–13):

```
@harnesses/base/CLAUDE.md          ← base house rules (first, so roles override)
@harnesses/__ROLE__/CLAUDE.md      ← the active role brain (the delta)
@product-context/INDEX.md          ← the knowledge-base map
@product-codebase/CLAUDE.md        ← codebase conventions
```

So the agent boots as: **base rules → role delta → knowledge map → code conventions**. Composition is
O(1) and reversible — switch roles any time; nothing is merged or rebuilt.

```
  scripts/harness use design
        │
        ├── assemble ./.claude       (settings ⇒ adapters/claude · hooks ⇒ base · skills/commands ⇒ base ∪ role)
        ├── ln -sfn harnesses/design/adapters/claude/mcp.json  →  ./.mcp.json
        ├── sed __ROLE__→design  CLAUDE.root.template.md  →  ./CLAUDE.md
        ├── assemble ./.codex + ./.agents/skills;  generate ./AGENTS.md   (codex surface)
        └── echo "design claude" > ./.harness
```

`scripts/harness status` prints the active role and agent, the open-handoff reminder, the
symlink targets of `.mcp.json`, `.claude/settings.json` and `.codex/config.toml`, the first line
of `CLAUDE.md` and `AGENTS.md`, and the onboarding state. `scripts/harness list` prints the four
roles. `scripts/harness refresh` regenerates `CLAUDE.md` and `AGENTS.md`, rebuilds
`.claude/commands` and the `cmd-*` skills, and re-evaluates the `/setup` gate.

### Base is canonical; composition replaces propagation

Activation assembles the workspace root as a **union of base + the active role**:
`scripts/harness use <role> [--agent claude|codex]` symlinks each base skill/command and each role
skill/command into
the root surfaces (`.claude/skills`, `.claude/commands` for Claude Code; `.agents/skills` for
Codex), with the role winning on a name clash. The cross-cutting skills (`design-lint`,
`design-conformance`, `design-query`, `grilling`, `quality-loop`, `workflow-update`), the shared `/commit`
command, and the hooks therefore exist
**exactly once**, in `harnesses/base/` — the old `sync-base` copy propagation is retired.

## Write-scope enforced at the permission layer — and at the git layer

The traceability wall from [Chapter 2](02-why-it-exists.md) is not a convention — it is ask and deny lists in
each harness's `scopes` manifest + `adapters/claude/settings.json`, backed by a
**git pre-commit hook** in each content repo
([`git-scope-guard.sh`](../../harnesses/base/hooks/git-scope-guard.sh),
installed by `scripts/install-git-hooks`) that re-checks every staged path against the same manifest
through the shared matcher (`scope-lib.sh`) — so shell writes that slip past the tool layer are
caught at commit time, on every agent runtime. The hook blocks agent sessions and only advises
humans (whose flows, like ADRs into `decisions/`, are sanctioned). The codex `scope-guard.sh`
PreToolUse wiring is declared intent until codex loads project-scope hooks
([`CODEX-PORT.md`](../../harnesses/CODEX-PORT.md) gap 4). The Design harness, for example, allows writes to `specs/`
and `design/` and **asks you** before it changes another role's files, including `product-codebase/`
([`harnesses/design/adapters/claude/settings.json`](../../harnesses/design/adapters/claude/settings.json)):

```json
"allow": [ "Write(product-context/specs/**)", "Edit(product-context/specs/**)",
           "Write(product-context/design/**)", "Edit(product-context/design/**)" ],
"ask":   [ "Bash(scripts/cross-role commit:*)",
           "Write(product-context/research/**)",       "Edit(product-context/research/**)",
           "Write(product-codebase/**)",                "Edit(product-codebase/**)", … ],
"deny":  [ "Read(.env)", "Read(**/.env)", "Read(.audit/**)",
           "Write(product-context/process/**)",         "Edit(product-context/process/**)", … ]
```

Each role follows the same shape. It writes its own files freely: Discovery → `research/**`;
Definition → `requirements/**`; Design → `specs/**` + `design/**`; Develop → `product-codebase/**`.
Other roles' files and `decisions/` are `ask`, and an agent can commit one only through
[`scripts/cross-role`](../../scripts/cross-role)
([Chapter 7](07-using-it-daily.md#changing-another-roles-file)). The base settings also deny reading secrets to *every* role: `Read(.env)`,
`Read(**/.env)`, `Read(.audit/**)`
(mirrored from each role's `scopes` manifest). Write-scope is
therefore a property of the tool layer, not of the model's goodwill.

Two details make the layers agree with each other. The shared matcher resolves `..` segments and
ignores case before it matches, so `product-codebase/../product-context/x.md` and
`Product-Context/x.md` (the same folder on macOS) are judged as `product-context/x.md`. And
`scripts/doctor` compares the allow, ask and deny globs with the matching lines, so moving a
glob from `ask` to `allow` in `settings.json` fails the parity check.

**What this does not guarantee.** The layers keep an agent in its lane; they are not a security
boundary against one trying to get out. The git hook only blocks when it sees an agent's environment
variables, and any git hook can be skipped. So every role's `settings.json` also denies the common
bypasses: `git … --no-verify`, `git commit -n`, `core.hooksPath` overrides, setting `AW_CROSS_ROLE_COMMIT` by hand, clearing `CLAUDECODE`
(`env -u`, `env -i`, `unset`, `CLAUDECODE=`), and `gh api`, which writes to a remote without a
local commit. Claude Code matches
these rules against the command text, so a roundabout invocation can still get through. When the
wall has to hold, run the agent in Claude Code's sandbox, which enforces file access at the OS level.

## MCP wiring is per-harness

Each harness declares its own MCP servers in its `.mcp.json`, with credentials supplied by
environment variables (never literals):

- **GitHub MCP** — wired in **every** harness (via `${GITHUB_TOKEN}`), for PRs and issues.
- **Figma MCP** — the **Design** harness wires the write-capable `figma-console` Plugin-API server
  (`${FIGMA_TOKEN}` optional, used only for the REST fallback); Develop can read Figma for token
  drift. See [`harnesses/design/.mcp.json`](../../harnesses/design/.mcp.json) and
  [Chapter 6](06-the-design-method.md).

Because credentials are per-harness, and because the base rules prefer a **local** MCP server for
sensitive client data ("a remote MCP server is data egress, which matters on regulated accounts",
[`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)), a Design session touching client data
can be scoped differently from a Discovery session touching only public research.

## The audit hook

A base `PostToolUse` hook logs **every** tool-use to an append-only trail. It is registered in base
settings with matcher `"*"` so no role can opt out, and it writes to `.audit/agent-actions.log` at
the workspace root (git-ignored, and denied to `Read`) —
[`harnesses/base/hooks/audit-log.sh`](../../harnesses/base/hooks/audit-log.sh):

```
<iso-timestamp>  role=<active-role>  agent=<active-agent>  tool=<tool>  <compact tool input>
```

The hook reads the active role from `.harness`, so every line records which harness performed the
action. Before writing, it masks credentials (known token formats, `Authorization` headers, and
`*_TOKEN=`-style assignments become `[REDACTED]`) and cuts long strings, such as the body of a
written file, to a short prefix plus their length. The file is private to your user (mode 600).
This is the workspace's black box: append-only by convention and never committed. It is not
tamper-proof: the agent is denied reading it, not deleting it.

## The knowledge graph (compiled, typed, derived)

`product-context` doubles as an [Obsidian](https://obsidian.md) vault, and it *already is* a knowledge
graph: every stable ID is a node, every reference between artefacts is an edge. The workspace makes
that latent graph explicit by **compiling** it — not by storing it in a separate database.

### `graph-compile` is the one compiler

[`scripts/graph-compile`](../../scripts/graph-compile) reads the whole vault and writes two derived
outputs:

- `product-context/.graph/graph.json` — the **typed** index: nodes, typed edges, and a diagnostics
  list.
- `product-context/.clawvault/graph-index.json` — an untyped projection that Obsidian/ClawVault read.

It is the **only** tool allowed to parse graph structure out of the markdown — "nothing else may
regex the corpus for structure" ([`harnesses/base/GRAPH-SCHEMA.md`](../../harnesses/base/GRAPH-SCHEMA.md)).
The older `scripts/clawvault-index` is now a **retired shim** that simply calls
`graph-compile --projection-only`, kept so existing habits keep working. Consolidating five fragile
text-matchers into one parser means a convention change touches one place, not five.

### The graph is a cache, never a source

This is a base house rule added with the graph layer
([`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)):

> "The knowledge graph is a cache, and the markdown is the source. `scripts/graph-compile`
> derives the typed `product-context/.graph/graph.json` and its projection at
> `.clawvault/graph-index.json` from the markdown. Both are git-ignored and rebuilt at
> Claude session start. Never hand-edit them and never cite them as authority. Where the graph and
> the markdown disagree, the markdown is right."

Think of `graph.json` like a search index or a compiled binary: the markdown is the source nobody
bypasses; the graph is a build artefact nobody edits, regenerated from scratch in seconds. Committing
a derived index is how parallel representations rot — the workspace has the scar of a retired
`WIKI/` + `.backlinks` subsystem to prove it ([`ARCHITECTURE.md`](../../ARCHITECTURE.md)). The only
*pinned* graphs in git are freeze points: `/spec-now`'s `SPRINT-<slice>.md` manifests.

### The typed vocabulary lives in one schema pair

Node kinds, edge kinds, diagnostics, and severity are declared once, in a human/machine twin:
[`harnesses/base/GRAPH-SCHEMA.md`](../../harnesses/base/GRAPH-SCHEMA.md) (the readable SSOT) and
[`scripts/graph-schema.json`](../../scripts/graph-schema.json) (its machine form, loaded by
`graph-compile`). Typed **edges** carry meaning the old wikilink graph could not:

| Edge | Extracted from | Endpoints |
|---|---|---|
| `depends-on` | a `**Depends on:**` line | story → integration |
| `moves-data` | a `**Moves data:**` line | story → data-flow |
| `renders-on` | a `**Renders on:**` line | story → screen |
| `constrained-by` | a `[BR-NN]` acceptance-criteria tag | story → business-rule |
| `handles-exception` | an `[EXC-NN]` tag | story → exception |
| `serves` | `**Stories served:**` in a `SCR-NNN` block | screen → story |
| `serves-job` | a `**Serves job:**` line | process-flow / story → job |
| `collects` | a screen ID on a `FLD-NN` data-dictionary row | screen → field |
| `cites` | any `STU-`/`RF-`/`ELI-`/`RC-` reference, or a link into `research/`, from `requirements/` or `specs/` | requirement/spec → research |
| `promotes` | a `Promoted to` column or line on a candidate | requirement-candidate → requirement |
| `blocks` | a `Blocks` column or line on a question, or `Blocked by` on a candidate | open-question → requirement-candidate |
| `requested-by` | a `triggering_screen` column on an inventory row | component → screen |
| `for-persona` | a `**Persona(s):**` line in a job block | job → persona |
| `supersedes` | `superseded_by` / `merged_into` / `supersedes` pointers | successor → retired |
| `mentions` | **fallback** — any other ID reference | anything → anything |

The `mentions` fallback is deliberate: prose the schema doesn't model degrades to an *untyped* edge,
never an invisible one.

### The dual-representation rule is now machine-checked

A stable-ID reference carries two forms, usually side by side: the plain ID (`DS-017`) is the
foreign key scripts read, and the `[[DS-017]]` wikilink is the edge Obsidian traverses.
`graph-compile` records which forms each line used (`rep: fk | wikilink | both`) and checks the
pairing once per file, in prose only. A plain ID raises `fk-without-wikilink` only when the file
never wikilinks that entity, and a wikilink raises `wikilink-without-fk` only when the file never
cites it as a plain ID. Table rows are exempt, and so is a reference to an entity the file itself
defines. The other diagnostics are `dangling-target` (a reference to an ID nothing defines),
`unknown-token`, `missing-provenance`, `missing-updated`, `retired-still-cited`,
`superseded-without-successor` and `declared-na-with-edge`.

### Severity is directory-scoped

So drafting stays cheap, strictness applies only where artefacts become canonical. In `requirements/`
and `specs/`, five codes are **errors** (`dangling-target`, `fk-without-wikilink`,
`wikilink-without-fk`, `unknown-token`, `superseded-without-successor`) and `graph-compile --check`
exits non-zero on any of them; everywhere else (`research/`, `inbox/`, `decisions/`, `design/`) every finding is advisory
([`harnesses/base/GRAPH-SCHEMA.md`](../../harnesses/base/GRAPH-SCHEMA.md)).

### Auto-build at session start

On Claude Code, a **`SessionStart` hook** in every role's Claude adapter runs `graph-compile --quiet`
when the agent boots, so every session begins on a fresh index and a fresh generated block inside `product-context/INDEX.md` (between
`<!-- graph:begin -->` / `<!-- graph:end -->` markers) — the map the agent reads first. Codex has no
`SessionStart` event, so on Codex run `scripts/graph-compile` yourself after editing the corpus.

That block carries the whole **Current artifacts** section, including its heading. It used to be
hand-authored prose above the markers, which meant it kept asserting "None yet" long after the first
artefact landed: no role may hand-edit `INDEX.md`, so nobody could correct it. Generating the section
means it cannot contradict the data beneath it. `graph-compile` absorbs any leftover hand-authored
copy on its next run, so workspaces scaffolded before this change migrate themselves. A permanent fixture-vault regression test
([`scripts/tests/run`](../../scripts/tests/run)) keeps the single parser honest.

> **Why compile it rather than use a graph database (Neo4j & friends)?** Because the primary data is
> markdown in git, a database could only ever be a *copy* — two copies of the same knowledge means a
> sync job forever, and it would break everything file-native (role permissions, git review, Obsidian,
> fork-and-go) for query power a few-thousand-node graph doesn't need
> ([`ARCHITECTURE.md`](../../ARCHITECTURE.md)).

## The stable-ID grammar and the registers

The whole corpus is knit together by a small ID grammar. Cross-cutting concerns live in **registers**
and attach to the UI-agnostic story spine by foreign key:

| Prefix | What it identifies | Owned by (role · file) |
|---|---|---|
| `STU-` | Research study | Discovery · `research/studies/` |
| `PER-` | Persona | Discovery · `research/user-models/personas/` |
| `DS-` | User story (SSOT per story) | Definition · `requirements/stories/<DS-NNN>.md` |
| `BR-` | Business rule | Definition · `requirements/process-flows/business-rules-register.md` |
| `EXC-` | Exception / non-happy-path | Definition · `requirements/process-flows/exception-register.md` |
| `SCR-` | Screen | Definition · `requirements/ia/screen-inventory.md` |
| `NOTIF-` | Notification | Definition · `requirements/ia/notifications.md` |
| `INT-` | Integration | Definition · `requirements/ia/integration-register.md` |
| `DF-` | Data-flow | Definition · `requirements/ia/data-flows.md` |
| `FLD-` | Data field | Definition · `requirements/ia/data-dictionary.md` |
| `RF-` / `GP-` / `PA-` | Research finding / principle / pattern | Design |
| `SPEC-<area>-<n>` / `ADR-<n>` | Spec contract / architecture decision | Design (specs) / human-gated |

These are "method scaffolding that lives *under* the workspace's `SPEC-<area>-<n>` / `ADR-<n>` chain"
([`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)). A story's acceptance criteria cite
`[BR-NN]`/`[EXC-NN]` tags; its edges are `depends-on(INT-NN)`, `moves-data(DF-NN)`,
`renders-on(SCR-NNN)`. Tags are resolved by reading the owning file, never by copying its text.

## The sprint walker: `snapshot-slice` (a graph consumer)

[`scripts/snapshot-slice`](../../scripts/snapshot-slice) (Python 3, stdlib only) backs the
`/spec-now` command — a **deterministic FK-closure walker with a build-readiness audit**. It used
to carry its own ID-tokenising regexes; it now **consumes the compiled graph**: it loads
`graph-compile` as a module and applies *sprint policy* over the typed nodes and edges the single
parser produced — it re-parses nothing.

- **Seeds** come from the compiler's own cumulative slice reader (Slice N pulls slices 0..N —
  one home for that parse, shared with `graph-compile --closure`).
- **Sprint policy is deliberately narrower than the full closure**: BR/EXC/INT/DF/FLD/NOTIF reach
  the manifest through any typed edge, but a screen enters **only** via a `renders-on` edge (or
  the inventory's `serves` reverse edge) — a prose mention never drags a screen into a build
  closure, and the research neighbourhood (`STU-`/`PER-`, which the full walk reaches via `cites`)
  stays out of a build manifest by design. Policy lives in the walker; parsing lives in the
  compiler.
- The **build-readiness audit**: each of a story's EXC, INT and DF dimensions must resolve, by an
  edge or a declared N/A; an unresolved one is *unanalysed*, not "clean" (*happy-path only* when
  all three are). A dependency on a story outside the slice is a warning; `--transitive` walks it
  in. A screen whose `figma_readiness` node attr isn't
  `ready` (the compiler captures both the inline field and the readiness-index table row) is not
  build-ready.
- It emits human text or `--json` — but **never writes a manifest**. A human freezes the slice.
  The rewrite was verified byte-for-byte against the legacy walker's output and is pinned by
  golden fixtures (`scripts/tests/run-slice`).

This encodes three theses at once: a sprint is a *graph walk that audits its own coverage*
(Thesis 4), *computation is separated from ratification* (Thesis 5 — the script computes, a human
freezes), and **one parser rules the corpus** — nothing but `graph-compile` may regex the markdown
for structure.

## Invariants: `scripts/doctor`

[`scripts/doctor`](../../scripts/doctor) asserts the structural invariants. It exits 1 if any
check prints `FAIL`, and 0 otherwise; a `note` never fails it. It **fails** when:

1. the root is not a git repo (the bundled framework);
2. a harness is missing its `skills/`, has its own `.git`, or still carries a legacy
   `.claude/` or `.mcp.json`;
3. a role lacks one of its adapter files (`adapters/claude/settings.json`, `adapters/claude/mcp.json`,
   `adapters/codex/config.toml`, `adapters/codex/hooks.json`) or its `scopes` manifest, or a shared
   base hook is missing or not executable;
4. a content repo that is present is not a git clone, or has no pre-commit scope hook at all;
5. a stray `.git` sits anywhere within three levels of the root, other than the root and the two
   content repos;
6. a role is active and its composed surfaces are wrong: `.claude/` not assembled, a symlink
   broken or pointing at another role, `.claude/skills` or `.agents/skills` empty, or
   `CLAUDE.md`/`AGENTS.md` not naming the role;
7. for every role, active or not: the role's `scopes` manifest and its Claude `settings.json` write
   globs disagree, either adapter does not wire the shared hooks, or the two adapters name
   different MCP servers (this last check is skipped, with a note, when `jq` is missing);
8. `product-context/INDEX.md` is missing while the corpus is cloned;
9. `scripts/graph-gate` fails, which happens only once the gate is armed (stage 1, at 100 notes
   or with `AW_GRAPH_STRICT=1`);
10. one of `sync-spec-conformance`, `sync-token-conformance`, `handoff` or `parity-diff` is
    missing or not executable.

It prints a **note**, and carries on, for: no `.env`, `/setup` not composed, no
`.framework-version`, an absent content repo, a hook managed through `core.hooksPath` or a
foreign pre-commit hook, no active role, a missing `product-codebase/CLAUDE.md`, stray empty
dirs in the corpus, a missing or stale graph index, `INDEX.md` without `graph:begin` markers,
and a product codebase without `lint:design` or `audit:code`. It also runs the fixture suites
(`tests/run`, `run-scope`, `run-parity`, `run-gate`, `run-slice`, `run-quality`, `run-handoff`,
`run-audit`), the tier-1 trigger evals and `scripts/quality-gate`, and reports a failure in any of
them as a note.

Run `doctor` any time; it leaves the workspace unchanged. The framework repo's CI
([`.github/workflows/ci.yml`](../../.github/workflows/ci.yml)) runs `doctor` and then runs each
suite and the quality gate as blocking steps.

---

**Next:** [Getting started (onboarding) →](04-onboarding.md)
