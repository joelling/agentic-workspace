# External skills port — disposition ledger

> The audit trail for material brought in from the external repo
> **[mattpocock/skills](https://github.com/mattpocock/skills)** (2026-07-21). One disposition
> row per upstream skill — **including every skip, with its rationale** — mirroring the shape of
> [`PORT-AUDIT.md`](PORT-AUDIT.md) (the method port) and [`CODEX-PORT.md`](CODEX-PORT.md) (the
> agent port).
>
> **This file is the single home of the upstream attribution.** Author and repo names are
> deliberately kept OUT of every agent-facing harness surface (CLAUDE.md, skills, process
> chapters, agents) so they cannot leak into product-context or product-codebase artefacts;
> the MIT license's copyright notice is preserved here, where the audit trail lives.

**Source pin:** `mattpocock/skills` @ `main` = `ed37663cc5fbef691ddfecd080dff42f7e7e350d`
(fetched 2026-07-21, raw files, not a clone).
**License:** MIT — "Copyright (c) 2026 Matt Pocock". Ported bodies are adapted derivatives
under that license; this ledger is the attribution record. The upstream LICENSE text permits
use, modification, and redistribution with the copyright notice preserved — preserved here.

## Conventions applied on every port

- **De-brand:** author name, newsletter, `skills.sh` installer, and `/setup-matt-pocock-skills`
  references stripped; attribution lives in this ledger only.
- **House surface:** frontmatter rewritten to the house shape (`name` + folded `description:`
  ending in a quoted `Triggers on:` phrase list, collision-checked against every role menu via
  `scripts/evals/run`); body reshaped to H1 → role/write-scope blockquote → Dependency check →
  workflow → Rules; each new mode lands with its `process/NN-*.md` chapter (the deep SSOT) and
  ≥1 verbatim trigger-fixture row, per `workflow-update`'s "new mode → full scaffolding" rule.
- **Dependency remaps** (upstream reference → house equivalent):

| Upstream reference | House equivalent |
|---|---|
| `CONTEXT.md` (domain glossary / mental model) | `product-context/INDEX.md` + the registers/data-dictionary + `harnesses/base/GRAPH-SCHEMA.md` vocabulary; vault artefacts cited as `[[wikilinks]]` |
| `docs/adr/`, "check ADRs" | `product-context/decisions/` — **read-only** to every role (ADRs are human-committed) |
| Issue tracker / labels / `docs/agents/issue-tracker.md` | stories/slices (`DS-`, `SPEC-<area>-<n>`) + the `/handoff` queue |
| "the `code-review` skill" (tdd's refactor stage) | the `code-reviewer` sub-agent (same doctrine — refactoring belongs to review — house surface) |
| `/improve-codebase-architecture` (diagnosing-bugs phase 6 hand-off) | record the deepening opportunity through `codebase-design`; spec-implicated findings → Design (the asymmetry rule); another role's surface → `/handoff` |
| `agents/openai.yaml` (per-skill packaging) | dropped — this workspace's adapters compose skills per role |
| `#!/usr/bin/env bash` (hitl template) | rewritten POSIX `#!/bin/sh` so the template lands ON `scripts/iso5055-scan`'s scanned surface and passes the armed quality-gate (templates are shipped code; an unscanned shebang would be invisible to the gate) |

## Dispositions

| Upstream (skills/…) | Disposition | Home | Notes |
|---|---|---|---|
| productivity/grilling | port-and-adapt | `harnesses/base/skills/grilling/` | The house "always paired with a recommendation, never a bare question" rule made operational; facts-vs-decisions split kept; `/handoff` wired for cross-role consequences. Cross-cutting row in `base/process/00-cross-cutting.md`. |
| engineering/tdd (+ tests.md, mocking.md) | port-and-adapt | `harnesses/develop/skills/tdd/` + `process/21-tdd.md` | Seams pre-agreed against the driving `SPEC-<area>-<n>` ACs; test-author constraints inherited (each AC → ≥1 legibly-named test; tests only under `product-codebase/`); red-test-reveals-spec-wrong routes to Design (asymmetry rule); refactor stage remapped to `code-reviewer`. |
| engineering/diagnosing-bugs (+ scripts/hitl-loop.template.sh) | port-and-adapt | `harnesses/develop/skills/diagnosing-bugs/` + `process/22-diagnosing-bugs.md` | Six phases kept intact (feedback loop first; regression test before fix at a correct seam). Template POSIX-rewritten (see remap table); usage = copy into `product-codebase/scripts/debug/`, delete at Phase 6 cleanup. Hooks: `/implement-spec` step-5 failures + unattributable parity drift. |
| engineering/codebase-design (+ DEEPENING.md, DESIGN-IT-TWICE.md) | port-and-adapt | `harnesses/develop/skills/codebase-design/` + `process/20-codebase-design.md` | The seam vocabulary tdd/diagnosing-bugs consume; companion docs kept under their upstream names as in-skill reference; design-it-twice's parallel sub-agents sanctioned (main-thread skill). ISO 5055 Maintainability tie-in. |
| engineering/code-review | graft (no new skill) | `harnesses/develop/agents/code-reviewer.md` | Two-axis structure (Spec ∥ Standards, reported under separate headings so neither masks the other) + the Fowler smell baseline grafted into the existing agent; read-only tools, critique-not-rewrite, ISO 5055 characteristic checklist, and the asymmetry closer preserved. Tracker-based spec discovery replaced by the driving `SPEC-<area>-<n>`. |
| productivity/writing-great-skills (+ GLOSSARY.md) | doctrine-merge (no new skill) | `harnesses/base/skills/workflow-update/SKILL.md` + `docs/playbook/10-contributing-and-extending.md` | Predictability-as-root-virtue, description-as-routing-surface, information hierarchy, pruning discipline folded into the authoring doctrine. Upstream's user-invoked/`disable-model-invocation` axis noted, not adopted — this house routes on descriptions gated by `scripts/evals/run`. |
| — (upstream-inspired, not ported) | authored | `harnesses/develop/skills/quality-conformance/` + `process/23-quality-conformance.md` | code-review's standards-axis idea mechanized for the product plane, on the house `iso5055-scan` doctrine (rule→CWE→characteristic manifest, blocking `audit:code`, reasoned waivers). |
| engineering/wayfinder | skip | — | External issue tracker as the planning SSOT breaks the `research → requirement → spec → code` chain; its blocked decision tickets ≈ the existing `handoff --blocked-by`. |
| engineering/triage | skip | — | Tracker-coupled; intake here is `inbox/` + `/triage-inbox` (Discovery) and the handoff queue. |
| engineering/to-spec | skip | — | "No interview, just synthesis" publishing to a tracker conflicts with `/draft-spec`'s grounding + human-approval gates; specs live in `product-context/specs/`. |
| engineering/to-tickets | skip | — | Tracker-coupled; slices/stories are the house work-body. |
| engineering/setup-matt-pocock-skills | skip | — | Installer for the upstream distribution; this workspace composes skills via `scripts/harness use`. |
| productivity/handoff | skip | — | Name + philosophy collision: upstream compacts a session into an OS temp-dir note; the house `handoff` is a durable, git-tracked any-role → any-role queue ("project memory lives in the content planes, not chat history"). |
| engineering/domain-modeling | skip | — | Its artefact (a `CONTEXT.md` glossary) violates **reference the richer SSOT, never mirror it** — the ubiquitous language here IS the data dictionary + registers + `GRAPH-SCHEMA.md`; ADR creation is human-gated. Its stress-test-the-terms session tactics live on in `grilling` + `design-ia` practice. |
| engineering/research | skip | — | Discovery's `STU-NNN` studies with provenance headers, evidence tiers, and the routing gate already cover it more rigorously. |
| engineering/improve-codebase-architecture | skip | — | Develop-side architecture rewrites conflict with the asymmetry rule (architecture belongs to the spec; Design owns it). Its churn×friction scan is noted as a possible future feed for `quality-conformance`'s Maintainability axis. Its "record the deepening opportunity" tail survives inside `diagnosing-bugs` Phase 6 → `codebase-design`. |
| engineering/implement | skip | — | Collides with `/implement-spec` + `implement-screen` (Figma-first, construction parity). |
| engineering/prototype | skip | — | Collides with `design-prototype` (Design role owns prototypes). |
| engineering/ask-matt | skip | — | Personal to the upstream author. |
| productivity/teach | skip | — | Personal-workflow; no house counterpart needed. |
| productivity/grill-me | skip | — | User-invoked twin of `grilling`; the single ported base skill carries both trigger styles. |
| engineering/grill-with-docs | skip | — | Variant of grilling wired to upstream's docs flow; superseded by `grilling` + `design-query` fact lookups. |
| engineering/resolving-merge-conflicts | skip | — | Thin; conflict handling is covered by base repo-isolation rules + normal git practice. |

## Write-scope audit

- `grilling` writes **nothing** (pure method; decisions land in the active role's own artefacts).
- `tdd`, `diagnosing-bugs`, `codebase-design`, `quality-conformance` write **only inside
  `product-codebase/`** — already granted by `harnesses/develop/scopes` +
  `adapters/claude/settings.json` (`Write/Edit(product-codebase/**)`). No scope manifest or
  settings change was needed; no read-only plane is written by any ported body.
- The one executable artefact (`hitl-loop.template.sh`) ships as a **template** under
  `harnesses/develop/skills/diagnosing-bugs/templates/` — on the framework's scanned surface,
  quality-gate-clean — and is *copied into* `product-codebase/scripts/debug/` at use time.
