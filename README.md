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

## Install — step by step (Mac)

No terminal experience needed: every command below is copy-paste, and every step says what
you should see. (On Linux or Windows-WSL the same flow works — swap the Homebrew bits for
your package manager. Native Windows isn't supported.)

### 1 · What you need first

**Open Terminal.** Press `⌘ + Space`, type `Terminal`, press Return. That black window is
where you'll paste the commands below.

**Homebrew** — the "app store for developer tools" on a Mac. Check if you have it:

```sh
brew --version
```

If you see a version number, you have it. If you see `command not found`, install it with the
one-line command at [brew.sh](https://brew.sh) (it will ask for your Mac password — that's
normal), then re-run the check.

**Node** — the runtime that powers the `npm create` command. Check:

```sh
node --version
```

A version number (v18 or higher) means you're set. `command not found` means:

```sh
brew install node
```

**Git** — the tool that versions your files. Check:

```sh
git --version
```

If macOS pops up a window offering to install "command line developer tools", click
**Install** and wait — that *is* the git install.

**Claude Code** — the AI agent this workspace drives. Install it from
[claude.com/claude-code](https://claude.com/claude-code) and sign in once.

**A GitHub account** — your project's files will live in repositories ("repos" — versioned
folders) on [github.com](https://github.com). Sign up if you don't have one; free is fine.

### 2 · Create your workspace

You should have been given an **installer file** — it's named like
`create-agentic-workspace-0.2.0-snapshot.a1b2c3d.tgz`. Save it somewhere easy, e.g. your
Downloads folder. (Don't double-click it — it's run by the command below, not opened.)

Go to wherever you keep projects — for example your Documents folder:

```sh
cd ~/Documents
```

Then create the workspace from the installer file (replace `my-project` with any name you
like — no spaces — and match the file name you were given). The `file:` prefix and the
quotes matter; copy the shape exactly:

```sh
npx -y "file:$HOME/Downloads/create-agentic-workspace-0.2.0-snapshot.a1b2c3d.tgz" my-project
```

You should see:

```
  mode:   bundled snapshot → fresh repo (no upstream)
  ✓ new git repo created with an initial commit
  ✓ 'discovery' role composed (.claude/ + CLAUDE.md ready)

Done! Your agentic workspace is ready at …
```

Everything is inside the file — this step needs no internet, no GitHub account, and no
sign-ins.

> **Have collaborator access to the framework repo instead?** Then you don't need the
> file: `npm create @joelling/agentic-workspace my-project` clones the framework with
> your own GitHub access and keeps it connected as an `upstream` remote you can pull
> framework updates from. (The hand-me-a-file route gets updates by being handed a newer
> file.)

### 3 · Open it in Claude Code

```sh
cd my-project
claude
```

(Or open the Claude Code app and choose the `my-project` folder.) The first time, Claude
Code asks whether you trust this folder — answer **Yes**; that prompt is expected.

### 4 · Run /setup and follow along

In Claude Code, type:

```
/setup
```

An onboarding assistant takes it from there. It checks your machine, then asks a handful of
questions — new project or existing repos, GitHub sign-in, what to name things, which role
to start in — and it **asks before doing anything on your behalf** (like creating a repo or
pushing files). Credentials are yours alone: it will point you at the `.env` file to paste
tokens into yourself, and never reads them.

### 5 · You're done when…

`/setup` ends with a green health check:

```
doctor: OK — all invariants hold
```

…and tells you your first move for the role you picked (e.g. in Discovery: drop notes into
`product-context/inbox/` and say *"triage the inbox"*).

### If something goes wrong

- **`npm: command not found`** → step 1's Node install didn't happen; run `brew install node`.
- **`Permission denied` naming the `.tgz` file** → the `file:` prefix was dropped from the
  step-2 command (older npm versions then try to run the file directly). Re-copy the
  command exactly, `file:` included.
- **macOS pops a permissions window** (folder access, developer tools) → approve it and
  re-run the command; that's the OS, not an error.
- **`/setup` says a tool is missing** → it names the exact install command; run it, then
  run `/setup` again — it picks up where it left off.
- Anything else → run `scripts/doctor` in the workspace folder; its messages name the fix.
  The full troubleshooting table lives in
  [`docs/playbook/04-onboarding.md`](docs/playbook/04-onboarding.md).

---

## Share the framework (maintainers)

The repo can stay **private** — sharing happens by artifact, not by repo access. Build the
self-contained snapshot once:

```sh
scripts/package-installer            # snapshot HEAD → dist/create-agentic-workspace-<v>.tgz
scripts/package-installer v0.2.0     # …or snapshot a tag
```

(On a Mac you can also just double-click `scripts/package-installer.command`.) The payload is
cut with `git archive`, so it contains **committed content only**: `.env`,
`product-context/`, `product-codebase/` and `.audit/` can never leak into an artifact. Then
pick a door — all three keep the repo private:

| Door | How they install | Setup |
|---|---|---|
| **Hand off the file** | `npx -y "file:./create-agentic-workspace-<v>.tgz" my-project` | none — send the `.tgz` any way you like |
| **Hosted URL** | send the install page `https://agentic-workspace-one.vercel.app/` — its **copy** button hands over a version-pinned command | `scripts/deploy-hosting` (Vercel) — see below |
| **Collaborator (npm)** | `npm create @joelling/agentic-workspace my-project` | give them repo read access; they clone with their own git creds |

**Hosted URL (nicest for handing out):** serve the snapshot at a stable public link so people
just visit one page and click **copy**:

```sh
export VERCEL_TOKEN=…                 # https://vercel.com/account/tokens
scripts/deploy-hosting                # build snapshot + deploy to Vercel prod
scripts/deploy-hosting --assemble     # or: just build the static site, deploy it yourself
```

The page's copy button pins the exact release (`…/create-agentic-workspace-<version>.tgz`), an
**immutable** URL — so a re-install after a new release always fetches the newest build. This
matters because `npx` caches a remote tarball by its URL and never revalidates it: a bare
`latest.tgz` (still served, for muscle-memory and scripts) is a *mutable* URL that repeat
installers can silently re-run from a stale cache. Hand out the page, not `latest.tgz`.

One-time Vercel setup: create a project, then set `VERCEL_TOKEN` (+ `VERCEL_ORG_ID` and
`VERCEL_PROJECT_ID`, from `npx vercel link`) as env vars locally or as repo secrets. With the
secrets set, every `v*.*.*` tag auto-deploys the snapshot *and* publishes the collaborator
package *and* attaches the `.tgz` to the GitHub Release
(`.github/workflows/publish-installer.yml`). Only a *public* URL is anonymous — the framework
files are downloadable by anyone with the link (the repo stays private; the artifact does
not gate its contents). Any static host works; Vercel is just the wired default.

**Hand this to whoever's installing:** [`docs/INSTALL.md`](docs/INSTALL.md) — the plain-English,
Mac, step-by-step guide (swap in your hosted URL first).

---

## Manual install (advanced)

The guided path above is just automation over these six steps — they still work anywhere
`sh` and `git` do:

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

Step 5 composes **both agent surfaces** at the root from the role's canonical content plus
its thin per-agent adapter: Claude Code boots from an assembled `.claude/` + `CLAUDE.md`;
Codex boots from `.codex/` + `.agents/skills` + a generated `AGENTS.md`. Either way the
agent starts with: base rules + the active role's brain + your knowledge-base map + your
codebase conventions.

**Swapping agents mid-project** is one command — `scripts/harness agent codex` (or back with
`scripts/harness agent claude`). Project memory lives in the git-tracked content planes, not
in any agent's chat history, so the new agent picks up exactly where the old one left off.

---

## Bring your own content

`product-context` and `product-codebase` are **your** repos — and connecting them is
exactly what `/setup` automates (create-or-link, clone via `scripts/bootstrap`, scaffold the
starter skeleton). Doing it by hand instead: in `workspace.manifest.local.yaml` (git-ignored,
never pushed) point each at either:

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
time with `scripts/harness use <role>`; `scripts/doctor` asserts the wiring. When one task needs a
small change in another role's file, the agent asks you and commits it with `scripts/cross-role`.

---

## The embedded design method

Each role ships a **library of design-craft skills + process chapters** that *guide · route ·
create*: the agent knows which mode to run, routes inputs through decision gates (discovery-vs-
research, canvas-first backward-propagation, the Develop-loop sync rules), and **creates** artefacts
into the right place in `product-context` / `product-codebase` — from templates, with provenance,
inside the role's write-scope.

| Role | Skills (invoked by natural language) |
|---|---|
| **Discovery** | `design-discovery`, `design-elicitation`, `design-user-models` |
| **Definition** | `design-journeys`, `design-process-flows`, `design-stories`, `design-ia` |
| **Design** | `design-interaction/-visual/-content/-accessibility/-research/-validation/-governance/-canvas`, `design-architecture`, `design-screen-compose` + `figma-*`, `design-foundation-library`, `design-prototype` |
| **Develop** | `design-component-library` · `implement-screen` · `codebase-design` · `tdd` · `diagnosing-bugs` · `quality-conformance` |
| **All roles** (from base) | `design-lint` · `design-conformance` · `design-query` · `grilling` · `quality-loop` · `workflow-update` |

Each role's `process/00-overview.md` is its method index. Each fact about a mode lives in one
place: the skill holds the steps and rules the agent runs, and the mode's chapter under `process/`
holds why it is shaped that way and how it connects to the others. The `workflow-update` skill keeps
it that way. Base, Develop and Definition follow this layout, as do Design's modes outside
Figma; Discovery and Design's Figma modes are being moved to it.

---

## Daily use

```sh
scripts/harness use <role> [--agent claude|codex]   # recompose the workspace for a role
scripts/harness agent <agent>  # swap agent mid-project, keep the active role
scripts/harness status         # show the active role/agent + resolved glue
scripts/doctor                 # assert structural invariants + adapter parity (exits 0 when healthy)
scripts/cross-role check <path>  # may the active role change this file, and who owns it?
scripts/install-git-hooks      # (re)wire the git-layer write-scope hook into the content repos
scripts/scaffold-context       # (optional) lay folders + starter entry files into your content repos
scripts/package-installer      # build the pass-around snapshot installer into dist/
scripts/sync-status            # files with no provenance header, and files older than the evidence they cite
scripts/sync-traceability      # flag specs and requirements whose text cites no upstream
scripts/parity-diff a.png b.png  # frame-vs-screen pixel diff (implement-screen evidence; stdlib-only)
scripts/plan-tasks 0 --status  # sprint build-order board: --markdown seeds the freeze, --delta names a revision's changes
scripts/graph-compile          # compile the typed graph index (+ ClawVault projection, INDEX.md block)
scripts/graph-compile --check  # graph health: dangling refs, FK/wikilink drift (non-zero on errors)
scripts/graph-gate             # staged strictness: advisory < 100 notes, FAILING at ≥ 100 (stage 1)
scripts/quality-gate           # ISO 5055 weakness gate over the framework's own sh+python code (docs/ISO-5055.md)
scripts/iso5055-scan           # the scanner underneath (CWE × characteristic; --json; reasoned waivers)
scripts/tests/run              # regression-test graph-compile against the fixture vault
scripts/tests/run-quality      # fixture-test the weakness scanner + quality gate
scripts/tests/run-handoff      # fixture-test handoff commits (own record only) and routing
scripts/tests/run-audit        # fixture-test audit-log redaction, truncation, and file mode
scripts/tests/run-composition  # fixture-test sync-composition against a temp product-context repo
scripts/tests/run-status       # fixture-test sync-status headers and staleness against a temp vault
scripts/tests/run-retirement   # fixture-test sync-retirement against a temp vault
scripts/tests/run-token-names  # every token name in harnesses/ and docs/ follows the figma-tokens schema
scripts/tests/run-scope        # fixture-test both write-scope enforcement layers
scripts/tests/run-cross-role   # fixture-test the approved cross-role commit and everything it refuses
scripts/tests/run-compose      # smoke every role × agent composition, the /setup gate, role switch, scope drift (committed HEAD)
```

On Claude Code the graph index also rebuilds itself at session start (a `SessionStart` hook
in every role's Claude adapter), so `graph-compile` rarely needs a manual run there. Codex has
no `SessionStart` event, so on Codex run it yourself after editing the corpus.
`scripts/clawvault-index` remains as a shim for the ClawVault projection. The vocabulary lives in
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
├── scripts/                    ← harness · doctor · bootstrap · env-check · mcp/* · scaffold-context · sync-* · clawvault-index
├── templates/                  ← starter-context / starter-codebase seeds for fresh content repos
├── installer/                  ← the installer bin (@joelling/create-agentic-workspace + the snapshot artifact); excluded from scaffolds
├── workspace.manifest.yaml     ← template; copy → .local and point at YOUR repos
├── CLAUDE.root.template.md     ← how the root context is composed on each switch
├── .env.example  ·  README.md
│   ── git-ignored, yours, brought in at runtime ──
├── product-context/            ← YOUR knowledge base (research → requirements → specs)
└── product-codebase/           ← YOUR code
```

**Tracked** (the framework): `harnesses/`, `scripts/`, `templates/`, `installer/`, the
manifest template, the context template, `.env.example`. **Never tracked** (yours /
machine-local): `product-context/`, `product-codebase/`, `.env`,
`workspace.manifest.local.yaml`, and the runtime glue (`.claude`, `.mcp.json`, `CLAUDE.md`,
`.codex`, `.agents`, `AGENTS.md`, `.harness`, `.audit/`).

---

## How it works (one paragraph)

`scripts/harness use <role> [--agent claude|codex]` composes both agent surfaces at the root
from one canonical content set: it assembles `.claude/` (role adapter settings + shared base
hooks + a base ∪ role union of skills and commands) and `.mcp.json` for Claude Code, and
`.codex/` + `.agents/skills` + a generated `AGENTS.md` (base brain + role brain inlined,
volatile maps directive-read) for Codex, then records `role agent` in `.harness`. Role
write-scopes are canonical in each role's `scopes` manifest — enforced in the Claude tool layer
by the adapter's `settings.json` globs, at the **git layer for every runtime** by a content-repo
pre-commit hook (`git-scope-guard.sh`: agents blocked, humans advised — installed by
`scripts/install-git-hooks` via `bootstrap`), and declared for codex by the `scope-guard.sh`
PreToolUse hook (active once codex loads project-scope hooks; see `harnesses/CODEX-PORT.md`).
`scripts/doctor` fails when a role's `scopes` manifest and its Claude `settings.json` write globs
disagree, when either adapter does not wire the shared hooks, or when the two adapters name
different MCP servers (that last check needs `jq`). The `scripts/mcp/*` launchers read
credentials from the workspace `.env`, and each role's adapters choose which launchers to run.
Prefer a **local** MCP server for sensitive client data, since a remote one is data egress.
