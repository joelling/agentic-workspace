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

> **Scope: the control plane's own code, with a product-plane twin.**
>
> This loop measures and fixes the sh and python surface the framework itself ships, meaning
> the scripts and hooks in this repo. That surface is the **control plane**: the files that
> configure how the agent behaves, rather than anything your product runs.
>
> It is not the gate for your product. The product surface carries its own **provisioned**
> gates, meaning gates this framework installs into your codebase rather than running itself.
> Those are `audit:code` plus the rule→CWE→characteristic manifest, set up by the Develop
> role's `quality-conformance` skill in chapter 23, and they sit beside `lint:design`. The
> Develop `code-reviewer` reviews product code against the same four ISO 5055 characteristics.
>
> The loop has one shape on both planes: measure, then fix or reasoned-waive, then re-measure.
> What differs is dispatch. Any role may fix a framework finding. A product finding is
> **Develop's to fix**, so any other role files `/handoff` and carries on, because each
> plane's producing role owns the fix. One method, two planes, separate gates.

ISO/IEC 5055:2021 measures software quality by counting CWE-catalogued structural
weaknesses in code. It buckets them into four characteristics: **Security**, **Reliability**,
**Performance Efficiency** and **Maintainability**.

[`docs/ISO-5055.md`](../../../../docs/ISO-5055.md) maps that catalogue onto this workspace. It
records which weaknesses apply here, which mechanism enforces each, and what is honestly out
of scope.

The measurement tools:

```bash
scripts/quality-gate           # the gate: armed by default, exit 1 on any error-severity weakness
scripts/quality-gate --status  # stage line only (armed/advisory + engine coverage)
scripts/iso5055-scan           # the scanner underneath (--json for tooling)
scripts/tests/run-quality      # the scanner's own fixture suite (seeded weak/clean files)
```

## When to run the loop

- After any edit under `scripts/` or `harnesses/*/hooks/`. The gate is armed in CI, so
  finding the weakness locally is strictly cheaper.
- When CI's quality-gate step is red.
- Periodically as hygiene, on a maintainer sweep. The loop is idempotent and read-only
  until you choose a fix.

## The loop

### Step 1 — measure

Run `scripts/quality-gate`. An exit code of 0 means you are done, so say so and stop.
Otherwise every finding names its severity, its CWE, its characteristic, a `file:line`
location, and a message.

One note on coverage. Without shellcheck installed, the sh lint is skipped and the report
says so; the python checks still run. Trust CI for the full bar, or install shellcheck
locally.

### Step 2 — triage by characteristic

| Characteristic | What a finding means here | Typical fix |
|---|---|---|
| **Security** | injection/expansion hazard, predictable temp path, `eval`, unsafe deserialization | argv-list subprocess calls, `mktemp`, drop the `eval`, quote the expansion |
| **Reliability** | swallowed/over-broad exception handling, unchecked process results, leaked handles, `A && B \|\| C` control flow | narrow the except, `check=`/branch on the result, `with open(...)`, explicit `if/else` |
| **Performance Efficiency** | expensive resource acquired inside a loop | hoist it out, batch it, or waive it when per-iteration isolation is the design |
| **Maintainability** | a function over the cyclomatic-complexity limit (20) | decompose along the function's own comment seams; behaviour-preserving extraction |

### Step 3 — fix, in this order of preference

1. A real fix. Most findings are minutes of work, so prefer removing the weakness class
   outright.
2. A **reasoned waiver**, which is a suppression that states in the code why the finding
   stands. Reach for one only where the flagged pattern is the design. One subprocess per
   eval case, for example, is the isolation contract.
   - For python and curated sh checks, write `# iso5055: allow CWE-<n> <reason>` on the
     finding's line or the line above. The reason is mandatory, because a bare waiver does
     not suppress.
   - For shellcheck findings, use shellcheck's native `# shellcheck disable=SC<n>` with a
     justification comment, at the site.

   Waivers stay visible in every report, which counts them as "N waived". Accepted debt is
   never silent.
3. **Never** merge with `AW_QUALITY_STRICT=0`. That environment variable is a local triage
   hatch. Never raise `COMPLEXITY_LIMIT` to pass. Never seed test weaknesses outside
   `scripts/tests/fixture-quality/`, which is the one directory the scanner exempts.

### Step 4 — prove behaviour held

A Maintainability decomposition must be behaviour-preserving. Run the refactored tool's own
fixture suite afterwards: `scripts/tests/run` for graph-compile, `run-slice` for
snapshot-slice, `run-parity` for parity-diff, `run-scope` for the guards, and `run-quality`
for the scanner itself. Run `scripts/doctor` as well for anything wired into activation.

### Step 5 — close the loop

Re-run `scripts/quality-gate` until it exits 0, then run the full suite once: `scripts/doctor`
plus `scripts/tests/run*`. Commit with a conventional message, such as `fix(scripts): …` or
`refactor(scripts): …`. The house rule applies here too: if the change altered user-facing
behaviour, update the affected `docs/playbook/` chapter in the same commit.

## Rules

- Keep the gate armed. An **armed gate** blocks the build rather than merely warning, and
  this one is armed by default. The surface was reinforced to zero, and the loop's job is to
  hold it there rather than to negotiate the bar downward.
- Put new weakness checks into `scripts/iso5055-scan`, together with its fixture suite and
  `docs/ISO-5055.md`. They go there and never into ad-hoc grep steps elsewhere. This is the
  single-parser doctrine, meaning one tool owns the parsing for a given surface, and it is
  the rule graph-compile already follows.
- A finding is a per-line fact. Fix it where it lives, and leave unrelated code alone in the
  same pass. Reviewability beats heroics.
- A finding that keeps returning across runs signals a missing convention. Record it in the
  playbook rather than re-fixing it forever.
