<!-- artifact: playbook index | mode: enablement | updated: 2026-07-10 | evidence: README.md, harnesses/**, scripts/** -->

# The Agentic Workspace Playbook

> A product-enablement, onboarding, and operating guide for the Agentic Workspace — the forkable
> framework for running a CLI coding agent coherently across a product's whole lifecycle. This
> playbook goes deeper than the [`README.md`](../../README.md): it explains **what** the workspace
> is, **why** it is architected the way it is, **how** to use it, and **when** to reach for which
> role, mode, and script.

The `README.md` is the two-minute pitch and the quick-start card. This playbook is the manual you
read once to build a real mental model, then keep open as a reference. Nothing here is invented —
every claim traces to a file already in the repo, cited inline, the same way the framework asks its
own artefacts to trace to their sources.

---

## Who this is for

| You are… | Start here | Then read |
|---|---|---|
| **New to the workspace** — want to understand it and get running | [01 What it is](01-what-it-is.md) → [04 Onboarding](04-onboarding.md) | [05 Roles](05-the-four-roles.md), [07 Daily use](07-using-it-daily.md) |
| **A practitioner** — using it to do research/design/build work | [08 When to use what](08-when-to-use-what.md) | [05 Roles](05-the-four-roles.md), [06 Method](06-the-design-method.md), [07 Daily use](07-using-it-daily.md) |
| **A lead / operator** — managing a team, a corpus, quality | [09 Operating & management](09-operating-and-management.md) | [02 Why](02-why-it-exists.md), [03 Architecture](03-architecture.md) |
| **A contributor** — improving the framework itself | [10 Contributing & extending](10-contributing-and-extending.md) | [03 Architecture](03-architecture.md), [06 Method](06-the-design-method.md) |
| **In a hurry** — need one fact | [11 Reference & glossary](11-reference.md) | — |

---

## Chapter map

1. **[What it is](01-what-it-is.md)** — the mental model: a framework, not an app; the two-plane
   split; fork the framework, bring your own content; the double diamond.
2. **[Why it's built this way](02-why-it-exists.md)** — the problem of ungrounded agent output, and
   the design theses that answer it (traceability, asymmetric write-scope, reference-don't-mirror,
   human-in-the-loop). The lineage of the method.
3. **[Architecture deep-dive](03-architecture.md)** — repos, composition by symlink + `@`-import,
   write-scope enforced in permissions, MCP wiring, the audit hook, the compiled knowledge-graph
   layer, the ID grammar, and the sprint-closure walker.
4. **[Getting started (onboarding)](04-onboarding.md)** — the end-to-end first run, the "just
   looking" path, a first-session walkthrough, and troubleshooting.
5. **[The four harnesses in depth](05-the-four-roles.md)** — Discovery, Definition, Design, Develop:
   identity, scope, modes, gates, and where each writes.
6. **[The embedded design method](06-the-design-method.md)** — skills-as-modes, the artefact chain,
   the registers and foreign keys, the Develop loop, and the Figma bridge.
7. **[Operating it day-to-day](07-using-it-daily.md)** — switching roles, invoking skills, the slash
   commands, the maintenance scripts, commits, and the two human gates.
8. **[When to use what](08-when-to-use-what.md)** — a decision guide: pick the role, pick the mode,
   and pass the routing gates.
9. **[Operating & management playbook](09-operating-and-management.md)** — running the workspace for
   a team: health checks, readiness gates, sprint snapshots, governance, secrets, and quality.
10. **[Contributing & extending](10-contributing-and-extending.md)** — improving harnesses,
    propagating process changes, and adapting to other agents.
11. **[Reference & glossary](11-reference.md)** — IDs, registers, scripts, skills, file map,
    anti-patterns, and FAQ.

---

## How this playbook relates to the rest of the repo

- The **[`README.md`](../../README.md)** is the entry point and quick start.
- The framework-root **[`ARCHITECTURE.md`](../../ARCHITECTURE.md)** is a plain-language explainer of
  the workspace's design decisions — the two planes, the compiled knowledge graph, and how it grows.
  This playbook goes wider (onboarding, roles, operating); `ARCHITECTURE.md` goes deep on the *why* of
  the structure.
- The per-role **`process/00-overview.md`** files (e.g.
  [`harnesses/design/process/00-overview.md`](../../harnesses/design/process/00-overview.md)) are the
  authoritative **method indices** — the single source of truth (SSOT) for each role's modes, gates,
  and output paths. This playbook summarises and connects them; where they disagree, the `process/`
  chapters win, and are changed only through the `workflow-update` skill.
- The **`SKILL.md`** files under each `harnesses/<role>/.claude/skills/` are the operational
  instructions the agent actually loads. This playbook tells you *which* to reach for and *why*; the
  SKILL files tell the agent *how*.

> Reading convention: **role** means one of the four harnesses (Discovery/Definition/Design/Develop);
> **mode** means a skill invoked by natural language; **script** means a `scripts/*` command you run
> in the shell.
