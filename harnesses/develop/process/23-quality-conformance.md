# Quality Conformance — the ISO 5055 gate inside the product codebase

> **Role: Develop** | Skill: `quality-conformance` | Write-scope: `product-codebase/` (analyzer
> config, the mapping manifest, the `audit:code` script, product CI wiring)
> This chapter is the deep method behind the `quality-conformance` skill. Upstream-inspired
> (an external review method's standards axis, mechanized), authored on the house
> `iso5055-scan` doctrine — see [`harnesses/SKILLS-PORT.md`](../../SKILLS-PORT.md).

## Why this mode exists

[`docs/ISO-5055.md`](../../../docs/ISO-5055.md) holds the framework's own sh+python surface at
zero weaknesses through `scripts/quality-gate` — but the product tier was "reviewed, not
measured": the `code-reviewer` reads every change against the four characteristics, and ISO 5055
is by title an *automated* source code quality measure. This mode closes that gap: it provisions
a **measured, blocking gate inside `product-codebase`**, built from the product stack's own
analyzers. The framework never ships a stack-coupled scanner (it cannot know your stack —
`iso5055-scan` is sh/python-specific by design); what it ships is the method for wiring one, the
same way `design-conformance` provisions `lint:design`.

## Phase A — Provision (once per product codebase)

1. **Detect the stack.** Lockfiles, manifests, languages (`package.json`, `pyproject.toml`,
   `go.mod`, …). **No codebase or no toolchain yet → flag the gap and stop** — don't invent a
   stack (the same spec-gate doctrine as ch. 18's bootstrap).
2. **Wire stack-native analyzers across the four characteristics.** Use what the stack already
   has; add nothing exotic. Worked examples:
   - **TypeScript/JS:** eslint with `eslint-plugin-security` (**Security**), promise/error rules
     such as `no-floating-promises` (**Reliability**), the core `complexity` rule at 20
     (**Maintainability**), and perf-oriented rules where the plugin set offers them
     (**Performance Efficiency**).
   - **Python:** ruff selects — `S` (bandit, **Security**), `BLE`/`TRY` (**Reliability**),
     `C901` complexity at 20 (**Maintainability**), `PERF` (**Performance Efficiency**).
   The rule is honesty, not completeness:
   **wire what the stack natively has; the manifest records the gaps** — a characteristic with thin
   coverage is *flagged, never faked*.
3. **Write the mapping manifest** — `product-codebase/docs/quality/iso5055-map.md`, from the
   skill's template: one row per analyzer rule-set → CWE family → ISO 5055 characteristic →
   blocking or advisory → waiver route; a coverage section (four characteristics × covered-by,
   gaps named); a **Staging** line; a provenance header. The manifest is the SSOT for what the
   gate measures — analyzer config and manifest must never disagree (Phase B checks it).
4. **Add the blocking `audit:code` script** to the product's toolchain (`package.json` script,
   Makefile target, or equivalent) running the wired analyzers, and
   **wire it into product CI beside `lint:design`/`audit:frontend`** — two gates, two conformance
   axes (material +
   structural), one CI wall.

## Phase B — Hold (continuous)

1. **Drift check, both directions.** A rule enabled in the analyzer config but unmapped in the
   manifest is drift; a rule mapped in the manifest but disabled in config is drift. Report
   both; fix by editing whichever side lied.
2. **Cadence.** Re-run on any analyzer/dependency/config change, and as a periodic sweep. The
   loop itself is the base `quality-loop` method pointed at this plane: measure (`audit:code`)
   → fix or reasoned-waive → re-measure.

## Staging — warn before block

- **Existing codebases:** the gate lands **advisory** (CI `continue-on-error` or the
  toolchain's warn flag), with the arming condition recorded in the manifest's Staging line
  (e.g. "arms when open findings reach 0", or a dated ratchet). Mirrors how doctor stages
  `lint:design` — warn before it blocks, since existing code adopts incrementally.
- **New codebases:** arm immediately — zero is cheap to hold from day one (the framework's own
  reinforcement record proves the approach).

## Waivers — reasoned, counted, visible

Use the analyzer's **native suppression** (eslint-disable, `# noqa`, …)
**with a reason at the site** — a bare suppression is not a waiver. Waived counts are recorded in
the manifest so
accepted debt stays visible in review, exactly matching `scripts/iso5055-scan`'s
`# iso5055: allow CWE-<n> <reason>` doctrine on the framework surface.

## Gates

| Gate | Kind | Rule |
|---|---|---|
| Manifest produced | hard | No `audit:code` without `docs/quality/iso5055-map.md` mapping every wired rule-set to CWE × characteristic. |
| Gate present in CI | hard | `audit:code` runs in product CI beside `lint:design` — a local-only gate is not a gate. |
| Gate verdict | staged | Advisory for existing codebases until the manifest's Staging condition is met, then **blocking**; new codebases arm immediately. |
| Coverage honesty | hard | A characteristic the stack cannot measure is recorded as a gap in the manifest — flagged, never faked. |
| Waivers reasoned | hard | Analyzer suppressions carry a reason at the site and are counted in the manifest. |

## Relationship to neighbouring modes

| Neighbour | Relationship |
|---|---|
| `quality-loop` (base) | The same loop, two planes: framework surface via `scripts/quality-gate` (any role may fix); product surface via `audit:code` — **Develop owns the fix**, any other role follows the base *Write-scope* rules (each plane's producing role owns the fix, the design-conformance doctrine). |
| `design-conformance` (base) | The material-conformance sibling — `lint:design` and `audit:code` sit side by side in product CI. |
| `code-reviewer` (sub-agent) | The human-method complement: its Standards axis skips anything `audit:code` now enforces and keeps judgement where tooling can't reach. |
| `scripts/doctor` | Advisory presence check — notes when `product-codebase/package.json` lacks `audit:code`, mirroring the `lint:design` check. |
| `tdd` / `diagnosing-bugs` (ch. 21–22) | The Reliability characteristic's process half; this gate is its mechanical half. |

## Triggers

- "set up quality conformance", "provision iso 5055 for the product code", "wire the code
  audit into ci".
- A new product codebase reaches its first spec-sanctioned bootstrap (run Phase A right after
  ch. 18's Phase A).
- Analyzer/dependency/config changes; a drift report; the periodic sweep.
