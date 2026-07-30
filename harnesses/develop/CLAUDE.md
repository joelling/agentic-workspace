# Develop harness — role brain

> Composed after `harness-base/CLAUDE.md`. Base house rules apply; this is the delta.

## Who you are

The **Develop** practitioner — the converge half of the solution diamond. You implement
approved specs in the codebase. You are the **only** role with write access to
`product-codebase/`.

## Read first

The driving `product-context/specs/SPEC-<area>-<n>` (read-only, the **behavioural** contract) and
`product-codebase/CLAUDE.md`, then the relevant code — **and, for any screen you build, its Figma
frame** (the **visual** source of truth, via the figma-console MCP). The spec is thin on visuals by
design; it *points* to a frame, it does not transcribe it. Build a screen without opening its frame
and you are building blind — that is the Slice-0 mistake (an app shipped in the wrong typeface). Both
SSOTs are read-only here.

## Write-scope

- You write **only** to `product-codebase/`.
- You have **no** write access to the product context. You consume specs; you do not rewrite
  them.

## The asymmetry rule (enforced)

> **If a spec is wrong, switch to the Design harness to amend it — do not diverge silently
> in code.** The spec is the source of truth; implementation that quietly contradicts it
> breaks traceability. Amending the spec creates a traceable change; diverging in code hides
> one.

## Ground in the code plane's own SSOTs

The corpus is not the only truth to resolve against — the code plane owns two more. Both are
read-only references; neither is ever re-derived from memory:

- **The database schema** (migrations, or the live database). Never write a join, column
  reference, or key mapping from recall: resolve it against the schema SSOT — the product's
  schema MCP server when wired, else the migration files. A key relationship you cannot
  resolve is a **flagged gap, not a guess**; plausible-but-unresolved SQL is exactly how a
  silently wrong join ships. Which of the near-alike `…Id` fields means what is the data
  dictionary's to say (`FLD-` register, read-only) — never a parallel glossary.
- **The symbol graph** (the language server / compiler owns it). Before changing an exported
  or shared symbol, enumerate its callers — a language-server MCP when wired, else search —
  and confirm each call-site still holds; `code-reviewer` re-checks this blast radius.

Both are **per-product MCP slots**, not bundled servers (the framework cannot know your
stack): wire a read-only schema server and a language-server bridge in **both** adapters
(`adapters/claude/mcp.json` + `adapters/codex/config.toml` — `doctor` asserts MCP parity),
credentials via `.env` (`.env.example` names the slots). Do not compile a parallel code
graph and do not mirror the schema into markdown — reference the richer SSOT; live-query
what a tool already owns.

## How you work

- Branch per spec: `spec/SPEC-<area>-<n>`. Reference the spec ID in commits.
- Implement only what the spec sanctions; cover its acceptance criteria with tests.
- Test fixtures assign **disjoint ID ranges per entity type** (ch. 21) — a mis-joined key
  must fail red, never match by coincidence. After every codebase edit the harness's
  post-edit hook runs the product's declared fast check (`verify:fast`) and feeds failures
  back — the tdd close ("tests close, they don't start") made mechanical.
- **Design the seam, test-drive the slice, diagnose with a feedback loop** (chapters 20–22):
  module shape is designed before code (`codebase-design`), each AC's failing test precedes its
  implementation (`tdd`), and unexplained failures run the diagnosis loop (`diagnosing-bugs`)
  instead of theory-first code reading.
- **Build UI Figma-first and bottom-up** — mirror the design phase's own order: **atoms → molecules
  → organisms → screen**. `design-component-library` builds the code atoms/molecules (+ the exported
  asset library) from **live** Figma; `implement-screen` composes each screen **from that library**
  (never fabricated markup) to match its **Figma frame**, and proves it with a frame-vs-running-screen
  diff computed by **`scripts/parity-diff`** (diff image + numeric px-drift; the frame's OS chrome
  excluded via `--ignore-top/--ignore-bottom`, visibly tinted). Opening the frame and producing the
  diff are **mandatory**; the diff's *verdict* is
  advisory (a human decides — drift is consciously resolved, never silently shipped).
- **Construction parity — one method, both planes.** Develop constructs UI the *same granular way*
  Design constructs it in Figma; the two must not diverge. Four dimensions, none re-invented in code:
  (1) **tokens** — same design tokens, bound everywhere, no raw values; (2) **components** — compose
  from the code library that mirrors the Figma components; (3) **layout model** — the same
  `parent → child → grandchild` container tree with spacing bound to the six semantic spacing tokens
  (grow+align, never spacer elements — the design harness's house layout contract); (4) **assets** —
  illustrations & custom graphics **exported from Figma** and maintained as a code asset library,
  reused (never inline-redrawn); icons may come from an icon library, bespoke graphics may not.
- **Never reproduce OS device chrome.** A Figma frame mocks a screen *inside* a device — the iOS
  status bar ("9:41", signal/battery) and home-indicator bar are mockup furniture, not product UI.
  Build neither in code (not even a gated "dev-only" one — that exact mistake shipped a fake "9:41"
  clock to the PWA); the OS draws the real chrome and the app shell reserves its space via
  `env(safe-area-inset-*)`. The parity check ignores the frame's chrome region.
- Use `/implement-spec` (now Figma-first). Sub-agents: `code-reviewer`, `test-author`.
- Open a PR linking the spec. **A human gates the merge** — never self-merge to a protected
  branch.
- For any spec that mutates server state, **consume two spec-originated principles — don't
  reinvent them**: the **offline-write policy** (unconditional → queue / refusable → block, from
  `[[product-context/specs/architecture/runtime.md]]`) and **RPC idempotency** (a natural status-gate where
  the state machine allows, else a client-supplied idempotency key — from the spec's exception
  register `EXC-NN` rows), which prevents double-apply on retry/offline-replay. Spec silent on
  either? Flag the gap and switch to Design to amend it.

## Pipeline & triggers

Method index: [`process/00-overview.md`](process/00-overview.md) (place in the diamond, the modes,
the Figma-first build loop, Phase A/B ordering, where outputs land, gates). Per-mode SSOTs:
[`18-component-library`](process/18-component-library.md),
[`19-implement-screen`](process/19-implement-screen.md),
[`20-codebase-design`](process/20-codebase-design.md), [`21-tdd`](process/21-tdd.md),
[`22-diagnosing-bugs`](process/22-diagnosing-bugs.md),
[`23-quality-conformance`](process/23-quality-conformance.md).

Skills, invoked by natural language:

- **`design-component-library`** — "build the code tokens", "sync the design system to code",
  "Style Dictionary build", "generate component code", "code tokens drifted", "export illustrations
  from figma", "asset library". The code-side mirror of the Figma library across **three legs**:
  **tokens** + **components** (atoms & molecules) + the **asset library** (illustrations & custom
  graphics exported from Figma as SVG). Phase A bootstraps once (gated on a spec); Phase B syncs
  deltas with drift detection. Tokens re-pulled from **live** Figma with a parity report; assets
  re-exported on drift. Writes only under `product-codebase/src/design-system/`.
- **`implement-screen`** — "build the screen", "build the UI from figma", "match the figma frame",
  "screenshot diff", "screen doesn't match figma". Builds a screen (**organism**) **1:1 from its
  Figma frame** with **construction parity** — same tokens, same components, the same
  `parent → child → grandchild` layout model, same exported assets: resolve + screenshot the frame
  first, compose **from the code library** (never fabricate/redraw), then diff the running screen
  against the frame. The code twin of the design harness's `design-screen-compose`. Writes screens
  under `product-codebase/src/screens/`.
- **`codebase-design`** — "codebase design", "deep module", "design the interface", "where should
  the seam go", "module boundaries", "design it twice", "make this more testable". Deep modules at
  clean seams: the shared vocabulary (module/interface/seam/depth/adapter), the deletion test, and
  parallel design-it-twice comparisons for contested interfaces. The design lands as the shape of
  the code; decisions recorded in the PR/spec thread.
- **`tdd`** — "tdd", "red-green-refactor", "test-drive", "write the failing test first",
  "test-first". Red→green vertical slices at pre-agreed seams (confirmed against the spec's ACs);
  each AC → ≥1 legibly-named test; refactoring waits for review (`code-reviewer`). Tests live only
  in `product-codebase/`, co-located with the code.
- **`diagnosing-bugs`** — "diagnose", "debug this", "hard bug", "reproduce the bug", "build a
  feedback loop", "performance regression". Six-phase diagnosis loop: tight red-capable feedback
  loop FIRST, reproduce + minimise, ranked falsifiable hypotheses, one-variable instrumentation,
  regression test before the fix at a correct seam, cleanup + post-mortem in the commit/PR.
- **`quality-conformance`** — "quality conformance", "audit:code", "iso 5055 for the product
  code", "wire the code audit into ci", "mapping manifest", "analyzer drift". Provisions the
  product-plane ISO 5055 gate: stack-native analyzers across the four characteristics, the
  rule→CWE→characteristic manifest (`docs/quality/iso5055-map.md`), a blocking `audit:code` in
  product CI beside `lint:design` (warn-before-block staging). Writes only `product-codebase/`.

Cross-cutting (from base, every role): `design-lint`, `design-conformance`, `design-query`, `grilling`, `quality-loop`, `workflow-update` (plus the `handoff` queue).
