# Definition — steps every mode shares

Each Definition skill runs **Before you write** first and **Close out** last. The rest of this file
holds the rules every mode applies the same way. All paths are under `product-context/`; you read
`research/` and write only `requirements/`.

## Before you write

1. **Take in requirement candidates.** Read `research/elicitation/requirement-candidates.md`, if it
   exists. A candidate with status `confirmed` and an empty `Blocked by` is ready. Author the ones
   whose `Type` belongs to the mode you are running:

   | Candidate type | Mode that authors it |
   |---|---|
   | `story`, `non-functional` (as a non-functional acceptance criterion) | `design-stories` |
   | `business-rule`, `exception` | `design-process-flows` |
   | `screen/IA`, `integration`, `data-flow` | `design-ia` |
   | `scope-decision`, `governance` | none: these are `ADR-<n>` proposals for a human |

   Cite the candidate in what you write, as `RC-NNN [[RC-NNN]]`, plus the session it came from
   (`ELI-NNN [[ELI-NNN]]`). A candidate states what stakeholders require; it is not evidence about
   users, so never use one to ground a persona-level claim.
2. **Check value alignment.** If `research/value-framework.md` exists, each output should trace to a
   vision element, a driver or a value lever in it. Flag any output whose purpose you cannot connect.
3. **Sweep for staleness.** Run `scripts/sync-status`. If an upstream artefact changed since this
   mode last ran, say whether the change is additive, corrective or structural, and ask whether to
   re-process it. Re-process the delta only; never rebuild from scratch.

Inputs are soft: a missing one is noted, not a blocker. A requirement with no upstream research and
no candidate behind it is a gap to flag.

## Close out

1. **Provenance.** Every changed file opens with
   `<!-- artifact: … | mode: <skill> | updated: <YYYY-MM-DD> | evidence: <upstream>@vN -->`. Bump
   `updated:` and extend `evidence:` with any new upstream version you consumed.
2. **Overlay.** Every stable ID you mention (`PER-NNN`, `DS-NNN`, `BR-NN`, `EXC-NN`, `SCR-NNN`,
   `INT-NN`, `DF-NN`, `NOTIF-NNN`, `RC-NNN`, …) carries its wikilink beside it: `DS-017 [[DS-017]]`.
   The plain ID is what the scripts match; the wikilink is the edge the graph and Obsidian follow.
3. **Check the chain.** Run `scripts/graph-compile --check`, which reports references that resolve
   to nothing, and `scripts/sync-traceability`, which reports requirements and specs that cite no
   upstream. Fix what is yours; flag the rest.
4. **Hand candidates back.** For each candidate you authored, file one `context` handoff to
   Discovery, which owns the candidate register:
   `scripts/handoff file --kind context --ref RC-NNN --what "RC-NNN promoted to <new ID>"`.
   Discovery sets the candidate's `Promoted to` and status; you cannot write `research/`.
5. **Hand changes to Design.** See *Changes Design has built on* below.
6. **Report** which downstream modes may now be stale: journeys feed process flows, stories and IA;
   process flows feed stories and IA; stories feed IA; all four feed Design's specs.

## Changes Design has built on

When you change the meaning of a row Design has already used, file an `action` handoff to Design as
you make the change. Design has used a row when a spec cites it
(`grep -rl '<ID>' product-context/specs/` finds one), or when the screen it renders on has
`figma-readiness` past `not-started`. A change of meaning is a new, changed or struck condition,
outcome, trigger, acceptance criterion, edge, field type, copy or screen name, or a retirement. A
wording fix or a wikilink is not.

```sh
scripts/handoff file --to design --ref <stale SPEC or SCR>,<changed ID> --what "<what changed; what it makes wrong>"
```

The stale `SPEC-<area>-<n>` or `SCR-NNN` tells Design where to look. A new row that nothing uses yet
needs no handoff: the graph and the readiness gate surface it.

When Design files an `action` handoff because a spec or a composed screen needs a row you lack, it
states the interim choice it made. Author the row, confirm or overturn that choice in it, then run
`scripts/handoff close <id> --resolved-by <new ID>`.

## Stable IDs

`DS-`, `BR-`, `EXC-`, `SCR-`, `NOTIF-`, `INT-`, `DF-` and `FLD-` IDs are permanent and never reused.
On a split, retire the original with a pointer to its successors; on a merge, keep the survivor and
note the retired one. A retired entry keeps its heading with a `[retired — see <ID>]` note.

## Agnostic language

Journeys, task flows, process flows, stories and their acceptance criteria describe what people do
and what the system enables, never how an interface looks. IA is where interface structure begins.

| Instead of… | Write… |
|---|---|
| "clicks the button", "click submit" | "initiates the action", "completes the action" |
| "sees the dashboard", "view the table" | "reviews the current status", "reviews the information" |
| "fills in the form" | "provides the required information" |
| "navigates to the page" | "moves to the next activity" |
| "the system displays", "the page loads" | "the information becomes available" |
| "dropdown menu", "show dropdown of countries" | "selects from the available options" |
| "modal dialog" | "is prompted for confirmation" |
| "display error toast" | "informs the user of the error, with corrective guidance" |
| "pagination with 10 rows" | "information presented in manageable sets, with a way to see more" |
