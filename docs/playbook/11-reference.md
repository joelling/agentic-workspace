<!-- artifact: playbook ch.11 | mode: reference | updated: 2026-10-23 | evidence: harnesses/**, scripts/**, README.md, .github/workflows/ci.yml -->

# 11 · Reference & Glossary

← [Contributing & extending](10-contributing-and-extending.md) · [Index](00-index.md)

A quick-lookup chapter: ID grammar, scripts, skills-by-role, key files, anti-patterns, and an FAQ.

## Stable-ID grammar & registers

| Prefix | Identifies | Owned by (role · file) |
|---|---|---|
| `STU-` | Research study | Discovery · `research/studies/` |
| `ELI-` | Elicitation session (stakeholder) | Discovery · `research/elicitation/sessions/` |
| `RC-` | Requirement candidate (→ Definition) | Discovery · `research/elicitation/requirement-candidates.md` |
| `OQ-` | Open question (owned, blocks candidates) | Discovery · `research/elicitation/open-questions.md` |
| `PER-` | Persona | Discovery · `research/user-models/personas/` |
| `RF-` | Research finding (evaluative) | Design · `design/research/` |
| `GP-` | Design principle | Design · `design/governance/` (needs ≥3 sources) |
| `PA-` | Design pattern | Design · `design/governance/` |
| `DS-` | User story (SSOT per story) | Definition · `requirements/stories/<DS-NNN>.md` |
| `BR-` | Business rule | Definition · `requirements/process-flows/business-rules-register.md` |
| `EXC-` | Exception / non-happy-path | Definition · `requirements/process-flows/exception-register.md` |
| `SCR-` | Screen | Definition · `requirements/ia/screen-inventory.md` |
| `NOTIF-` | Notification | Definition · `requirements/ia/notifications.md` |
| `INT-` | Integration | Definition · `requirements/ia/integration-register.md` |
| `DF-` | Data-flow (data in motion) | Definition · `requirements/ia/data-flows.md` |
| `FLD-` | Data field (data at rest) | Definition · `requirements/ia/data-dictionary.md` |
| `SPEC-<area>-<n>` | Spec contract | Design · `specs/` |
| `SPRINT-<slice>` | Frozen release-slice manifest — versioned (`version:` + Revision log; revised by re-walk, never edited in place), carrying the human-approved `## Build order` (no status stored) | Design · `specs/` (human-frozen) |
| `ADR-<n>` | Architecture decision | human-gated proposal |

**Cardinality (keeps the story spine tech/UI-agnostic):** an exception → a story AC (`[EXC-NN]`); an
integration → a `depends-on` edge (`[INT-NN]`); a data-flow → a `moves-data` edge (`[DF-NN]`). `INT`
and `DF` never appear as acceptance criteria. Tags are resolved by reading the owning file, never by
copying its text.

## Scripts (`scripts/`)

This table is the reference description of every script. Report-only scripts print findings and
exit 0, even on an empty or partial corpus.

| Script | Kind | Purpose |
|---|---|---|
| `harness use <role> [--agent <a>]` | control | Compose both the Claude and the Codex surfaces at the root for `<role>` and record `role agent` in `.harness` (replaces the retired `sync-base` copy propagation) |
| `harness agent <a>` | control | Re-run `use` for the active role with a different agent |
| `harness refresh` | control | Regenerate `CLAUDE.md` and `AGENTS.md`, rebuild `.claude/commands` and the `cmd-*` skills, and re-evaluate the `/setup` gate. Nothing runs it automatically |
| `harness status` | control | Show the active role and agent, the open-handoff reminder, the link targets, and the onboarding state |
| `harness list` | control | List the four roles |
| `doctor` | check | Assert structural invariants and adapter parity; exit 1 on any `FAIL`. Also runs most fixture suites, the evals and `quality-gate` as advisory notes. Full list: [Chapter 3](03-architecture.md#invariants-scriptsdoctor) |
| `bootstrap` | setup | Clone the content repos from the manifest at their pinned `ref`, empty new repos included, then run `install-git-hooks`. `--check` lists what it would clone without touching the network |
| `scaffold-context` | setup | (Optional, idempotent) create the content repos' folder skeleton and seed starter files where absent: `INDEX.md`, `README.md`, the seven architecture files, `product-codebase/CLAUDE.md`, and each plane's `.gitignore`, which is what makes `.graph/` and `.clawvault/` git-ignored. Never overwrites |
| `install-git-hooks` | setup | (Re)wire the write-scope pre-commit guard into both content repos (idempotent; never overwrites a foreign hook; run by `bootstrap`) |
| `env-check` | setup | Report which `.env` credentials are set, without printing their values |
| `mcp/github-mcp`, `mcp/figma-console-mcp` | launcher | Start a pinned MCP server version with credentials read from the workspace `.env`. Both adapters call these; neither config interpolates variables |
| `sync-status` | check | Two checks over `product-context` markdown. (1) Files with no `<!-- artifact: … mode: … -->` provenance header. (2) Stale files: one is stale when a file its `evidence:` list cites has a later `updated:` date. Entries resolve as a stable ID (through the graph; an ID owning a folder, such as a study, compares its newest file), an ID-prefixed path, a path relative to the vault or the citing file, or a unique file name. Placeholders and retired files are skipped; unmatched entries are counted, listed with `--verbose`. `--vault DIR`. Report-only |
| `sync-traceability` | check | Flag specs whose text matches no requirement-citation pattern and requirements whose text matches no research-citation pattern. A loose text match: it resolves no ID and never reads code. Report-only |
| `sync-retirement` | check | List files marked `status: retired`, `status: superseded` or with a `[retired]` heading that name no successor (a non-empty `superseded_by:` or `merged_into:`, or "superseded by <ID>" in the text). It does not resolve the pointer; citations of retired IDs are `graph-compile --check`'s job. Report-only; `--vault DIR` |
| `sync-composition` | check | Check each Figma composition log: its spec exists, each cited `CMP-` has an inventory row, spec proposals are still commented out, and the recorded spec commit is real with no later spec commits. Report-only; `--vault DIR` |
| `sync-spec-conformance` | check | Flag colour literals (hex, `rgb()`/`rgba()`, `hsl()`/`hsla()`) in `specs/` and `design/` markdown, skipping auto-generated files. Report-only |
| `sync-token-conformance` | check | Under `product-codebase/src`, flag hex colours in `.css` outside `var(--token, …)` and Tailwind arbitrary values (`bg-[…]`, `rounded-[…]`, …) in `.ts`/`.tsx`. Report-only canary; the blocking gate is the product's `lint:design` |
| `sync-templates` | check | Report drift between `templates/starter-*` and the files `scaffold-context` seeded; `--diff` shows it. `--apply` writes: it overwrites drifted *managed* files (`templates/MANAGED`) and never starter files |
| `graph-compile` | index | Compile the corpus. A default run writes `.graph/graph.json` and the ClawVault projection and rewrites the `INDEX.md` generated block. `--check` builds in memory only and exits 1 on an error-severity finding; `--closure` walks a story or slice; `--quiet` is the session-start mode |
| `graph-gate` | gate | Staged strictness over `--check`. Stage 0 (below 100 notes) exits 0 and prints the findings only when an error-severity one exists; stage 1 (at or over 100) exits 1 on error-severity findings, which turns `doctor` red and makes `/spec-now` refuse to freeze. `AW_GRAPH_STRICT=1/0` forces either stage; `--status` names it |
| `graph-schema.json` | schema | Machine twin of `GRAPH-SCHEMA.md` (loaded by `graph-compile`) |
| `clawvault-index` | shim | Retired; calls `graph-compile --projection-only` |
| `snapshot-slice` | compute | Release-slice walker feeding `/spec-now`. From each seed story's edges in the compiled graph it collects BR/EXC/INT/DF/FLD/NOTIF, screens via `renders-on` or the inventory's `serves`, and those screens' fields. It flags each EXC/INT/DF dimension a story resolves by neither an edge nor a declared N/A (`unanalysed`; `happy_path_only` when none resolve), screens not `ready`, and dependencies on stories outside the slice (a warning); `--transitive` pulls those stories in. Pins the freeze set. Computes, never writes |
| `plan-tasks` | compute | Build-order compiler over a sprint manifest; reads spec inputs from the compiled graph and only the frozen manifest as a file. `--markdown` seeds the frozen `## Build order`; `--status` follows the frozen `## Build order` when there is one (noting tasks the closure has since gained or lost), derives each task's state from codebase evidence (an AC's or library task's key in a commit or tracked file, a screen's ID in the parity ledger; never stored) and prints the frontier: tasks not yet evidenced whose prerequisites all are; `--delta` classifies a revision's added, removed and invalidated tasks. Computes, never writes |
| `handoff` | control | The cross-role finding queue: `file`, `list`, `claim`, `close`, and `route`, which names the owning role for an ID |
| `cross-role` | control | The approved route for changing another role's file. `check <path>` says whether the active role may write it, who owns it and which rules to read. `commit -m … --why … <path>` commits only those paths with a `Cross-role:` label and files the owner a `context` handoff. Refuses new artefacts (except in `decisions/`), deletions, mixed owners or repos, an approved artefact changed without returning to draft (`--meaning-unchanged` for a typo), and rewriting a settled decision |
| `parity-diff` | evidence | Frame-vs-screen pixel diff for `implement-screen`. Writes `<screen-stem>.parity-diff.png` and prints numeric drift, with OS-chrome bands excluded visibly; `--ledger` appends the evidence row. Stdlib-only; the verdict stays human |
| `iso5055-scan` | check | ISO 5055 weakness scan over every python and POSIX-sh file outside its excluded dirs: shellcheck at info severity plus stdlib-AST checks, tagged CWE × characteristic. `--json` for tooling; waive with `# iso5055: allow CWE-<n> <reason>` ([`docs/ISO-5055.md`](../ISO-5055.md)) |
| `quality-gate` | gate | Armed wrapper over `iso5055-scan`: exit 1 on any error-severity weakness. `--status`; `AW_QUALITY_STRICT=0` holds it advisory. CI runs it blocking |
| `prose-lint` | check | Measure the writing register (em-dashes, gloss headings, sentence length, bold density and more) against `scripts/prose-baseline.json`. Report mode always exits 0; `--check` exits 1 when an always-loaded brain or the output style breaks a threshold or outgrows its baseline; `--baseline` rewrites the baseline |
| `bench/bench-run` | evidence | Manual benchmark of graph versus grep queries over synthetic corpora, reporting the break-even query count ([`scripts/bench/README.md`](../../scripts/bench/README.md)). Not run by CI |
| `package-installer` | release | Build `dist/create-agentic-workspace-<version>.tgz` from committed content (`package-installer.command` is the macOS double-click wrapper) |
| `deploy-hosting` | release | Publish that tarball and a landing page to Vercel; `--assemble` builds the site without deploying |
| `evals/run` | eval | Trigger evals over the skill routing surface (tier 1 deterministic, CI-gated; `--model` advisory) |
| `tests/run` | test | Fixture-vault regression tests for `graph-compile` |
| `tests/run-scope` | test | Fixture tests for both write-scope enforcement layers (tool payloads + real commits) |
| `tests/run-cross-role` | test | Fixture tests for `cross-role` through the real pre-commit guard: the commit's contents, label and handoff, every refusal, and that every role's settings still ask |
| `tests/run-compose` | test | 17 checks against committed HEAD (commit first): 4 roles × 2 agents compose with `doctor` green, the `/setup` gate, role-switch file safety, and `doctor`'s scope-drift check |
| `tests/run-evals` | test | Meta-tests for the trigger-eval harness (synthetic skills, mock model) |
| `tests/run-parity` | test | Fixture tests for `parity-diff`: synthetic PNGs for filter types 0-4 and colour types 0/2/3/4/6, exact counts, exit codes |
| `tests/run-gate` | test | Fixture tests for `graph-gate` (stage 0/1, auto-arm threshold, overrides) |
| `tests/run-slice` | test | Golden tests for `snapshot-slice`: legacy-equivalent goldens, seed agreement with `--closure`, the narrower policy, readiness fallback, declared N/A, each dimension separately, out-of-slice dependencies, `--transitive` |
| `tests/run-plan` | test | Fixture tests for `plan-tasks` (ordering + ∥ markers, markdown emission, status evidence, revision delta, the frozen order and its drift, library evidence, the frontier) |
| `tests/run-quality` | test | Fixture tests for `iso5055-scan` + `quality-gate` (seeded weak/clean specimens, waiver semantics, live-tree regression) |
| `tests/run-handoff` | test | Fixture tests for `handoff`: a filed record is committed alone, anything already staged stays staged, and every schema node kind routes to an owning role |
| `tests/run-audit` | test | Fixture tests for the audit hook: credentials masked, long bodies cut, log file mode 600 |
| `tests/run-composition` | test | Fixture tests for `sync-composition`: missing specs, unlisted components, applied proposals, stale spec commits |
| `tests/run-status` | test | Fixture tests for `sync-status`: header presence, staleness through each way an evidence entry resolves (ID, study folder, relative path, ID-prefixed path, `product-context/` prefix), placeholders and retired files skipped, `--verbose` |
| `tests/run-retirement` | test | Fixture tests for `sync-retirement`: successor forms accepted, empty pointers and bare `[retired]` reported, `supersedes:` alone not counted |
| `tests/run-token-names` | test | Every token name in `harnesses/`, `docs/` and `README.md` follows the `figma-tokens` grammar and name tree; no legacy names |

## Graph layer

**Edge kinds** (typed by `graph-compile`): `depends-on`, `moves-data`, `renders-on`,
`constrained-by` (`[BR-NN]`), `handles-exception` (`[EXC-NN]`), `serves`, `serves-job`,
`collects`, `cites` (a `STU-`/`RF-`/`ELI-`/`RC-` ID or a `research/` link, cited from
`requirements/` or `specs/`), `promotes` (candidate → the requirement authored from it),
`blocks` (open question → candidate), `requested-by` (inventory item → screen), `for-persona`
(job → persona), `supersedes`, and `mentions` (untyped fallback).

**Label spelling is forgiving; label wording is not.** A trigger label folds case and separators,
so `**Renders on:**` and `**renders-on:**` are the same anchor. A label the schema does not list
still produces no typed edge. A table column whose header is a label (`Promoted to`, `Blocked by`,
`triggering_screen`) types every ID in that column. Screen readiness is read from the inventory column whose header
names *readiness*, not from a fixed column number.

**Diagnostics:** `dangling-target`, `fk-without-wikilink`, `wikilink-without-fk`, `unknown-token`,
`missing-provenance`, `missing-updated`, `retired-still-cited`, `superseded-without-successor`,
`declared-na-with-edge`. In `requirements/` + `specs/` the first four and
`superseded-without-successor` are **errors**, and `graph-compile --check` exits non-zero on them.
Every other finding, and every finding elsewhere, is advisory. The FK/wikilink pairing is checked
once per file, in prose only; table rows are exempt.

**Supersession:** a register that retires a row in place — `**superseded** by RC-046` — makes that id
navigable. Citing it elsewhere passes only if the successor is named within one line; otherwise
`superseded-without-successor` fires. Exempt: the entity's own home register, and `record_dirs`
(`handoffs/`, `research/elicitation/sessions/`, `research/studies/`) — append-only or historical
artefacts that were correct when written and are never rewritten.

**Outputs (both derived, git-ignored, rebuilt at Claude session start):**
`product-context/.graph/graph.json` (typed) and `product-context/.clawvault/graph-index.json`
(untyped projection). A default run also rewrites the generated block of `INDEX.md`. Vocabulary SSOT:
[`harnesses/base/GRAPH-SCHEMA.md`](../../harnesses/base/GRAPH-SCHEMA.md). Rule:
**the graph is a cache, never a source — when it disagrees with the markdown, the markdown wins.**

## Slash commands

| Command | Role(s) |
|---|---|
| `/commit`, `/handoff`, `/audio` | all (base) |
| `/setup` | all (base), only while onboarding is unfinished (`HARNESS_WITH_SETUP=1` forces it) |
| `/synthesise-research`, `/triage-inbox` | Discovery |
| `/draft-requirement` | Definition |
| `/draft-spec`, `/spec-now` | Design |
| `/implement-spec` | Develop |

When/how per command: [Chapter 7](07-using-it-daily.md#slash-commands).

### Handoff kinds

| Kind | Meaning | Counted in the nudge? |
|---|---|---|
| `action` | Default. Work the owning role must do. | Yes — `--count`, `--ready` |
| `context` | Advisory: a decision or constraint to weigh when next working that area. | **No** — listed separately as `fyi` |

Records filed before `--kind` existed carry no field and read as `action`. Filter with
`scripts/handoff list --kind context`. Discovery files these automatically when an open question is
answered (`design-elicitation` Stage B) or a study concludes (`design-discovery` Stage C), by the
fan-out step in the Discovery role brain's close-out (`harnesses/discovery/CLAUDE.md`). SSOT:
[`harnesses/base/process/01-handoff.md`](../../harnesses/base/process/01-handoff.md).

### Handoff triggers

The deciding rule: file when the other role's existing work becomes wrong, or when it lacks
something it must add. Don't file when the graph would surface the change anyway.

| Edge | Trigger | Kind | Chapter |
|---|---|---|---|
| Design → Definition | A spec or composed screen needs an `FLD`, `EXC`, `BR`, `SCR`, `NOTIF` or register state that does not exist | `action` | `design/process/13-canvas.md`, `15-screen-compose.md` |
| Definition → Design | A changed story, `BR`, `EXC`, `SCR`, `FLD` or `NOTIF` row already has a spec or a composed frame | `action` | `definition/process/04-process-flows.md`, `05-stories.md`, `06-ia.md` |
| Design → Develop | A foundation or pattern decision changes how code must render something | `context` | `design/process/17-foundation-library.md` |
| Discovery → any | An open question answered, or a study concluded | `context` (`action` to Definition for an authorable requirement) | `discovery/CLAUDE.md` (close-out), `process/01b-elicitation.md`, `01-discovery.md` |
| none | A new register row for a screen nobody has drawn yet | — | surfaced by `figma-readiness`, `/spec-now` and `design-lint` |

## Sub-agents (`harnesses/<role>/agents/` — Claude Code native; Codex playbook fallback)

| Role | Sub-agents |
|---|---|
| Discovery | `research-synthesiser`, `interview-coder` |
| Definition | — (retired `requirement-mapper`; the four modes author requirements) |
| Design | `spec-writer`, `design-critic` |
| Develop | `code-reviewer`, `test-author` |

## Skills by role

- **Base (cross-cutting, in every role):** `design-lint`, `design-conformance`, `design-query`,
  `grilling`, `quality-loop`, `workflow-update` (plus the command-backed `handoff` queue).
- **Discovery:** `design-discovery`, `design-elicitation`, `design-user-models`.
- **Definition:** `design-journeys`, `design-process-flows`, `design-stories`, `design-ia`.
- **Design (craft):** `design-interaction`, `design-visual`, `design-content`,
  `design-accessibility`, `design-research`, `design-validation`, `design-governance`.
- **Design (system architecture):** `design-architecture` — owns the architecture family
  (`specs/architecture/INDEX.md` + stack/data/runtime/security/operations/quality),
  **sharded by concern from day 0** and grown; mirrors evict via `/handoff`, designed-but-unshipped
  subsystem
  design stays status-tagged in the concern files; anchors key on `§INT-NN`, never position
  (skill-carried — its SKILL.md is the SSOT, no `process/` chapter).
- **Design (synthesis / Develop loop):** `design-canvas`, `design-screen-compose`,
  `design-prototype`.
- **Design (Figma library):** `design-foundation-library` umbrella over `figma-connect`,
  `figma-handoff`, `figma-file-setup`, `figma-screen-compose`, `figma-tokens`,
  `figma-component`, `figma-inventory`, `figma-parking-lot`, `figma-audit`, `figma-docs`,
  `figma-library-mode`; every one that runs Figma code loads `figma-plugin-api` first.
- **Develop:** `design-component-library`, `implement-screen`, `codebase-design`, `tdd`,
  `diagnosing-bugs` (the ported method trio — dispositions in
  [`harnesses/SKILLS-PORT.md`](../../harnesses/SKILLS-PORT.md)), `quality-conformance`
  (the product-plane ISO 5055 gate, chapter 23); the `code-reviewer`
  sub-agent reviews two-axis (Spec ∥ Standards + the classic code-smell baseline).

## Key file map

| Path | What it is |
|---|---|
| `README.md` | Entry point + quick start |
| `ARCHITECTURE.md` | Framework design-decisions explainer (two planes, the knowledge graph, growth stages) |
| `CLAUDE.root.template.md` | Root-context composition template (`@`-imports) |
| `workspace.manifest.yaml` | Content-repo manifest template (copy → `.local`) |
| `.env.example` | Credential template (`GITHUB_TOKEN`, `FIGMA_TOKEN`, optional code-plane SSOT slots) |
| `harnesses/base/CLAUDE.md` | Inherited house rules & non-negotiables |
| `harnesses/base/ROLE.md` | Agent-neutral shared responsibilities + human gates |
| `harnesses/base/process/00-cross-cutting.md` | The Ingest/Query/Lint lens + the cross-cutting modes |
| `harnesses/<role>/CLAUDE.md` | The role brain (delta on base) |
| `harnesses/<role>/process/00-overview.md` | The role's method index (SSOT) |
| `harnesses/<role>/scopes` + `adapters/claude/settings.json` + `base/hooks/git-scope-guard.sh` | Write-scope (canonical manifest; claude globs; git pre-commit hook, every runtime) |
| `harnesses/<role>/adapters/claude/mcp.json` + `adapters/codex/config.toml` | Per-role MCP wiring (both call the `scripts/mcp/` launchers) |
| `harnesses/base/GRAPH-SCHEMA.md` | Knowledge-graph vocabulary SSOT (node/edge/diagnostic types) |
| `harnesses/PORT-AUDIT.md` | Lineage / port audit ledger |
| `product-context/.graph/graph.json` | Compiled typed graph index (derived, git-ignored — the rule is seeded by `scaffold-context` from `templates/starter-context/gitignore`) |
| `.audit/agent-actions.log` | Append-only tool-use trail (git-ignored) |

## Anti-patterns — the most dangerous mistakes

- **Running `git init`** anywhere, or cloning content into a nested repo — breaks repo isolation.
  `scripts/doctor` hunts for stray `.git`. Never initialise; content repos are *cloned*.
- **Committing across repo boundaries** — framework changes go to root; content to
  product-context/product-codebase. One repo per commit.
- **Widening a role's write-scope to unblock a task** — change the one file with approval
  through `scripts/cross-role`, or file `/handoff`.
- **Expecting an agent to maintain a content-plane ROOT file** — `product-context/.gitignore`,
  `INDEX.md`, `README.md` and `product-codebase/README.md` sit outside every role's `allow` globs, so
  they land on **default deny**: no agent can edit them in *any* role, and switching roles will not
  help. That is deliberate — the boundary is **agents can't, scripts can**, which is how
  `graph-compile` rewrites `INDEX.md`'s generated block and `sync-templates --apply` refreshes a
  managed template. Root-level content files are owned by humans and scripts, never by a role.
- **Diverging in code from the spec** — if the spec is wrong, amend it first, with approval; a silent
  code divergence breaks traceability (the asymmetry rule).
- **Mirroring a value into Markdown** — token values live in code, UI in Figma; prose points, never
  copies. A copied value is a value that will drift.
- **Deferring a split you already know is coming** — "one file for now, shard it when it gets big"
  sounds prudent and is not: the split then lands late, under pressure, and lossy. Architecture is
  therefore **sharded by concern from day 0** (`scaffold-context` seeds all seven files), because
  concerns are knowable up front where product areas are not. The files simply grow.
- **Letting a concern file become a catch-all** — mirrored inventories + register-shaped rows +
  decisions accumulating in `specs/architecture/` bloat every context load and rot on every
  migration. Sharding by concern buys the shape, not the discipline. The Design
  **`design-architecture`** mode owns the family and keeps it honest:
  **evict** what a richer SSOT owns (schema → migrations / schema MCP + `FLD-` data-dictionary;
  endpoints → OpenAPI; tokens → code), **shatter** repeating rows into the registers
  (`INT-`/`DF-`/`FLD-`/`NOTIF-`) so closure-scoped loading pulls only what a story touches,
  **extract** decisions into `ADR-n`, and keep a one-screen map that references them all — routing
  each eviction to its owning role via `/handoff`. Never add sibling mirror docs of evicted kinds
  (a schema dump, an endpoint inventory, a decisions log), which would rebuild the monolith in
  pieces; and never give a subsystem its own file — it spans concerns and gets a `§` in each.
  **Designed-but-unshipped subsystem design is not an eviction**:
  no richer SSOT exists yet, so it stays status-tagged in the concern files (the handoff to Develop
  is a build obligation referencing those §s, never the design's only home). `design-lint` flags
  the sprawl; `scaffold-context` seeds the family so no project starts from a monolith.
- **Writing a join or key mapping from recall** — the schema is an SSOT like Figma or the token
  build: resolve against it (schema MCP / migrations) or flag the gap. Plausible-but-unresolved
  SQL is how a silently wrong join ships (the Develop "schema-grounded queries" gate).
- **Deleting an artefact with references** — retire it (keep the pointer), never delete or reuse its
  ID.
- **Inventing grounding to fill a gap** — flag the gap instead. This is the framework's first rule.
- **Keeping a second copy of a rule in sync** — each fact has one home, the skill or its chapter;
  replace the copy with a pointer. `workflow-update` does this.
- **Hand-editing or citing the compiled graph (`.graph/graph.json`) as authority** — it is a
  git-ignored cache; when it disagrees with the markdown, the markdown wins. Rebuild, don't edit.
- **Adding a second thing that parses the corpus for structure** — `graph-compile` is the only one;
  new node/edge kinds go in the schema pair, not a new script.
- **Self-merging a PR or self-ratifying a spec/slice** — the two human gates are not optional.
- **Bypassing a blocked commit with `--no-verify` in an agent session** — the block means the path
  belongs to another role: use `scripts/cross-role` with approval, or file `/handoff`. `--no-verify` is the *human* override
  only.

## FAQ

**Is this an app I deploy?** No — it's a framework that configures a CLI agent. Your code (which you
*do* deploy) lives in `product-codebase`. See [Chapter 1](01-what-it-is.md).

**Where does my research/spec/code live?** In your own `product-context` and `product-codebase`
repos, cloned in at runtime and git-ignored — never in this repo. See [Chapter 4](04-onboarding.md).

**`bootstrap` printed `fatal: Remote branch main not found in upstream origin`.** If the next line
says the repo is empty, nothing is wrong. A repo just made with `gh repo create` has no commits, so
`bootstrap` clones it without a branch and puts the clone on the pinned `ref`; your first push
creates that branch. If instead it says it could not clone the repo at that `ref`, the repo has
commits but no such branch: fix the `ref` in `workspace.manifest.local.yaml`. See
[Chapter 4](04-onboarding.md).

**How do I switch what the agent can do?** `scripts/harness use <role>`. Only one role is active at a
time. See [Chapter 7](07-using-it-daily.md).

**Can the Develop agent fix the spec?** Yes, with your approval. It commits the amendment separately
with `scripts/cross-role`, returns the spec to draft if its meaning changed, and builds once you
approve the new wording. It never changes the spec unasked, because that would hide a change. See [Chapter 5](05-the-four-roles.md).

**Why did the agent refuse to write something and "flag a gap"?** Because it couldn't trace the
output to an upstream source. That is the core discipline working. See [Chapter 2](02-why-it-exists.md).

**`/spec-now` says a screen is not ready, but the inventory row says `ready`.** Check the column
header. Readiness is read from the column whose header names *readiness*; a table with no such
header falls back to column 3, which is whatever sits there once the table has grown. The same
shape of fault hides in the other direction: a gate that finds no screens at all reports none
unready and passes. If a closure comes back with an empty `SCR` list, the gate did not check —
it abstained. See [`GRAPH-SCHEMA.md`](../../harnesses/base/GRAPH-SCHEMA.md).

**Where's the CI?** Two answers. The **framework repo** has real CI: every PR runs `doctor`, the
fixture suites, the trigger evals, and the ISO 5055 quality gate — `scripts/quality-gate`, which
subsumes the old shellcheck step at a stricter bar (`.github/workflows/ci.yml`,
[`docs/ISO-5055.md`](../ISO-5055.md)). Your **product code**'s quality gate is provisioned, not
shipped: the Develop `quality-conformance` skill (chapter 23) wires stack-native analyzers +
a blocking `audit:code` into the product's own CI, beside `lint:design` — `doctor` notes when
it's missing. Your **corpus** has no CI server;
`scripts/doctor` + the `sync-*` scripts + `graph-compile --check` + `design-lint` are its health
surface. See [Chapter 9](09-operating-and-management.md).

**Why was my commit blocked (or why did a warning print)?** The content repos carry a pre-commit
guard that checks staged paths against the active role's write-scope. Agents are blocked (they use
`scripts/cross-role` with your approval, or file `/handoff`); humans get a warning and proceed. See
[Chapter 7](07-using-it-daily.md#when-a-commit-is-blocked--the-write-scope-guard).

**Why compile the graph instead of using a graph database?** Because the primary data is markdown in
git; a database could only be a second copy that needs syncing forever, and it would break everything
file-native (permissions, git review, Obsidian, fork-and-go). The graph is *derived* from the markdown
and rebuilt in seconds. See [Chapter 3](03-architecture.md) and
[`ARCHITECTURE.md`](../../ARCHITECTURE.md).

**Do I need to rebuild the graph manually?** On Claude Code, no: a `SessionStart` hook runs
`graph-compile --quiet` every time the agent boots. Codex has no `SessionStart` event, so there you
run `scripts/graph-compile` after editing the corpus. Run `graph-compile --check` when you want to
see diagnostics.

**Which "RBAC" do you mean?** Harness roles (the agent's write-scope) or product RBAC (a requirements
artefact from `design-ia`) — they share only the word. See [Chapter 9](09-operating-and-management.md).

**How do I improve the framework?** Fork, change `harnesses/**`, PR to upstream; drive process
changes through `workflow-update`. See [Chapter 10](10-contributing-and-extending.md).

---

← Back to the [Index](00-index.md)
