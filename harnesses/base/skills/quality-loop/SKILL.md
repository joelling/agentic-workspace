---
name: quality-loop
description: >
  The ISO 5055 quality loop over the framework's own executable surface (scripts/ +
  harnesses/*/hooks): run scripts/quality-gate, triage findings by quality characteristic
  (Security, Reliability, Performance Efficiency, Maintainability), fix or reasoned-waive,
  re-scan until the armed gate is green. Control-plane maintenance — content planes have
  their own gates (design-lint, graph-gate, lint:design). Triggers on: "quality loop",
  "quality gate", "iso 5055", "weakness scan", "run the quality gate", "fix the quality
  findings", "shellcheck findings", "complexity over the limit", "is the framework code
  clean", or after editing anything under scripts/ or harnesses/*/hooks/.
---

# Quality loop — hold the framework's code at ISO 5055 zero

> **Scope: the control plane's own code — with a product-plane twin.** This loop measures and
> fixes the framework's sh + python surface — the scripts and hooks this repo ships. It is NOT
> the gate for your product: the product surface carries its own **provisioned** gates —
> `audit:code` + the rule→CWE→characteristic manifest (Develop's `quality-conformance` skill,
> chapter 23) beside `lint:design` — and the Develop `code-reviewer` reviews product code
> against the same four ISO 5055 characteristics. The loop's shape (measure → fix or
> reasoned-waive → re-measure) is identical on both planes; the dispatch differs: framework
> findings any role may fix, product findings are **Develop's to fix** — any other role files
> `/handoff` (each plane's producing role owns the fix). One method, two planes, separate
> gates.

ISO/IEC 5055:2021 measures software quality by counting CWE-catalogued structural
weaknesses in code, bucketed into **Security · Reliability · Performance Efficiency ·
Maintainability**. The mapping of that catalogue onto this workspace — which weaknesses
apply here, which mechanism enforces each, and what is honestly out of scope — lives in
[`docs/ISO-5055.md`](../../../../docs/ISO-5055.md). The measurement tools:

```bash
scripts/quality-gate           # the gate: armed by default, exit 1 on any error-severity weakness
scripts/quality-gate --status  # stage line only (armed/advisory + engine coverage)
scripts/iso5055-scan           # the scanner underneath (--json for tooling)
scripts/tests/run-quality      # the scanner's own fixture suite (seeded weak/clean files)
```

## When to run the loop

- **After any edit under `scripts/` or `harnesses/*/hooks/`** — the gate is armed in CI,
  so finding the weakness locally is strictly cheaper.
- **When CI's quality-gate step is red.**
- **Periodically as hygiene** (a maintainer sweep) — the loop is idempotent and read-only
  until you choose a fix.

## The loop

### Step 1 — measure

Run `scripts/quality-gate`. Exit 0 → done; say so and stop. Otherwise every finding names
its severity, CWE, characteristic, `file:line`, and message.

Coverage note: without shellcheck installed the sh lint is skipped and the report says so
(python checks still run). Trust CI for the full bar, or install shellcheck locally.

### Step 2 — triage by characteristic

| Characteristic | What a finding means here | Typical fix |
|---|---|---|
| **Security** | injection/expansion hazard, predictable temp path, `eval`, unsafe deserialization | argv-list subprocess calls, `mktemp`, drop the `eval`, quote the expansion |
| **Reliability** | swallowed/over-broad exception handling, unchecked process results, leaked handles, `A && B \|\| C` control flow | narrow the except, `check=`/branch on the result, `with open(...)`, explicit `if/else` |
| **Performance Efficiency** | expensive resource acquired inside a loop | hoist it out, batch it — or waive it when per-iteration isolation is the design |
| **Maintainability** | a function over the cyclomatic-complexity limit (20) | decompose along the function's own comment seams; behaviour-preserving extraction |

### Step 3 — fix, in this order of preference

1. **A real fix.** Most findings are minutes of work; prefer removing the weakness class.
2. **A reasoned waiver**, only where the flagged pattern IS the design (e.g. one
   subprocess per eval case is the isolation contract):
   - python / curated sh checks: `# iso5055: allow CWE-<n> <reason>` on the finding's
     line or the line above. The reason is mandatory — a bare waiver does not suppress.
   - shellcheck findings: shellcheck's native `# shellcheck disable=SC<n>` with a
     justification comment, at the site.
   Waivers stay visible in every report ("N waived") — accepted debt is never silent.
3. **Never** merge with `AW_QUALITY_STRICT=0` (that env is a local triage hatch), never
   raise `COMPLEXITY_LIMIT` to pass, and never seed test weaknesses outside
   `scripts/tests/fixture-quality/` (the one directory the scanner exempts).

### Step 4 — prove behaviour held

A Maintainability decomposition must be behaviour-preserving — run the tool's fixture
suite after refactoring it (`scripts/tests/run` for graph-compile, `run-slice` for
snapshot-slice, `run-parity` for parity-diff, `run-scope` for the guards, `run-quality`
for the scanner itself), and `scripts/doctor` for anything wired into activation.

### Step 5 — close the loop

Re-run `scripts/quality-gate` until exit 0, then run the full suite once
(`scripts/doctor` + `scripts/tests/run*`). Commit with a conventional message
(`fix(scripts): …` / `refactor(scripts): …`), and — house rule — if the change altered
user-facing behaviour, update the affected `docs/playbook/` chapter in the same commit.

## Rules

- **The gate stays armed.** The surface was reinforced to zero; the loop's job is to
  hold it there, not to negotiate the bar downward.
- **One scanner.** New weakness checks go into `scripts/iso5055-scan` (and its fixture
  suite + `docs/ISO-5055.md`), never into ad-hoc grep steps elsewhere — the same
  single-parser doctrine as graph-compile.
- **Findings are per-line facts.** Fix them where they live; do not restructure
  unrelated code in the same pass (reviewability beats heroics).
- A finding that keeps returning across runs signals a missing convention — record it in
  the playbook rather than re-fixing it forever.
