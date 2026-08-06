---
name: quality-conformance
description: >
  Provision and hold the ISO 5055 gate inside the product codebase: detect the stack, wire its
  native analyzers across the four quality characteristics, record the rule-to-CWE mapping
  manifest, and land a blocking audit:code script in product CI (warn-before-block staging for
  existing codebases; analyzer-vs-manifest drift checks after). Triggers on: "quality
  conformance", "audit:code", "iso 5055 for the product code", "wire the code audit into ci",
  "mapping manifest", "analyzer drift", "gate the product code".
---

# Quality Conformance — the ISO 5055 gate inside the product codebase

> **Role: Develop** | Write-scope: `product-codebase/` — analyzer config, the mapping manifest,
> the `audit:code` script, product CI wiring. Deep method:
> [`process/23-quality-conformance.md`](../../process/23-quality-conformance.md).

This is the product-plane twin of the framework's `scripts/quality-gate`: a measured, blocking
gate built from the product stack's own analyzers. Every wired rule is mapped
rule → CWE → characteristic. The four characteristics are Security, Reliability,
Performance Efficiency and Maintainability, described in `docs/ISO-5055.md`.

## Dependency check

You need a `product-codebase/` with a build toolchain, meaning a lockfile or manifest is
present. If there is none yet, flag the gap and stop. Do not invent a stack; that is the
ch. 18 spec-gate doctrine.

## Phase A — Provision

1. **Detect the stack** from lockfiles, manifests and languages.
2. **Wire stack-native analyzers** covering the four characteristics. The chapter carries
   worked examples: TS = eslint + security plugin + promise rules + `complexity: 20`;
   Python = ruff `S`, `BLE`, `TRY`, `C901`, `PERF`. Wire what the stack has, and record the
   gaps honestly: thin coverage is flagged, never faked.
3. **Write the mapping manifest** at `product-codebase/docs/quality/iso5055-map.md`, from
   [`templates/iso5055-map.template.md`](templates/iso5055-map.template.md). It carries one row
   per rule-set → CWE × characteristic × blocking? × waiver route, then the coverage gaps and
   the Staging line.
4. **Land `audit:code`** in the product toolchain and wire it into product CI beside
   `lint:design`. An existing codebase gets it advisory first, and the Staging line names the
   arming condition. A new codebase arms it immediately.

## Phase B — Hold

- **Drift, in both directions.** A rule can be enabled in config but unmapped in the manifest,
  or mapped in the manifest but disabled in config. Report either, then reconcile whichever
  side lied.
- **Cadence.** Re-run on any analyzer, dependency or config change, plus a periodic sweep. The
  fix cycle is the base `quality-loop` pointed at this plane: measure → fix or reasoned-waive →
  re-measure.

## Rules

- A waiver is the analyzer's native suppression carrying a reason at the site, counted in the
  manifest. A bare suppression is not a waiver.
- The manifest is the SSOT, the single source of truth, for what the gate measures. Config and
  manifest never disagree.
- Develop owns product findings. Another role that sees one files `/handoff`, because each
  plane's producing role owns the fix.
- Never weaken the gate to pass it. Staging is a recorded ratchet, not an escape.
