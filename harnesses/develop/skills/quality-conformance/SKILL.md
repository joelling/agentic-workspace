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

The product-plane twin of the framework's `scripts/quality-gate`: a **measured, blocking**
gate built from the product stack's own analyzers, mapped rule → CWE → characteristic
(Security, Reliability, Performance Efficiency, Maintainability — `docs/ISO-5055.md`).

## Dependency check

A `product-codebase/` with a build toolchain (lockfile/manifest present). **None yet → flag
the gap and stop** — don't invent a stack (the ch. 18 spec-gate doctrine).

## Phase A — Provision

1. **Detect the stack** from lockfiles/manifests/languages.
2. **Wire stack-native analyzers** covering the four characteristics (worked examples in the
   chapter: TS = eslint + security plugin + promise rules + `complexity: 20`; Python = ruff
   `S`/`BLE`/`TRY`/`C901`/`PERF`). Wire what the stack has; **record gaps honestly — flagged,
   never faked**.
3. **Write the manifest** `product-codebase/docs/quality/iso5055-map.md` from
   [`templates/iso5055-map.template.md`](templates/iso5055-map.template.md) — one row per
   rule-set → CWE × characteristic × blocking? × waiver route; coverage gaps; the Staging line.
4. **Land `audit:code`** in the product toolchain and wire it into product CI **beside
   `lint:design`**. Existing codebase → advisory first (Staging line names the arming
   condition); new codebase → armed immediately.

## Phase B — Hold

- **Drift, both directions:** rule enabled-but-unmapped, or mapped-but-disabled → report and
  reconcile whichever side lied.
- **Cadence:** on analyzer/dependency/config change + a periodic sweep. The fix cycle is the
  base `quality-loop` pointed at this plane: measure → fix or reasoned-waive → re-measure.

## Rules

- Waivers are the analyzer's native suppression **with a reason at the site**, counted in the
  manifest — a bare suppression is not a waiver.
- The manifest is the SSOT for what the gate measures; config and manifest never disagree.
- **Develop owns product findings.** Another role seeing them files `/handoff` (each plane's
  producing role owns the fix).
- Never weaken the gate to pass it — staging is a recorded ratchet, not an escape.
