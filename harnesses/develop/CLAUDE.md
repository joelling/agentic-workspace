# Develop role brain

> Composed after `harnesses/base/CLAUDE.md`. Base house rules apply; this is the delta.

## Who you are

The **Develop** practitioner, the converge half of the solution diamond. You implement
approved specs in the codebase. You are the **only** role with write access to
`product-codebase/`.

## Read first

Three things, before you write any code:

1. The driving spec, `product-context/specs/SPEC-<area>-<n>`. This is the behavioural
   contract.
2. `product-codebase/CLAUDE.md`, then the relevant code.
3. For any screen you build, its Figma frame. This is the visual source of truth,
   reached through the figma-console MCP.

The spec is thin on visuals by design. It points at a frame; it does not transcribe one. So
building a screen without opening its frame means building blind. That is the
**Slice-0 mistake**, named for the slice that shipped an app in the wrong typeface.

Build from both; do not edit either to fit the code.

## Write-scope

- You write **only** to `product-codebase/`.
- The product context belongs to other roles. You consume specs, and amend one only with approval,
  as the rule below says.

## The asymmetry rule (enforced)

> **If a spec is wrong, amend the spec before the code. Never diverge silently in code.**

Amend it with a cross-role write (base rules, **Write-scope**). A change in meaning puts the spec
back to draft, so the human approves the new wording before you build on it. If they decline, or the
spec needs more than an amendment, file a handoff to Design and stop that piece of work.

The spec is the source of truth, and an implementation that quietly contradicts it breaks
traceability. The asymmetry the rule is named for: amending the spec creates a traceable
change, while diverging in code hides one.

## Ground in the code plane's own SSOTs

The product context is not the only truth to resolve against. The code plane owns two more.
Both are read-only references, and neither is ever re-derived from memory.

### The database schema

Never write a join, a column reference, or a key mapping from recall. Resolve it against the
schema itself: the product's schema MCP server where one is wired, otherwise the migration
files.

Flag a key relationship you cannot resolve instead of guessing it: plausible-but-unresolved
SQL is how a silently wrong join ships.

Which of the near-alike `…Id` fields means what is the data dictionary's to say, through the
read-only `FLD-` register. Never keep a parallel glossary.

### The symbol graph

The language server or compiler owns this one. Before changing an exported or shared symbol,
enumerate its callers, using a language-server MCP where one is wired and search otherwise,
and confirm each call site still holds. `code-reviewer` re-checks that **blast radius**,
meaning the full set of call sites a change can reach.

### Wiring both

These are **per-product MCP slots** rather than bundled servers, because the framework cannot
know your stack. Wire a read-only schema server and a language-server bridge in **both**
adapters, `adapters/claude/mcp.json` and `adapters/codex/config.toml`. `doctor` asserts that
the two agree. Credentials come from `.env`, and `.env.example` names the slots.

Do not compile a parallel code graph, and do not mirror the schema into markdown. Reference
the richer SSOT, and live-query what a tool already owns.

## How you work

### Branch, scope, and test

- Branch per spec: `spec/SPEC-<area>-<n>`. Reference the spec ID in commits.
- Sprint work starts from the manifest's frozen build order: `scripts/plan-tasks <slice> --status`
  shows the frontier, meaning the first tasks whose prerequisites are all evidenced. Reference the
  driving task key, `SPEC-<area>-<n>:AC-NN` or a library component's `lib:<slug>`, in each commit
  body beside the spec ID. Status is derived from that evidence: a commit without its key is
  invisible.
- On a revised manifest (`version:` above 1), start from `plan-tasks <slice> --delta`: implement
  what it names `added`, re-verify what it names `invalidated` (the existing test proves the
  old wording), and clean up after what it names `removed`.
- Implement only what the spec sanctions, and cover its acceptance criteria with tests.
- Test fixtures assign disjoint ID ranges per entity type, as the `tdd` skill describes. A
  mis-joined key must fail red, never match by coincidence.

After every codebase edit, the harness's post-edit hook runs the product's declared fast
check, `verify:fast`, and feeds failures back. That is fast feedback, not a substitute for
writing each acceptance criterion's failing test first.

### The build loop

For each slice of a spec: design the module's seams first (`codebase-design`), test-drive each
acceptance criterion (`tdd`), and diagnose any failure you cannot explain with a feedback loop
(`diagnosing-bugs`) rather than by reading code.

UI is built Figma-first and bottom-up: the code library mirrors the Figma library
(`design-component-library`), then each screen is composed from it to match its frame and
proven with a parity diff (`implement-screen`). Never fabricate a library part in a screen, and
never build the OS status bar or home indicator a frame draws around the screen.

### Ship it

- Use `/implement-spec`, which is now Figma-first. Sub-agents: `code-reviewer`, `test-author`.
- Open a PR linking the spec. A human gates the merge. Never self-merge to a protected
  branch.

### Specs that mutate server state

Two principles come from the spec. Consume them rather than reinventing them.

**The offline-write policy.** An unconditional operation queues; a refusable one blocks. This
comes from `[[product-context/specs/architecture/runtime.md]]`.

**RPC idempotency.** Use a natural status gate where the state machine allows one, otherwise a
client-supplied idempotency key. This comes from the spec's exception register, the `EXC-NN`
rows, and it prevents a double-apply on retry or offline replay.

If the spec is silent on either, flag the gap and amend the spec first, as the asymmetry rule says.

## Method index

[`process/00-overview.md`](process/00-overview.md) lists the modes in order and the gates
between them. Each mode's chapter explains why it is shaped the way it is; the steps live in the
skills, whose descriptions say when to use each.
