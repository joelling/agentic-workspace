# Port audit ledger — `design-process-harness-v3` → agentic workspace

Source: `github.com/joelling/design-process-harness-v3` (cloned to `/tmp/dph-v3`).
Every source file gets one disposition — **port-as-is** | **port-and-adapt** | **retire** —
and retirements carry a rationale. This ledger is the audit trail the user asked for: a deep
probe of each file against its own intent and the workspace objective.

## Conventions applied on every port

- **de-brand** — strip/replace `Bob`, `PES…`, `IBM`, `Karpathy`, `toolchain-version`, `v2|v3`,
  the "Design System Project" title, any named client/screen.
- **re-path** — `design/NN_TIER/…` → `product-context/<research|requirements|specs|design>/…`,
  or `product-codebase/src/…` for code. The numbered output dirs do not port; only references do.
- **re-scope** — every skill's writes fall inside its home role's `settings.json` allow-list.
- **reconcile** — BRD → `requirements/`; WIKI/`.backlinks` → **ClawVault** graph; stable IDs kept
  but aligned under the `SPEC-<area>-<n>` / `ADR-<n>` chain.
- **provenance** — outputs carry `<!-- artifact: … | mode: … | updated: … | evidence: …@vN -->`.

## Disposition — base / cross-cutting / infrastructure

| Source | Disposition | Home | Notes |
|---|---|---|---|
| `.claude/skills/design-lint` | port-and-adapt | `harnesses/base/.claude/skills/design-lint` | re-pathed to `product-context`; **advisory** — reports findings, no auto-persist (write-scope safe); scripts reconciled |
| `.claude/skills/design-query` | port-and-adapt | `harnesses/base/.claude/skills/design-query` | WIKI reconciled onto **ClawVault** graph (`scripts/clawvault-index`); `[[wikilinks]]` overlay over `product-context`; `sync-wiki.js` folded into `clawvault-index` |
| `.claude/skills/workflow-update` | port-and-adapt | `harnesses/base/.claude/skills/workflow-update` | retargeted to per-role `process/` + `.claude/skills/` + role `CLAUDE.md` |
| `design/process/19-lint.md`, `20-query.md` | port-and-adapt | `harnesses/base/process/` | distilled into a cross-cutting chapter |
| `.claude/skills/_figma-api-rules.md` | port-as-is | `harnesses/design/.claude/skills/` | shared Figma reference (lives with Design's figma-* skills) |
| `design/scripts/sync-version|manifest|status.js` | port-and-adapt | `scripts/` | consolidated staleness/version protocol, re-pathed to `product-context` |
| `design/scripts/sync-traceability.js` | port-and-adapt | `scripts/` | validates the research→requirement→spec→code chain, re-pathed |
| `design/scripts/sync-retirement.js` | port-and-adapt | `scripts/` | retire-don't-delete pointer integrity, re-pathed |
| `design/scripts/modes.js` | retire (folded) | — | mode→output-path config; the destination taxonomy now lives inline in each skill's create-paths + `scripts/scaffold-context` |

**New workspace scripts authored during the port** (not from source): `scripts/sync-status`,
`scripts/sync-traceability`, `scripts/sync-retirement`, `scripts/sync-composition` (lean,
report-only structural passes over `product-context`); `scripts/sync-base` (propagates base
machinery into every role); `scripts/scaffold-context` (lays the destination taxonomy into the
content planes). All POSIX `sh`, consistent with `doctor`/`bootstrap`/`clawvault-index`.
| `design/scripts/sync-wiki.js` | retire (folded) | `scripts/clawvault-index` | ClawVault index already builds the `[[wikilink]]` graph + reverse index |
| `design/scripts/sync-brd.py` | **retire** | — | no `BRD.xlsx` in this workspace; the aggregated, UI-agnostic requirements view lives natively in `product-context/requirements/` |
| `design/scripts/sync-composition.js` | port-and-adapt | (Design harness) | re-pathed to `product-context/design/figma/`; ported by the Design porter |
| `design/scripts/migrate.js`, `migrate-*.js`, `post-merge-hook.sh` | **retire** | — | v2/v3 toolchain-migration machinery; a fresh workspace has nothing to migrate |
| `design/scripts/ingest-batch.js` | **retire** | — | batch orchestration hard-wired to the `design/01_DISCOVERY/` layout |
| `design/viewer/**` (Vite app) | **retire** | — | redundant with the workspace's ClawVault/Obsidian human view over `product-context` |
| `design/BRD_manifest.md` | **retire** | — | BRD manifest; superseded by `product-context/requirements/` |
| `MIGRATION.md` | **retire** | — | v2/v2.1 upgrade guide; not applicable to a fresh fork |
| `CLAUDE.md` (43 KB orchestration) | port-and-adapt | distributed | pipeline & triggers → each role's `process/00-overview.md`; cross-cutting non-negotiables → `harnesses/base/CLAUDE.md`; Figma rules + Develop-loop tables → Design |

## Disposition — role skills & chapters

Recorded by each role porter in its own ledger file: `harnesses/discovery/.port-ledger.md`,
`harnesses/definition/.port-ledger.md`, `harnesses/design/.port-ledger-craft.md`,
`harnesses/design/.port-ledger-figma.md`, `harnesses/develop/.port-ledger.md`.

---

## Stress-test outcomes (post-port audit)

Four independent read-only auditors ran over the assembled harnesses:

- **Structural conformance — PASS.** 5 harnesses, 46 skill dirs (incl. the byte-identical
  cross-cutting trio in every role), contiguous chapters 00–18, umbrellas resolve their `figma-*`
  sub-skills.
- **Gap / coverage — PASS.** 31/31 source skills ported or dispositioned; 21/21 (+composed) chapters;
  18/18 templates co-located or re-homed; 0 dangling script refs; 0 broken cross-refs; 42/42 skills
  retain triggers.
- **Write-scope & isolation — PASS.** No role writes outside its allow-list; cross-boundary work
  (e.g. ADR entries) is framed as human-gated *proposals*; no `git init` / cross-repo commits.
- **De-brand — fixed.** Example fonts `IBM Plex Mono`/`Inter` → `<Mono>`/`<Sans>` placeholders
  (figma-tokens, _figma-api-rules); example area code `SPEC-MNP-021` → `SPEC-<area>-<n>`
  (design-canvas, design-wireframe); the base cross-cutting chapter's source-toolchain reconciliation
  list → a pointer to this ledger; `design/WIKI` negation-mentions softened to "parallel wiki tree".
  Retained: the industry term **BRD** in brief negation-prose (meaningful to the practitioner; not
  project branding). Zero remaining hits for `Bob` / `PES` / `IBM` / `Karpathy` /
  `toolchain-version` / `Design System Project` outside this ledger.
