<!-- artifact: playbook ch.01 | mode: enablement | updated: 2026-07-10 | evidence: README.md, harnesses/base/CLAUDE.md -->

# 1 · What the Agentic Workspace Is

← [Index](00-index.md) · next → [Why it's built this way](02-why-it-exists.md)

## In one sentence

The Agentic Workspace is a
**forkable workspace for running a CLI coding agent (e.g. Claude Code) coherently across a product's
whole lifecycle — Discovery → Definition → Design → Develop — with
role-scoped guardrails and a traceable chain from research to shipped code**
([`README.md`](../../README.md):1–5).

## The most important mental shift: it is a framework, not an app

The single most common misunderstanding is to treat this repo as an application. It is not. The base
house rules open by naming exactly what you are operating in:

> "A workspace holding three separate git repositories, not a single application. The root
> directory is the framework repository, the forkable template. It tracks `harnesses/` and
> `scripts/`. Those files configure how the agent behaves, and together they are called the
> **control plane**."
> — [`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)

There is no server to start, no build to run, no `package.json`. The whole product is **Markdown
instruction files + POSIX `sh` scripts + JSON/YAML config**. What it produces is not compiled output
— it is *disciplined agent behaviour*. You "run" it by activating a role and then launching your CLI
agent from the workspace root.

## The two planes

The architecture rests on one idea: separate **how the agent behaves** from **what it works on**.

- **Control plane — the harnesses** (this repo). Role-specific operating environments that govern
  *how* the agent behaves: its instructions, sub-agents, commands, hooks, permissions, and MCP
  wiring. These are **shared** — you fork them and send improvements back upstream.
- **Context plane — your content** (your repos). *What* the agent reads and produces:
  `product-context` (your knowledge base / source of intent) and `product-codebase` (your code).
  These are **yours** — you bring your own and link them in.
  ([`README.md`](../../README.md):7–14)

```
          CONTROL PLANE (shared, forked)          CONTEXT PLANE (yours, git-ignored)
        ┌──────────────────────────────┐       ┌──────────────────────────────────┐
        │  harnesses/  +  scripts/      │  ───▶ │  product-context/  (knowledge)   │
        │  the framework you fork       │       │  product-codebase/ (code)        │
        └──────────────────────────────┘       └──────────────────────────────────┘
             HOW the agent behaves                    WHAT it reads & produces
```

The governing rule, stated as a banner in the README:

> **You fork the framework; you bring your own content.** No single harness writes freely to both
> the knowledge base and the codebase — that asymmetry keeps the chain
> *research → requirement → spec → code* traceable. ([`README.md`](../../README.md):16–18)

Why this matters is the subject of [Chapter 2](02-why-it-exists.md); how it is enforced is
[Chapter 3](03-architecture.md). For now, hold the shape: **framework you share, content you own,
and a deliberate wall between them.**

## The double diamond: four roles

The lifecycle is modelled as a **double diamond** — diverge then converge on the *problem*, then
diverge then converge on the *solution*. Each half-diamond is a **role** (a "harness"):

| Role | Diamond | Writes to | Reads | MCP |
|---|---|---|---|---|
| **Discovery** | Problem · diverge | `product-context/research/` | everything (read-only) | GitHub |
| **Definition** | Problem · converge | `product-context/requirements/` | research | GitHub |
| **Design** | Solution · diverge→converge | `product-context/specs/` · `design/` | requirements, research | GitHub, Figma |
| **Develop** | Solution · converge | `product-codebase/` | specs (context read-only) | GitHub |

— [`README.md`](../../README.md):82–90

Read the "Writes to" column top-to-bottom: **write-scope shifts left-to-right, from the knowledge
base toward the codebase.** You occupy one role at a time and switch with a single command
(`scripts/harness use <role>`). Each role reads broadly but writes narrowly — a Discovery agent can
read the whole corpus but may only *write* research; a Develop agent may only write code.

## What it ships with

Even before you bring any content, the forked repo is a fully worked example:

- **Five harnesses** — `base` (shared machinery every role inherits) plus the four roles.
- **~50 skills** — the embedded design-craft method, invoked by natural language (see
  [Chapter 6](06-the-design-method.md)).
- **A dozen scripts** — role switching, health checks, content bootstrap, and corpus maintenance
  (see [Chapter 7](07-using-it-daily.md)).

> "New to it and just want to look around? The shipped `harnesses/` are fully populated, so you can
> read the roles and scripts before bringing any content." ([`README.md`](../../README.md):75–76)

## What it is *not*

- **Not an application** — no runtime, no deploy target of its own; your code lives in
  `product-codebase`.
- **Not a content store** — your research/specs/code never live in this repo; they are separate,
  git-ignored repos brought in at runtime.
- **Not a single mega-prompt** — behaviour is composed from small, role-scoped files at activation
  time (Chapter 3), not one monolithic instruction blob.
- **Not agent-locked** — agent adapters are thin per-role overlays (`adapters/claude/`, `adapters/codex/`), but each role's
  responsibilities are also stated agent-neutrally in a `ROLE.md`, so another agent could adapt to
  the same roles ([`harnesses/base/ROLE.md`](../../harnesses/base/ROLE.md):3–6).

---

**Next:** [Why it's built this way →](02-why-it-exists.md)
