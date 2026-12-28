<!-- artifact: playbook ch.05 | mode: enablement | updated: 2026-10-22 | evidence: harnesses/*/CLAUDE.md, harnesses/*/process/00-overview.md, harnesses/base/CLAUDE.md, harnesses/base/ROLE.md -->

# 5 · The Four Harnesses in Depth

← [Onboarding](04-onboarding.md) · [Index](00-index.md) · next → [The design method](06-the-design-method.md)

Each role is a self-contained operating environment: a brain (`CLAUDE.md`), an agent-neutral role
statement (`ROLE.md`), a method index (`process/00-overview.md`) plus per-mode chapters, and a
machinery (skills, sub-agents, commands, hooks, permissions — canonical content + per-agent
adapters). This chapter covers the shared
base first, then each role in the order the chain flows.

## The base harness (inherited by all)

`base` is not a role you activate — it is the machinery every role inherits. Composition order is
**base → role** (role overrides base) ([`harnesses/base/README.md`](../../harnesses/base/README.md)).
Base contributes:

- **House rules** — the read-before-write protocol, repo isolation, write-scope doctrine, commit
  conventions, secrets rules, and the design non-negotiables
  ([`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md)).
- **The two human gates** — spec approval and merge approval
  ([`harnesses/base/ROLE.md`](../../harnesses/base/ROLE.md)).
- **The audit hook** — logs every tool-use (Chapter 3).
- **The `/commit` command** — single-repo Conventional Commits.
- **The cross-cutting modes** — `design-lint`, `design-conformance`, `design-query`, `grilling`,
  `quality-loop`, `workflow-update`, plus the `handoff` queue — that ride above
  the role split and are composed into every role's surface at activation
  ([`harnesses/base/process/00-cross-cutting.md`](../../harnesses/base/process/00-cross-cutting.md)).

Everything below is the **role delta** on top of this base.

## The double diamond at a glance

```
   PROBLEM SPACE                                 SOLUTION SPACE
   ◆ diverge     ◆ converge          ◆ diverge → converge     ◆ converge
   Discovery  →  Definition       →       Design           →   Develop
   research/     requirements/            specs/ + design/      product-codebase/
   ───────────────────────────────  write-scope shifts →  ──────────────────────
```

Write-scope shifts left-to-right, from knowledge base toward code
([`README.md`](../../README.md):82–90). Switch role any time with `scripts/harness use <role>`.

---

## Discovery — the problem, diverge

> "The **Discovery** practitioner — the diverge half of the problem diamond. You explore the problem
> space: synthesise research, code interviews, surface needs and jobs-to-be-done." —
> [`harnesses/discovery/CLAUDE.md`](../../harnesses/discovery/CLAUDE.md)

- **Write-scope:** `product-context/research/` only. `inbox/` is human quick-capture you may read and
  clear, but triage outputs land in `research/`. Requirements, specs, design and code belong to
  other roles ([below](#the-rule-that-ties-the-roles-together)).
- **Reads:** everything (read-only). It is the **origin** of the artefact chain — it has no upstream
  design mode ([`harnesses/discovery/process/00-overview.md`](../../harnesses/discovery/process/00-overview.md)).
- **Modes:** `design-discovery` (study-driven processing of raw inputs into structured research —
  `STU-NNN` studies with an objective and an outcome); `design-elicitation` (recurring stakeholder
  sessions — `ELI-NNN` records feeding a rolling `RC-NNN` requirement-candidate register and an
  `OQ-NNN` open-questions register, handed to Definition); `design-user-models` (personas, empathy
  maps, the `JOB-NNN` jobs register, behavioral archetypes, each carrying a confidence tier).
- **Code episodes, not just topics:** a job needs a *situation, a struggle, and a hire*; a theme is
  only a topic, and deriving jobs from themes afterwards produces design principles masquerading as
  jobs. Where the participant already solved the problem somehow, code the **switch timeline** and
  the **four forces** (`push + pull > anxiety + habit`). Anxiety and habit oppose progress, so they
  never arrive as feature requests — and they decide adoption more often than pull does. Forces are
  **collected, not derived**: an unprobed force is recorded `not probed`, never inferred.
- **Signature gate — the routing gate:** applied to *every* new input, in order, first match wins. It
  separates stakeholder **requirement setting** (`design-elicitation`), generative pre-build
  **discovery** (`design-discovery`), and evaluative post-design **research** (Design's
  `design-research`, handed off). An input citing a specific persona/story/screen/prototype *in order
  to evaluate it* is Research. Otherwise the **speech-act test** decides: text dominated by
  *requiring, deciding, objecting, scoping* is elicitation; text dominated by *recounting, describing,
  experiencing* is discovery. It judges speech acts, **not room composition** — transcripts usually
  arrive with no speaker labels, so who was present is rarely observable.
- **Other gates:** RQ1 is the only required field to open a study; an `evidence-grounded` persona must
  cite ≥1 concluded study. **Confidence-gated routing** — a single source, inferred attribution, heavy
  transcription corruption, or an input that changes register partway means
  **split or ask, never pick a container**. **Split before force** — most workshops are mixed
  (domain education *and* requirement
  setting) and are filed across both containers with the evidence stored once and referenced.
- **Two things elicitation must never do:** carry research apparatus (no research questions,
  hypotheses or verdicts — a one-line purpose is the whole ceremony), and let a stakeholder's claim
  about users count as evidence (it is tagged `needs-research` and can never ground a persona).
- **Commands / sub-agents:** `/synthesise-research`, `/triage-inbox`; `research-synthesiser`,
  `interview-coder`.

## Definition — the problem, converge

> "The **Definition** practitioner — the converge half of the problem diamond. You turn research into
> requirements: deciding what the problem actually is and what must be true of any solution." —
> [`harnesses/definition/CLAUDE.md`](../../harnesses/definition/CLAUDE.md)

- **Write-scope:** `product-context/requirements/` only. You derive from `research/`; you
  never edit it to fit a requirement.
- **Modes:** `design-journeys` (tech/UI-agnostic journey maps, service blueprints, task flows);
  `design-process-flows` (business-process logic + the `BR-NN` business-rules register and its twin
  the `EXC-NN` exception register); `design-stories` (per-story `DS-NNN` SSOT files with AC, edges,
  INVEST audit, indexed by the story map); `design-ia` (screen inventory `SCR-NNN`, sitemap,
  navigation, RBAC, data dictionary, notifications, integration register `INT-NN`, data-flows
  `DF-NN`) ([`harnesses/definition/process/00-overview.md`](../../harnesses/definition/process/00-overview.md)).
- **The four shapes — don't conflate them:** journey map (whole arc, person's view) · service
  blueprint (whole arc, system's view) · task flow (one activity, person's view) · process flow
  (one activity, system's view). A blueprint is to a journey what a process flow is to a task flow.
  Task flows carry the happy path and **point at** forks and failures; `design-process-flows`
  enumerates them and registers them as `BR-NN` / `EXC-NN`.
- **Jobs route by dimension, not wholesale:** *functional* → task flow → process flow → stories;
  *emotional* → the journey stage's emotional arc, then story AC; *social* → constraints. job →
  journey is **many-to-many** — only functional dimensions earn a flow. Jobs carry `JOB-NNN`
  (Discovery) and each flow declares `Serves job:`; the coverage gate resolves against that edge, so
  an emotional job with no journey stage is dropped silently.
- **Signature discipline — per-flow verticals:** work one JTBD at a time through
  process-flows → stories → IA; each vertical **extends** the shared registers (never forks them).
- **The most important gate — tech/UI-agnostic:** journeys and stories name no screens, buttons, or
  UI patterns. Cardinality keeps the story spine agnostic: an exception → a story AC (`[EXC-NN]`); an
  integration → a `depends-on` edge (`[INT-NN]`); a data-flow → a `moves-data` edge (`[DF-NN]`).
- **Other gates:** every screen traces back to ≥1 story or task flow; every business rule has a
  source; every story carries an INVEST audit.
- **Commands:** `/draft-requirement`, which drafts from a requirement candidate (`RC-NNN`) or from research through the mode that owns it. No sub-agent.

## Design — the solution, diverge → converge

> "The **Design** practitioner — spanning the solution diamond (diverge → converge). You turn
> requirements into **specs** (the contracts that drive code) and the **design artefacts** that
> accompany them. Figma is available in this harness." —
> [`harnesses/design/CLAUDE.md`](../../harnesses/design/CLAUDE.md)

- **Write-scope:** `product-context/specs/` and `product-context/design/`. **Shared-write exception:** the `figma-readiness` field on
  `screen-inventory.md` rows, set by the `design-canvas` readiness handshake.
- **Modes — four groups** ([`harnesses/design/process/00-overview.md`](../../harnesses/design/process/00-overview.md)):
  - *Craft* (→ `design/`): `design-interaction`, `design-visual`, `design-content`,
    `design-accessibility`, `design-research`, `design-validation`, `design-governance`.
  - *System architecture* (skill-carried): `design-architecture` — owns the architecture family
    (`specs/architecture/INDEX.md` + **stack · data · runtime · security · operations · quality**),
    **sharded by concern from day 0** and grown, never a single doc that must later be split.
    Holds provider bindings, offline/idempotency contracts, security posture, ops, the NFR matrix,
    ADR refs, and designed-but-unshipped subsystem design (status-tagged — the SSOT until the code
    lands); mirrors evict to richer SSOTs via `/handoff`. Anchors key on `§INT-NN`, never on
    position. `snapshot-slice` pins the whole family into each sprint freeze.
  - *Synthesis & the Develop loop*: `design-canvas` (the per-screen spec + sprint manifest) →
    Figma screens (a designer, or `design-screen-compose`) → `design-prototype`.
  - *Figma library (continuous)*: `design-foundation-library` umbrella over the `figma-*` sub-skills.
- **Signature rule — the spec references Figma for visual truth:** the spec names the frame and file
  id and holds only behaviour/states/a11y/offline/AC inline; it never transcribes layout.
- **Signature gate — human approval of specs:** a new/changed spec becomes a contract only after a
  human approves it; drafts stay `status: draft`. Also: never codify a `GP-NNN` principle on fewer
  than 3 independent sources; foundation-library Phase A must complete before per-sprint composition;
  a new persona needed mid-design is a **hard block** — Discovery must run first.
- **Commands / sub-agents:** `/draft-spec`, `/spec-now`; `spec-writer`, `design-critic`.

## Develop — the solution, converge

> "The **Develop** practitioner — the converge half of the solution diamond. You implement approved
> specs in the codebase. You are the **only** role with write access to `product-codebase/`." —
> [`harnesses/develop/CLAUDE.md`](../../harnesses/develop/CLAUDE.md)

- **Write-scope:** `product-codebase/` only; the design-system mode scopes itself further to
  `product-codebase/src/design-system/`. It consumes specs, and amends one
  only with your approval.
- **Modes:** `design-component-library` — the code-side mirror of the Figma design system (Style
  Dictionary tokens generated from Figma variables, framework components, the `figma-mapping.json`
  bridge, optional Code Connect) — and `implement-screen` — each screen built 1:1 from its Figma
  frame with construction parity, proven by a `scripts/parity-diff` frame-vs-screen diff. Around
  the build sit four **method & gate modes** (chapters 20–23): `codebase-design` (deep modules at
  clean seams — the shared module/interface/seam vocabulary), `tdd` (red→green vertical slices at
  pre-agreed seams; each AC → ≥1 legibly-named test), `diagnosing-bugs` (the six-phase
  feedback-loop discipline; regression test before fix), and `quality-conformance` (the
  product-plane ISO 5055 gate: `audit:code` + the rule→CWE→characteristic manifest in product
  CI). The day-to-day implementation loop is
  the `/implement-spec` command — now test-first —
  plus the `code-reviewer` / `test-author` sub-agents; `code-reviewer` reviews along two axes
  (Spec ∥ Standards + the classic code-smell baseline)
  ([`harnesses/develop/process/00-overview.md`](../../harnesses/develop/process/00-overview.md)).
- **Signature rule — the asymmetry rule (enforced):** if a spec is wrong, amend the spec first,
  with your approval; do not diverge silently in code.
- **Signature gates:** no bootstrap/generation without a `SPEC-<area>-<n>` fixing the stack and first
  slice; branch per spec (`spec/SPEC-<area>-<n>`); a **human gates the PR merge** — never self-merge
  to a protected branch; tokens are generated from Figma, never authored.
- **Two spec-originated principles it consumes (never reinvents):** the offline-write policy
  (unconditional → queue / refusable → block) and RPC idempotency (status-gate else client key).
- **Code-plane grounding (the Develop delta on "reference the richer SSOT"):** joins and key
  mappings resolve against the **schema SSOT** (a per-product schema-MCP slot, else the migration
  files) — an unresolvable relationship is a flagged gap, not a guess; callers of a modified
  shared symbol are **enumerated** (language-server MCP slot, else search) and re-checked by
  `code-reviewer` (the blast-radius check); test fixtures use **disjoint per-entity ID ranges**
  so a mis-joined key fails red instead of passing on coincidence; and a post-edit hook runs the
  product's declared `verify:fast` check after every codebase edit, feeding failures back
  ([`harnesses/develop/CLAUDE.md`](../../harnesses/develop/CLAUDE.md),
  [`harnesses/develop/hooks/verify-edit.sh`](../../harnesses/develop/hooks/verify-edit.sh)).

---

## The rule that ties the roles together

Every file has one owning role. When a task needs a small change in another role's file, the agent
asks you, makes the change, commits it on its own with a `Cross-role:` label and leaves the owner a
note. New artefacts and larger work go to the owner as a handoff. The full rule is *Write-scope* in
[`harnesses/base/CLAUDE.md`](../../harnesses/base/CLAUDE.md), and
[Chapter 7](07-using-it-daily.md#changing-another-roles-file) shows it in use.

This is what keeps each artefact owned by exactly one role, and the chain
research → requirement → spec → code walkable end to end.

---

**Next:** [The embedded design method →](06-the-design-method.md)
