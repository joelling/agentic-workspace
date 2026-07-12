# Agentic Workspace

A forkable workspace for running a CLI coding agent (e.g. Claude Code) coherently across a
product's whole lifecycle — **Discovery → Definition → Design → Develop** — with role-scoped
guardrails and a traceable chain from research to shipped code.

It separates two planes:

- **Control plane — the harnesses** (this repo). Role-specific operating environments that
  govern *how* the agent behaves: its instructions, sub-agents, commands, hooks, permissions,
  and MCP wiring. These are **shared** — you fork them and send improvements back upstream.
- **Context plane — your content** (your repos). *What* the agent reads and produces:
  `product-context` (your knowledge base / source of intent) and `product-codebase` (your
  code). These are **yours** — you bring your own and link them in.

> **You fork the framework; you bring your own content.** No single harness writes freely to
> both the knowledge base and the codebase — that asymmetry keeps the chain
> *research → requirement → spec → code* traceable.

---

## Quick start

**Requirements:** `git`, a CLI agent (e.g. [Claude Code](https://claude.com/claude-code)), and
a GitHub account. Optional: [`gh`](https://cli.github.com/), `docker` (for the GitHub MCP
server), `shellcheck` (to lint the scripts), and Obsidian + ClawVault (for the human view of
`product-context`).

```sh
# 1. Fork  joelling/agentic-workspace  on GitHub, then clone YOUR fork:
git clone https://github.com/YOUR-USER/agentic-workspace.git
cd agentic-workspace

# 2. Add credentials for the harnesses' MCP servers (never committed):
cp .env.example .env
#    edit .env → set GITHUB_TOKEN (and FIGMA_TOKEN if you use the Design harness)

# 3. Point the workspace at YOUR content repos:
cp workspace.manifest.yaml workspace.manifest.local.yaml
#    edit the two URLs → your product-context and product-codebase repos

# 4. Clone your content into place (the harnesses already ship with the fork):
scripts/bootstrap

# 5. Activate a role (and pick an agent) and check the wiring:
scripts/harness use design                  # discovery | definition | design | develop
scripts/harness use design --agent codex    # same role, driven by Codex CLI instead
scripts/doctor                              # exits 0 when everything is wired correctly

# 6. Launch your CLI agent (claude or codex) from the workspace root.
```

That's it — step 5 composes **both agent surfaces** at the root from the role's canonical
content plus its thin per-agent adapter: Claude Code boots from an assembled `.claude/` +
`CLAUDE.md`; Codex boots from `.codex/` + `.agents/skills` + a generated `AGENTS.md`. Either
way the agent starts with: base rules + the active role's brain + your knowledge-base map +
your codebase conventions.

**Swapping agents mid-project** is one command — `scripts/harness agent codex` (or back with
`scripts/harness agent claude`). Project memory lives in the git-tracked content planes, not
in any agent's chat history, so the new agent picks up exactly where the old one left off.

---

## Bring your own content

`product-context` and `product-codebase` are **your** repos. In `workspace.manifest.local.yaml`
(git-ignored, never pushed) point each at either:

- **a repo you already have** — e.g. an existing codebase, or a knowledge base you maintain; or
- **a new empty repo** you create first. With `gh`:

  ```sh
  gh repo create YOUR-USER/product-context  --private
  gh repo create YOUR-USER/product-codebase --private
  ```

Then `scripts/bootstrap` clones them in. They stay private and separate from the framework —
this repo never contains your content (it's git-ignored). `product-context/` doubles as an
[Obsidian](https://obsidian.md) vault; see `product-context/CLAWVAULT.md` once it's cloned.

> New to it and just want to look around? The shipped `harnesses/` are fully populated, so you
> can read the roles and scripts before bringing any content.

---

## The four harnesses (a double diamond)

| Role | Diamond | Writes to | Reads | MCP |
|---|---|---|---|---|
| **Discovery** | Problem · diverge | `product-context/research/` | everything (read-only) | GitHub |
| **Definition** | Problem · converge | `product-context/requirements/` | research | GitHub |
| **Design** | Solution · diverge→converge | `product-context/specs/` · `design/` | requirements, research | GitHub, Figma |
| **Develop** | Solution · converge | `product-codebase/` | specs (context read-only) | GitHub |

Write-scope shifts left-to-right, from the knowledge base toward the codebase. Switch role any
time with `scripts/harness use <role>`; `scripts/doctor` asserts the wiring.

---

## The embedded design method

Each role ships a **library of design-craft skills + process chapters** that *guide · route ·
create*: the agent knows which mode to run, routes inputs through decision gates (discovery-vs-
research, canvas-first backward-propagation, the Develop-loop sync rules), and **creates** artefacts
into the right place in `product-context` / `product-codebase` — from templates, with provenance,
inside the role's write-scope.

| Role | Skills (invoked by natural language) |
|---|---|
| **Discovery** | `design-discovery`, `design-user-models` |
| **Definition** | `design-journeys`, `design-process-flows`, `design-stories`, `design-ia` |
| **Design** | `design-interaction/-visual/-content/-accessibility/-research/-validation/-governance/-canvas/-wireframe`, `design-screen-compose` + `figma-*`, `design-foundation-library`, `design-prototype` |
| **Develop** | `design-component-library` |
| **All roles** (from base) | `design-lint` · `design-query` · `workflow-update` |

Each role's `process/00-overview.md` is its method index; the per-mode chapters under `process/` are
the SSOT that the `workflow-update` skill keeps in lockstep with the skills.

---

## Daily use

```sh
scripts/harness use <role> [--agent claude|codex]   # recompose the workspace for a role
scripts/harness agent <agent>  # swap agent mid-project, keep the active role
scripts/harness status         # show the active role/agent + resolved glue
scripts/doctor                 # assert structural invariants + adapter parity (exits 0 when healthy)
scripts/scaffold-context       # (optional) lay the destination taxonomy into your content repos
scripts/sync-status            # provenance/staleness sweep over product-context
scripts/sync-traceability      # research → requirement → spec → code chain integrity
scripts/graph-compile          # compile the typed knowledge-graph index (+ ClawVault projection)
scripts/graph-compile --check  # graph health: dangling refs, FK/wikilink drift (non-zero on errors)
scripts/tests/run              # regression-test graph-compile against the fixture vault
```

The graph index also rebuilds itself at session start (a `SessionStart` hook in every
harness), so `graph-compile` rarely needs a manual run. `scripts/clawvault-index` remains as
a shim for the ClawVault projection. The vocabulary lives in
[`harnesses/base/GRAPH-SCHEMA.md`](harnesses/base/GRAPH-SCHEMA.md); the architecture rationale
in [`ARCHITECTURE.md`](ARCHITECTURE.md).

---

## Contribute a harness improvement back

The harnesses are shared. If you improve one, send it upstream:

```sh
# one-time: track the upstream you forked from
git remote add upstream https://github.com/joelling/agentic-workspace.git

# make your change on a branch and open a PR to upstream
git switch -c improve-design-harness
#   …edit harnesses/design/…
git commit -am "feat(design): sharpen the spec-writer prompt"
git push origin improve-design-harness          # then open a PR to joelling/agentic-workspace

# pull in others' harness updates any time
git fetch upstream && git merge upstream/main
```

Because your credentials, content, and runtime glue are all git-ignored, your fork's `main`
stays clean — just the framework — so it always merges cleanly with upstream.

---

## Topology

```
agentic-workspace/              ← THIS repo (the shared framework you fork)
├── harnesses/                  ← control plane — edit & PR back upstream
│   ├── base/                   ← shared machinery + cross-cutting skills every role inherits
│   ├── discovery/ definition/ design/ develop/   ← each: CLAUDE.md · ROLE.md · process/ · skills/ · scopes · adapters/{claude,codex}
├── scripts/                    ← harness · doctor · bootstrap · mcp/* · scaffold-context · sync-* · clawvault-index
├── workspace.manifest.yaml     ← template; copy → .local and point at YOUR repos
├── CLAUDE.root.template.md     ← how the root context is composed on each switch
├── .env.example  ·  README.md
│   ── git-ignored, yours, brought in at runtime ──
├── product-context/            ← YOUR knowledge base (research → requirements → specs)
└── product-codebase/           ← YOUR code
```

**Tracked** (the framework): `harnesses/`, `scripts/`, the manifest template, the context
template, `.env.example`. **Never tracked** (yours / machine-local): `product-context/`,
`product-codebase/`, `.env`, `workspace.manifest.local.yaml`, and the runtime glue
(`.claude`, `.mcp.json`, `CLAUDE.md`, `.codex`, `.agents`, `AGENTS.md`, `.harness`, `.audit/`).

---

## How it works (one paragraph)

`scripts/harness use <role> [--agent claude|codex]` composes both agent surfaces at the root
from one canonical content set: it assembles `.claude/` (role adapter settings + shared base
hooks + a base ∪ role union of skills and commands) and `.mcp.json` for Claude Code, and
`.codex/` + `.agents/skills` + a generated `AGENTS.md` (base brain + role brain inlined,
volatile maps directive-read) for Codex, then records `role agent` in `.harness`. Role
write-scopes are canonical in each role's `scopes` manifest — enforced natively by the claude
adapter's `settings.json` globs and on codex by the `scope-guard.sh` PreToolUse hook — and
`scripts/doctor` fails on any drift between the two adapters (MCP servers, hooks, scopes).
Credentials are per-harness via env vars mapped in the shared `scripts/mcp/*` launchers —
prefer a **local** MCP server for sensitive client data, since a remote one is data egress.
