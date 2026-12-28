# Develop — method index

> **Develop role** · the converge half of the **solution** diamond. This index lists the modes in
> order and the gates between them. Each mode's steps and rules live in its skill under
> [`../skills/`](../skills/); each chapter explains why the mode is shaped that way. Change either
> through the `workflow-update` skill.

## Place in the double-diamond

Develop **converges** the solution space: it implements approved specs in code. It is the **only**
role with write access to `product-codebase/` and has **no** product-context write access.

```
research/ (Discovery)  →  requirements/ (Definition)  →  specs/ (Design)  →  product-codebase/ (you)
```

**Write-scope: `product-codebase/` only** (the ported design-system mode scopes itself further to
`product-codebase/src/design-system/`). You **consume** specs.

> **The asymmetry rule (enforced).** If a spec is wrong or incomplete, **amend the spec
> first**, with a human's approval — a traceable change. The role rules say how. Do not diverge silently in code; implementation that
> quietly contradicts the spec breaks the `research → requirement → spec → code` chain.

## Modes, in build order

| Mode | What it does | Chapter |
|---|---|---|
| `design-component-library` | Mirrors the Figma library into code: tokens generated from live Figma, components, exported SVG assets, the `figma-mapping.json` bridge. | [18](18-component-library.md) |
| `implement-screen` | Builds each screen 1:1 from its Figma frame, composed from that library, and proves the match with a parity diff. | [19](19-implement-screen.md) |
| `codebase-design` | Designs deep modules at clean seams before code is written; the vocabulary the other modes use. | [20](20-codebase-design.md) |
| `tdd` | Test-first red-green slices over the spec's acceptance criteria. | [21](21-tdd.md) |
| `diagnosing-bugs` | The feedback-loop diagnosis for failures nobody can explain. | [22](22-diagnosing-bugs.md) |
| `quality-conformance` | Sets up the product code's ISO 5055 gate, `audit:code`. | [23](23-quality-conformance.md) |

UI is built bottom-up, mirroring the design phase's atoms → molecules → organisms → screen: the
library first, then screens composed from it. Around the build, module shape is designed before
code, tests lead implementation, and unexplained failures run the diagnosis loop.

The **`/implement-spec`** command orchestrates a spec: it branches, builds each screen through
`implement-screen`, test-drives the rest through `tdd`, verifies, and opens a PR. For a
`SPRINT-<slice>` manifest it works the frontier from `scripts/plan-tasks <slice> --status`, and on
a revised manifest it starts from `--delta`. The `code-reviewer` and `test-author` sub-agents
assist. The base modes and the `handoff` queue ride above the role split; see
[base/process/00-cross-cutting.md](../../base/process/00-cross-cutting.md).

## Gates between modes

| Gate | Kind | Rule | Owner |
|---|---|---|---|
| Spec gate | hard | No library bootstrap or generation without a spec that fixes the stack and the first slice. | `design-component-library` |
| Library before screen | hard | Every part a frame uses exists in the code library before the screen is composed. | `implement-screen` |
| Frame before screen | hard | No screen code before its Figma frame is resolved and screenshotted. | `implement-screen` |
| Tests lead | hard | Within `/implement-spec`, each AC's failing test precedes its implementation. Test-after is the exception, and the PR names it. | `tdd` |
| Unexplained failure | hard | A failure or parity drift nobody can attribute goes to the diagnosis loop, not to theory-first code reading. | `diagnosing-bugs` |
| Branch and merge | hard | Branch per spec (`spec/SPEC-<area>-<n>`), the spec ID in commits, and a human gates the merge. | `/implement-spec` |
| Product quality gate | staged | `audit:code` in product CI, advisory for an existing codebase until its manifest arms it. | `quality-conformance` |

The rules that hold in every Develop session, such as schema-grounded queries and enumerating a
changed symbol's callers, are in the role's [`CLAUDE.md`](../CLAUDE.md).
