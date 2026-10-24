# Graph schema — the typed vocabulary of the product-context knowledge graph

> **What this is.** The product context already *is* a knowledge graph: every stable ID is a
> node, every reference between artefacts is an edge. This file is the human-readable single
> source of truth for that vocabulary. Its machine twin is `scripts/graph-schema.json`, which
> `scripts/graph-compile` loads — and graph-compile is the **only** tool that parses these
> shapes out of markdown. Nothing else may regex the corpus for structure.
>
> **The graph is a cache, never a source.** `graph-compile` writes
> `product-context/.graph/graph.json` (typed nodes/edges/diagnostics) and the ClawVault
> projection `.clawvault/graph-index.json`. Both are derived, git-ignored, and regenerated at
> session start. When the graph and the markdown disagree, **the markdown wins** — the graph is
> stale; rebuild it.

## Node kinds

| Prefix | Kind | ID pattern | Home (register or directory) | Defined by |
|---|---|---|---|---|
| `DS` | story | `DS-NNN` | `requirements/stories/DS-NNN.md` | its own file |
| `BR` | business-rule | `BR-NN` | `requirements/process-flows/business-rules-register.md` | register heading/row |
| `EXC` | exception | `EXC-NN` | `requirements/process-flows/exception-register.md` | register heading/row |
| `INT` | integration | `INT-NN` | `requirements/ia/integration-register.md` | register heading/row |
| `DF` | data-flow | `DF-NN` | `requirements/ia/data-flows.md` | register heading/row |
| `NOTIF` | notification | `NOTIF-NN` | `requirements/ia/notifications.md` | register heading/row |
| `SCR` | screen | `SCR-NNN` | `requirements/ia/screen-inventory.md` | `### SCR-NNN` block |
| `FLD` | field | `FLD-NN` | `requirements/ia/data-dictionary.md` | `\| FLD-NN \|` row |
| `PER` | persona | `PER-NN` | `research/user-models/personas/` | its own file |
| `JOB` | job | `JOB-NNN` | `research/user-models/jtbd.md` | register heading/row |
| `STU` | study | `STU-NNN` | `research/studies/` | its own folder/file |
| `ELI` | elicitation-session | `ELI-NNN` | `research/elicitation/sessions/` | its own folder/file |
| `RC` | requirement-candidate | `RC-NNN` | `research/elicitation/requirement-candidates.md` | register row |
| `OQ` | open-question | `OQ-NNN` | `research/elicitation/open-questions.md` | register row |
| `RF` | research-finding | `RF-NN` | `design/research/research-findings.md` | register heading/row |
| `SCN` | scenario | `SCN-NNN` | `design/research/scenario-scripts.md` | `## SCN-NNN` heading |
| `GP` | guiding-principle | `GP-NN` | `design/governance/design-principles.md` | register heading/row |
| `PA` | pattern | `PA-NN` | `design/governance/` | register heading/row |
| `CMP` `TKC` `TKN` `STY` `ICN` `ILL` | component · token-collection · token · style · icon · illustration | `CMP-NNN` … | `design/foundation-library/inventory.md` | inventory row |
| `SPEC` | spec | `SPEC-<area>-<n>` | `specs/` | its own file |
| `ADR` | decision | `ADR-<n>` | `decisions/` | its own file |

Every markdown file in the vault is additionally a `document` node (id = path minus `.md`).
An ID defined by its own file collapses to one node (the entity ID, carrying the path).

**Non-node tokens.** Prefixes in `ignore_prefixes` (`LNT`, `ISO`, `RFC`, `SHA`, `UTF`, `WCAG`,
`CVE`, `EN`, `SPRINT`, `SLICE`, the artefact-local counters `AP` open-parameter, `OH`
open-obligation, and `AC` acceptance-criterion, plus `US` and `NFR` — the PRD's legacy user-story
and non-functional-requirement schemes, kept only as narrative provenance (`US` is superseded by
`DS` stories and survives as `origin:` provenance), so both are out of the graph — `AC` stays here deliberately: an acceptance criterion is unique only inside its own
spec, whereas every node kind above has a globally unique id, so a spec's criteria are captured
as **node attributes** on that spec instead (see *Node attributes*) — and `HANDOFF`: a handoff
is a queue entry, never a home, so build-obligation references
from specs to `handoffs/HANDOFF-*.md` are plain links, not graph nodes; the generic tokenizer
could anyway only capture the date fragment of the full id) look like IDs but are not graph nodes;
anything else ID-shaped and unknown raises an `unknown-token` diagnostic instead of silently
minting a node kind.

**Node attributes.** Screen nodes carry `attrs.figma_readiness`, captured by the compiler from
either canonical form: the inline `figma-readiness: <state>` field inside the screen's block, or
the readiness-index **table row** (`| SCR-NNN | <frame> | ready — … |` — the readiness cell's
first word, lowercased; the inline field wins when both exist). Consumers (`snapshot-slice`, the
`/spec-now` gate) read the attr — they never re-parse the inventory.

**The readiness column is found by its header name, never by its position.** A header cell
containing *readiness*, such as `figma-readiness` or plain `Readiness`, fixes the column for the
rows beneath it. A screen inventory grows columns over its life, and a positional read returns
whatever moved into that slot instead. The wrong value then reads as a genuine "not ready", so it
blocks a sprint for a reason that is not true. Column 3 remains the fallback for a table whose
header names no readiness column.

**Spec nodes** carry three build attributes on the same contract, extracted by the
`spec_attrs` regexes: `attrs.figma_frame` (the `figma_frame:` frontmatter field),
`attrs.components_needed` (slugs of components a line flags `needs creation` — the bold nearest
the flag, never the `**Components needed**` label), and `attrs.acceptance_criteria`, a list of
`{key, text, explicit, status}`. `scripts/plan-tasks` is the consumer: it keys build tasks on
that list and derives library work from the flags, and re-parses no spec.

Two rules the AC list follows. A struck-through criterion is `status: retired` and **keeps its
number** — retire-don't-delete applies inside a file too, and a renumber would orphan the
`SPEC-<area>-<n>:AC-NN` task keys that commits reference. An unnumbered criterion gets a
positional fallback key with `explicit: false`, and **no diagnostic**: arming a new error in the
strict `specs/` directory would fail every corpus whose specs predate the `AC-NN` convention.
Consumers surface it as a note instead.

**Story nodes** carry `attrs.declared_na`, a `{dimension: value}` map of the story's declared
N/A verticals, extracted by the `story_attrs.declaration` regex. A declaration is a **whole line**
in the story file naming one of `EXC`, `INT` or `DF`: `INT: none`, `INT: none — <reason>` or
`EXC: N/A — <reason>` (a list bullet and a **bold** label are tolerated; `N/A` needs its reason).
A mid-sentence mention never matches, and the first declaration of a dimension wins.
`scripts/snapshot-slice` is the consumer: the sprint gate counts a declaration as resolving its
dimension, exactly as an edge would, and re-parses no story.

**A defining heading/row may emphasise its ID.** The registers' house style wraps the defining
ID in inline markdown — `| **BR-01** [[BR-01]] |`, `### **SCR-012**` — and strikes it through
when a row is retired (`~~**EXC-07**~~ *(retired)*`). The compiler reads through a leading run of
emphasis/bracket markers (`*` `_` `~` ``
` `` `[`) to the ID, so those rows still define the entity; `(retired)` on the row (or `[retired]`
on a heading) marks it retired.

**Fenced code blocks are skipped.** Everything between ` ``` ` (or `~~~`) fences is content, not
references — Mermaid diagram labels and code samples routinely contain ID-shaped tokens
(`EXC-02`, `FLD-014`) that are not foreign keys. `graph-compile` reads no nodes, edges, or
diagnostics from inside a fence.

## Edge kinds and their extraction anchors

| Kind | Extraction anchor (in the markdown) | Typical endpoints |
|---|---|---|
| `depends-on` | a `**Depends on:**` line | story → integration |
| `moves-data` | a `**Moves data:**` line | story → data-flow |
| `renders-on` | a `**Renders on:**` line | story → screen |
| `constrained-by` | bracketed FK `[BR-NN]` (acceptance-criteria convention) | story → business-rule |
| `handles-exception` | bracketed FK `[EXC-NN]` (acceptance-criteria convention) | story → exception |
| `serves` | `**Stories served:**` line inside a `### SCR-NNN` block | screen → story |
| `serves-job` | a `**Serves job:**` line | process-flow / story → job |
| `collects` | `SCR-NN` appearing on a `\| FLD-NN \|` data-dictionary row | screen → field |
| `cites` | any `STU-`/`ELI-`/`RF-`/`RC-` reference, or a link into `research/` | requirement/spec → research |
| `promotes` | a `Promoted to` column or `**Promoted to:**` line on a candidate | requirement-candidate → story/rule/integration/… |
| `blocks` | a `Blocks` column or line on an open question, or a `Blocked by` column or line on a candidate (reversed) | open-question → requirement-candidate |
| `requested-by` | a `triggering_screen` column (or `**Triggering screen:**` line) on an inventory row | component/token/style → screen |
| `for-persona` | a `**Persona(s):**` line in a job block | job → persona |
| `supersedes` | `superseded_by` / `merged_into` / `supersedes` retirement pointers | successor → retired |
| `mentions` | **fallback** — any other ID reference | anything → anything |

**A table column can carry a label too.** A header cell that folds to an `edge_labels` key
types every ID in that column of the rows below, exactly as a `**Label:**` line types the IDs on
its line: `| ID | … | Blocked by | Promoted to |`. A parenthesised qualifier in the header is
dropped first, and the header holds until the table ends. A label listed in `reverse_labels`
(`blocked by`) points the edge back at the row, so `blocks` always runs from the question to the
candidate, whichever side records it.

**A label's separators are folded before it is matched.** `**Renders on:**`, `**renders-on:**`
and `**Renders_On:**` are one anchor, because authors reach for the edge's own name as readily as
its prose form, and the kinds are called `renders-on` and `depends-on` everywhere else. Case and
separator are the only freedom: an unrecognised label still yields no edge, so accepting a second
spelling never invents one. A parenthesised qualifier after the label is dropped before the
lookup, so the story template's `**depends-on (integrations):**` and `**renders-on (screens):**`
resolve to `depends-on` and `renders-on`. The qualifier tells the author which targets belong on
the line; the target IDs already carry their type, so the compiler does not read it. A qualified
unknown label (`**not-a-label (screens):**`) still yields no edge.

`mentions` is deliberate: prose the schema doesn't model degrades to an *untyped* edge, never to
an invisible one. New conventions can be promoted from `mentions` to a typed kind later without
losing history.

## The dual-representation rule

Every referenced entity carries **both** representations — the plain ID (`DS-017`) is the foreign
key scripts read; the `[[DS-017]]` wikilink is the edge Obsidian/ClawVault traverse — so that
every edge is traversable in both graphs. `graph-compile` records which forms it saw on each edge
(`rep: fk | wikilink | both`) and raises `fk-without-wikilink` / `wikilink-without-fk` when an
entity is missing a form. It always **records the edge**; the diagnostic is about traversability,
not the edge.

The invariant **binds once per file, in prose only** — two scopes keep it from becoming ceremony:

- **Once per file.** A `both`-form declaration (typically the structured `**Renders on:** SCR-001
  [[SCR-001]]` / edge line) satisfies the file for that entity; later bare re-mentions of the same
  ID in explanatory prose are silent. `fk-without-wikilink` fires only when an entity is *never*
  wikilinked in the file (a genuinely Obsidian-invisible edge); `wikilink-without-fk` only when an
  entity *never* appears as a plain FK in the file.
- **A file's own entities are exempt.** A reference to an entity the file itself defines (its home
  register — screen-inventory referring to a sibling `SCR-`, say) needs no wikilink: the block is
  already in-file, so there is no cross-file edge to make traversable. The invariant targets edges
  that *leave* the file.
- **Prose only.** On a table row (first non-blank char `|`) the paired-form check is skipped
  entirely — dense register cells are bare FK columns beside a wikilinked spine, and demanding
  `X [[X]]` per cell fights readability for no navigational gain.

## Diagnostics

| Code | Meaning |
|---|---|
| `dangling-target` | reference to an ID no register or file defines |
| `fk-without-wikilink` | entity used as a plain FK but never wikilinked in the file (prose only) |
| `wikilink-without-fk` | entity wikilinked but never a plain FK in the file (prose only) |
| `unknown-token` | ID-shaped token whose prefix the schema doesn't know |
| `missing-provenance` | artefact without a `<!-- artifact: … \| mode: … -->` header |
| `missing-updated` | provenance header without an `updated: YYYY-MM-DD` field |
| `retired-still-cited` | non-`supersedes` edge pointing at a retired node |
| `superseded-without-successor` | citation of an entity superseded by a **named** successor, where the successor is not named nearby |
| `declared-na-with-edge` | a story declares a dimension N/A (`INT: none`) yet cites an entity of it (`INT-01`): one of the two is stale. Always advisory — the edge still resolves the dimension |

**Severity is directory-scoped** so drafting stays cheap: in `requirements/` and `specs/`
(canonical registers), the reference-integrity codes (`dangling-target`, `fk-without-wikilink`,
`wikilink-without-fk`, `unknown-token`, `superseded-without-successor`) are **errors** —
`graph-compile --check` exits non-zero. Everywhere else (`research/`, `inbox/`, `decisions/`,
`design/`) every finding is advisory.

### Supersession — how a dead id stays navigable

A rolling register retires a row **in place**, in prose, naming its successor:
`| RC-008 | ~~…~~ | … | **superseded** by RC-046 | …`. That is the documented vocabulary
(*candidates supersede, never mutate*), and `graph-compile` reads it: the row's entity becomes
`status: retired` and records `superseded_by`.

A citation of a superseded id then passes **only if the successor is named within one line of it** —
the line itself, or its immediate neighbours, because prose wraps. A citation that names no successor
hands the reader a dead id with nowhere to go, and is exactly the drift this code exists to catch.

Two exemptions, both deliberate:

- **The entity's own home register** — the row *is* the supersession record.
- **`record_dirs`** (`handoffs/`, `research/elicitation/sessions/`, `research/studies/`) — append-only
  or historical artefacts. A handoff filed before the supersession was correct when written and must
  never be rewritten; flagging it forever would be noise, not signal.

This distinguishes supersession from plain retirement: a plainly retired node (`[retired]`,
`status: retired`) has no successor to point at, so **any** citation of it raises
`retired-still-cited` instead.

## Where the outputs live (and why they are git-ignored)

- `product-context/.graph/graph.json` — the typed index (nodes, edges, diagnostics).
- `product-context/.clawvault/graph-index.json` — untyped projection ClawVault/Obsidian read.
- Content repos should ignore both: add `.graph/` and `.clawvault/` to
  `product-context/.gitignore`.

Committing a derived index is how parallel representations rot (the retired `WIKI/` +
`.backlinks.json` subsystem is this workspace's own precedent). The only *pinned* graphs in git
are freeze points — `/spec-now`'s `SPRINT-<slice>.md` manifests under `product-context/specs/`.

## Evolving this schema

1. Edit this file and `scripts/graph-schema.json` together; bump `schema_version` on any shape
   change.
2. **Alias-deprecate, never remove**: keep an old token/label in the schema beside its
   successor so files that use it still compile. `graph-compile` has no alias table and raises
   no diagnostic for the old form. IDs are never reused (retire-don't-delete).
3. Propagate with the `workflow-update` skill when a change touches role process chapters or
   skills. Base skills are symlinked into the workspace, so edits are live; a new base skill
   appears on the next `scripts/harness use <role>`.
4. Downstream readers of `graph.json` are insulated: adding a node/edge kind changes these two
   files only.
