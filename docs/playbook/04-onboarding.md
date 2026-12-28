<!-- artifact: playbook ch.04 | mode: onboarding | updated: 2026-10-23 | evidence: README.md, installer/bin/create-agentic-workspace.js, harnesses/base/commands/setup.md, scripts/bootstrap, scripts/install-git-hooks, scripts/harness, scripts/doctor, .env.example, workspace.manifest.yaml -->

# 4 · Getting Started (Onboarding)

← [Architecture](03-architecture.md) · [Index](00-index.md) · next → [The four roles](05-the-four-roles.md)

This chapter takes you from zero to a working, role-activated workspace, then through a first
session, and finally through the failures you are most likely to hit. It expands the README's
[Quick start](../../README.md#quick-start) with the *why* behind each step.

## Prerequisites

**Required:** `git`, a CLI agent (e.g. [Claude Code](https://claude.com/claude-code)), and a GitHub
account. **Optional:** [`gh`](https://cli.github.com/) (repo creation), `docker` (to run the GitHub
MCP server), `shellcheck` (to lint the scripts), and Obsidian + ClawVault (for the human view of
`product-context`). — [`README.md`](../../README.md):24–27

## The guided path (recommended): installer + `/setup`

Since the installer landed, the fastest way in is one scaffold command and a conversation —
with two doors, so the framework repo can stay private:

```sh
# Door 1 — you were handed a snapshot installer file (no GitHub/npm access needed):
npx -y file:./create-agentic-workspace-<version>.tgz my-project

# Door 2 — you have collaborator access to the framework repo:
npm create @joelling/agentic-workspace my-project   # clone; framework kept as 'upstream'

cd my-project && claude                              # open your CLI agent at the root
# then, inside the agent:  /setup
```

The initializer is deterministic and choice-free — the snapshot artifact
(built by `scripts/package-installer`, committed content only via `git archive`) scaffolds
a fresh root repo of your own; the collaborator package clones with your git credentials
and keeps the `upstream` remote for framework updates. Both record `.framework-version` and
compose the `discovery` role so `.claude/` and the `/setup` command exist. Everything that
needs judgment lives in **`/setup`** ([`harnesses/base/commands/setup.md`](../../harnesses/base/commands/setup.md)):
it detects your environment, asks greenfield-vs-link-vs-look, creates or links the two
content repos (created remotely via `gh`/`glab`, **cloned** in by `scripts/bootstrap` —
never `git init`), walks you past `.env` without ever touching token values
(`scripts/env-check` reports presence only), seeds the starter skeleton
(`scripts/scaffold-context`), composes your chosen role, and gates on a green
`scripts/doctor`. It is safely re-runnable — each step checks before acting, so a failed
run resumes where it stopped.

The manual paths below remain fully supported (the guided path is automation over them) and
explain the *why* behind each step.

## The path: just looking vs. real setup

There are two ways in. Pick based on your goal.

### Path A — "just looking around" (no content needed)

The shipped `harnesses/` are fully populated, so you can explore before bringing any content:

```sh
git clone https://github.com/joelling/agentic-workspace.git
cd agentic-workspace
scripts/harness use design      # activate any role to see its composed brain
scripts/harness status          # confirm the symlinks resolved
scripts/doctor                  # will note that content repos are absent — that's fine
```

Then read `CLAUDE.md` (the composed brain), the role's `process/00-overview.md`, and its
`skills/`. `doctor` will emit `note  product-context absent` rather than a failure — content
repos are optional for exploration.

### Path B — full setup (bring your own content)

The six-step setup from the README ([`README.md`](../../README.md):29–50), annotated:

```sh
# 1. Fork joelling/agentic-workspace on GitHub, then clone YOUR fork:
git clone https://github.com/YOUR-USER/agentic-workspace.git
cd agentic-workspace
```
Fork first (don't clone upstream directly) so you can PR harness improvements back and pull updates.

```sh
# 2. Add credentials for the harnesses' MCP servers (never committed):
cp .env.example .env
#    edit .env → set GITHUB_TOKEN (and FIGMA_TOKEN if you use the Design or Develop harness)
```
`.env` is git-ignored everywhere and unreadable to the agent (`Read(.env)` is denied). Two
variables are defined: `GITHUB_TOKEN` (all harnesses) and `FIGMA_TOKEN` (Design and Develop;
optional, used only for the Figma REST fallback). The file also has commented, optional slots for
Develop's code-plane MCP servers. Scope the GitHub token minimally to the repos this workspace uses.
([`.env.example`](../../.env.example))

```sh
# 3. Point the workspace at YOUR content repos:
cp workspace.manifest.yaml workspace.manifest.local.yaml
#    edit the two URLs → your product-context and product-codebase repos
```
The tracked `workspace.manifest.yaml` is a template with placeholder URLs; your real URLs go in
`workspace.manifest.local.yaml` (git-ignored). `bootstrap` prefers the `.local` file and
**refuses to run on placeholder URLs** ([`scripts/bootstrap`](../../scripts/bootstrap):74–81). Each
entry can be a
repo you already have, or a new empty repo you create first (e.g. with
`gh repo create YOUR-USER/product-context --private`).

```sh
# 4. Clone your content into place:
scripts/bootstrap                # or: scripts/bootstrap --check   (dry run, no network)
```
`bootstrap` clones each content repo at its pinned `ref` and skips repos already present.
Use `--check` to see what *would* be cloned without touching the network. A new empty repo has no
commits, so no branch exists for `ref` yet. Git reports `Remote branch main not found` for it, and
`bootstrap` then clones it without a branch, puts the clone on `ref` and sets its upstream. Your
first commit lands on `ref`, and a plain `git push` creates the branch on the remote. If the repo
has commits but no `ref`, `bootstrap` stops and asks you to check the `ref` in the manifest.
After cloning it also runs
`scripts/install-git-hooks`, which wires the write-scope pre-commit guard into each content repo
(see [Chapter 7](07-using-it-daily.md#when-a-commit-is-blocked--the-write-scope-guard)) — re-run
that script any time if `doctor` says the hook is missing.

```sh
# 5. Activate a role and check the wiring:
scripts/harness use design       # discovery | definition | design | develop
scripts/doctor                   # exits 0 when everything is wired correctly
```
Step 5 composes both agent surfaces at the root, whichever agent you use. It symlinks the active
harness's machinery into `.claude/`, `.codex/` and `.agents/`, regenerates the composed `CLAUDE.md`
(base rules + role brain + your knowledge-base map + your codebase conventions), and generates
`AGENTS.md` for Codex.

```sh
# 6. Launch your CLI agent from the workspace root.
```

### Optional: scaffold the destination taxonomy

If your content repos are empty, `scripts/scaffold-context` lays the destination folder structure
(with `.gitkeep`s) into `product-context` / `product-codebase` so each role has somewhere to write.
It also seeds the starter entry files where they are absent: `INDEX.md`, `README.md`, the
architecture files, `product-codebase/CLAUDE.md` and each repo's `.gitignore`. It is optional and
idempotent, and never overwrites an existing file.

## Your first session

1. **Pick a role by where you are in the chain** (full guide in [Chapter 8](08-when-to-use-what.md)).
   Starting a new product? Activate **discovery**. Implementing an approved spec? Activate
   **develop**.
2. **`scripts/harness use <role>`**, then **`scripts/doctor`** to confirm the wiring.
3. **Launch the agent from the workspace root** so it loads the composed `CLAUDE.md`.
4. **Read before you write.** The base rule: read `product-context/INDEX.md` first — it is the map of
   what lives where ([`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)).
5. **Invoke a mode by natural language.** E.g. in Discovery: "start discovery" or "process these
   interviews"; in Develop: "implement SPEC-…". The skill triggers on your phrasing (see
   [Chapter 6](06-the-design-method.md)).
6. **Let the gaps surface.** If the agent can't trace an output to its upstream, it flags a gap
   rather than inventing one — that is working as designed.
7. **Commit within one repo** with `/commit` (Conventional Commits), and remember the two human
   gates: you approve specs, and you merge PRs.

## Troubleshooting

| Symptom | Cause | Fix |
|---|---|---|
| `doctor: FAIL  harnesses/<role> has its own .git` | A harness was accidentally initialised as a repo | `rm -rf harnesses/<role>/.git` (doctor prints this) |
| `doctor: FAIL  stray .git: <path>` | A repo was cloned/initialised somewhere it shouldn't be | Remove the stray `.git`; only root + the two content repos may have one |
| `doctor: FAIL  .claude is not an assembled directory` | No role active, or glue clobbered | `scripts/harness use <active-role>` |
| `doctor: FAIL  root CLAUDE.md ... does not name active role` | `CLAUDE.md` hand-edited or stale | Re-run `scripts/harness use <role>` — it regenerates `CLAUDE.md` |
| `bootstrap: '<path>' still has a placeholder URL` | Manifest not pointed at your repos | Edit `workspace.manifest.local.yaml` with real URLs |
| Cross-cutting skill missing | Root surfaces stale | `scripts/harness use <role>` (recomposes base ∪ role) |
| Agent can't read `.env` | By design | Secrets are denied to the agent. The MCP launchers in `scripts/mcp/` read `.env` themselves; `scripts/env-check` reports which variables are set without printing them |
| `doctor: note  stray empty dir(s) in product-context` | An external tool left empty PARA dirs | Advisory only; prune with the `rmdir` command doctor prints |
| `doctor: FAIL  <repo>: git-layer scope hook missing` | Content repo cloned before the guard existed, or hook removed | `scripts/install-git-hooks` (idempotent) |
| `git-scope-guard: commit blocked` in an agent session | The agent staged a path outside the active role's write-scope | Working as designed — the message names the route: `scripts/cross-role commit` with your approval, or `/handoff`; see [Chapter 7](07-using-it-daily.md#when-a-commit-is-blocked--the-write-scope-guard) |
| `git-scope-guard: warning` on your own commit | You committed a path outside the *active role's* scope from a normal shell | Allowed (humans are advised, not blocked) — just confirm the path is intentional |
| CI red on a framework PR | An invariant or fixture broke | Run locally the step that failed; [`.github/workflows/ci.yml`](../../.github/workflows/ci.yml) lists every step: `doctor`, each `scripts/tests/run*` suite, `scripts/evals/run --quiet` and `scripts/quality-gate` |

> **Golden rule when anything looks off:** run `scripts/doctor`. It is safe, leaves the workspace
> unchanged, and its messages name the fix.

---

**Next:** [The four harnesses in depth →](05-the-four-roles.md)
