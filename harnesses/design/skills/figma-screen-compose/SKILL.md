---
name: figma-screen-compose
description: >
  Composes a Figma screen by placing published-library component instances into the empty
  Header/Content/Footer frames produced by figma-page-setup, per the spec / canvas brief. Two-phase:
  Phase A plans the composition and surfaces gaps without touching Figma; Phase B mutates Figma
  section-by-section with per-section screenshot review. Use whenever a spec and a set-up page exist
  and the screen needs filling. Triggers on: "compose <screen>", "build the screen", "place
  components", "fill the page", "render the spec in figma", "execute the spec", "assemble <screen>",
  "wire up <screen> in figma", or whenever a spec exists and the artboards are empty. Run after
  figma-page-setup and after the required components exist in the published Components DLS. Do not
  use raw figma_execute for this — that bypasses composition logging, screenshot review, and
  back-pressure to upstream. Core sub-skill of the design-screen-compose umbrella (one-screen
  mechanics; the umbrella owns per-sprint orchestration).
---

# Screen Composition — Spec → Figma screens

> **Required reading:** before any `figma_execute` call, follow `_figma-api-rules.md`. It carries the
> pre-flight checklist, the error table, HUG enforcement, and the variable-binding patterns.

> **Write-scope.** This skill writes the composition log into
> `product-context/design/figma/composition-logs/`, appends missing-component `draft` rows to
> `product-context/design/foundation-library/inventory.md`, and proposes spec edits as commented
> blocks at the end of the spec. It does **not** mutate the spec body. The spec
> (`product-context/specs/`) is intent, and it is read-only except for the proposal append.

This skill fills the gap between `figma-page-setup`, which scaffolds empty frames, and
`design-prototype`, which assumes composed screens. It places published-library component instances
into the screen frames per the spec. It carries formal traceability, and it puts a designer
checkpoint between intent reconciliation and visual execution.

## Mental model

```
Spec / canvas brief ──► [Phase A: Plan] ──► designer review ──► [Phase B: Execute]
       ▲                       │                  │                    │
       │                       ▼                  ▼                    ▼
   propose edit          gap report          approve / edit       Figma mutations
   (commented block)     + missing-comp      spec / accept        + per-section
   if gaps surface       + token gaps        deviation            screenshots
                         + spec contradictions                         │
                                                                       ▼
                                                              composition log
                                                              + back-pressure to:
                                                              - foundation-library inventory
                                                              - figma-parking-lot
                                                              - spec (proposals only)
```

Phase A is read-only on Figma. Phase B mutates. The split mirrors the Phase-A/B pattern used across
the design modes. The designer reviews intent reconciliation before any shared state is touched.

---

## Hard rules (read before invoking)

These rules are non-negotiable. Most are inherited from the figma-* skills. The rest are lifted from
public prior-art pitfall lists:
[Figma's own skill](https://github.com/figma/mcp-server-guide/blob/main/skills/figma-generate-design/SKILL.md)
and [Bitovi](https://www.bitovi.com/blog/figma-just-opened-the-canvas-to-agents.-heres-what-actually-happens).

- Instantiate library components only. A component needs a valid `componentKey` from the published
  Components DLS, and its inventory status must be `published`. **Never** instantiate a local
  component, and **never** instantiate a parking-lot (`staged`/`audited`) component.
- Every value comes from a variable. Each fill, spacing, radius and typography value is inherited
  from variables on the published component. Do not override any of them with a raw value.
- Screens follow the **parent/child layout model**. That model builds a screen's frame tree from
  named container tiers rather than from coordinates. Its rules:
  - Use no absolute x/y.
  - Sections become `child` blocks inside the `parent` content frame.
  - **Gap and all four paddings bind to a variable on every frame, including zero.**
  - A content `child` takes `child gap`, plus L/R `child padding`, plus T/B `parent padding`.
  - Wrap tight runs of ≥2 loose atoms in a `grandchild` (gap `grandchild gap`, padding 0). An atom
    is text *or* an instance, and such a run counts on **either axis**.
  - A frame with its own padding is a **component**, and one with ≤1 child is a **crop frame**.
    Neither of those is a tier.
  - Distribution is grow + align, never spacer frames.

  Canonical definition: `process/15-screen-compose.md`. Binding mechanics: `_figma-api-rules.md` ›
  *Parent/child layout binding*.
- Discover tokens across linked libraries. Query linked-library variable collections, not just local
  ones. Calling `getLocalVariableCollectionsAsync()` alone is the canonical trap: agents conclude
  "no variables exist" when only local was checked.
- Create the wrapper frame first. In Phase B, create a per-screen wrapper frame inside the
  artboard's Content frame **before any other mutation**. Reparenting children across separate
  `figma_execute` calls silently fails and produces orphans.
- Name frames canonically. Any artboard or state frame this skill creates or clones is named
  `SCR-NNN · <descriptor>`. Add ` · <state>` for a non-default state, and add a trailing
  ` · <Breakpoint>` only when the screen has >1 breakpoint. That name matches its `screen-inventory`
  row and the spec's `figma_frame` pointer verbatim. Canonical rule:
  `process/15-screen-compose.md` › *Frame naming*.
- Apply property overrides through `setProperties`, never through raw `.characters`. Skipping
  `setProperties` lets placeholder text ("Title", "Heading", "Button") leak into composed screens.
- Screenshot each section group as it lands, rather than the full page. Full-page screenshots hide
  truncation, overlap, and placeholder leakage.
- Composition never builds components. It delegates that to `figma-component`. When a needed
  component is missing,
  **drop a labelled placeholder + write a `draft` inventory entry + queue to `figma-parking-lot`**.
  Do not block.
- Do not auto-edit the spec. All proposed changes, including trivial content or label drift, are
  written as commented-out blocks at the end of the spec MD for designer approval. The composition
  log is evidence and the spec is intent, so the two are kept structurally separate.
- Do not modify tokens. Delegate that to `figma-tokens`. Token gaps are flagged here, and fixed
  elsewhere.
- Do not move components out of staging. Delegate that to `figma-parking-lot`.
- The composition log is append-only. A correction is a new entry that references and supersedes the
  old one.
- A 3-iteration cap applies per section. After three failed screenshot-review iterations on a single
  section, force designer review and stop looping.
- **Visibility-of-incompleteness** is preferred, meaning a gap is shown on the canvas rather than
  hidden. A missing component leaves a `[MISSING] {ID}` placeholder rather than a silent omission.

---

## Step 0 — Staleness check

Before either phase, verify upstream sync hashes:

| Artifact | Check |
|---|---|
| Spec (`product-context/specs/SPEC-<area>-<n>.md`) | Sync hash present, spec version current |
| Inventory (`product-context/design/foundation-library/inventory.md`) | Last-updated newer than last composition for this screen |
| Page setup (target Figma page) | Header/Content/Footer sub-frames exist, [STAGING] frame present |
| Token catalogue (linked-library variables) | `figma_get_variables` returns expected collections (Foundation DLS) |
| Wireframe review (the screen's row in `product-context/design/wireframes/manifest.md`) | **Soft warn** if there is no row or its review is `pending`: the wireframe gate has not run |

Report mismatches and ask the designer whether to proceed, refresh upstream, or abort.

---

## Phase A — Plan (read-only on Figma)

### A.1 — Ingest

Read in order:

1. **Spec / canvas brief.** Focus on the spec's frame inventory, traceability (story IDs, business
   rules, interaction specs), layout and content hierarchy, components-needed list, states,
   content specification, visual specification, and breakpoint notes.
2. **Inventory** (`product-context/design/foundation-library/inventory.md`). Filter to
   `status: published`. **Staged / audited / draft components are not eligible for instantiation.**
3. **Token catalogue.** Call `figma_get_variables` with explicit linked-library inclusion, then map
   which semantic tokens exist.
4. **Current Figma page state.** Read the existing artboards, sub-frames and staging-area contents,
   so the plan respects what is already there.

### A.2 — Build the composition plan

For each frame, for each section in the hierarchy, for each breakpoint:

```
Frame 1.1 — SCR-NNN · <descriptor>        ← frame name per process/15 › Frame naming
                                            (a non-default state adds ` · <state>`; append trailing
                                             ` · <Breakpoint>` ONLY if the screen has >1 breakpoint)
  [SECTION] PageHeader (Header sub-frame)
    Instance: Navigation/TopBar  [componentKey: ...]
      properties:
        TEXT pageTitle = "<page title>"          (from spec content section)
        VARIANT density = comfortable             (from spec visual section)
        BOOLEAN showSearch = true                 (from spec default-state section)
      sizing: fill horizontal, hug vertical
  [SECTION] Hero (Content sub-frame, position 1)
    Instance: State/Empty       [componentKey: ...]
      properties:
        TEXT headline = "<empty-state headline>"  (from spec content section)
        INSTANCE_SWAP icon = Icon/Database         (from spec components section)
      sizing: fill horizontal, hug vertical
  [SECTION] PrimaryAction (Content sub-frame, position 2)
    Instance: Button/Primary    [componentKey: ...]
      properties:
        TEXT label = "<primary action label>"      (from spec content section)
      sizing: hug horizontal, hug vertical
```

### A.3 — Build the gap report

Surface every gap that would force Phase B to compromise. One gap type in the table needs naming
first. A **visually-plausible-but-semantically-wrong** choice is one that renders convincingly and
still carries the wrong meaning, such as a well-formed variant standing for the wrong state.

| Gap type | What to record | What the designer does |
|---|---|---|
| **Missing component** | Spec names a component not in inventory at `published` status | Accept placeholder route OR halt to invoke `figma-component` first |
| **Token gap** | Spec references a token not in the linked Foundation collection | Flag for `figma-tokens`; placeholder uses nearest available token |
| **Spec contradiction** | Layout conflicts with state/content (e.g. content for a non-existent state) | Edit the spec MD; re-run Phase A |
| **Ambiguous spec** | Elements listed without explicit order; breakpoint adaptation unstated | Disambiguate inline OR accept the agent's stated assumption as a deviation |
| **Visually-plausible-but-semantically-wrong risk** | Spec silent on which variant maps to which state (e.g. Button/Primary vs Button/Neutral for "Save") | Flag as a deviation; never guess silently |
| **Wireframe not reviewed** | no row for the screen in `product-context/design/wireframes/manifest.md`, or its review is `pending` | Soft warn; designer chooses |
| **Missing requirement** | The screen needs a field, exception, rule, screen, notification or register state that `requirements/` lacks | Nothing to decide here: file the `action` handoff to Definition now (below) and compose to the stated interim choice |

A missing requirement is filed as it is found, not at the checkpoint. Run
`scripts/handoff file --what "<gap>; interim: <what the frame shows meanwhile>" --ref <SCR-NNN or register ID>`.
The interim choice is what lets Definition confirm or overturn the design instead of reconstructing
it. The same rule holds for a gap found mid-section in Phase B. An interaction state is Design's own
and goes to `design-interaction`, not a handoff.

### A.4 — Batch-mode pattern report (optional)

If invoked across N screens:

- After per-screen plans, scan for repeated section patterns.
- Surface a **pattern report**, which is a note of the section compositions that recur across the
  batch. For example:
  "12 of 14 list views share Header → Filter → ListItem composition; consider promoting to a Template component."
- The designer then takes one of three exits. Approve all → Phase B. Accept the pattern → trigger
  `design-governance` + `figma-component` to build a Template, then re-run Phase A. Reject batch →
  drop to per-screen flow.

### A.5 — Designer checkpoint

Render plan + gap report. Four exits:

- **Approve as-is** → Phase B.
- **Edit the spec MD** (preferred, because it preserves intent traceability) → re-run Phase A.
- **Accept deviation** (mark a specific gap as an intentional override) → Phase B; deviation logged.
- **Abort** → no Figma mutations.

---

## Phase B — Execute (mutates Figma)

### B.1 — Create the `child` block frames first

Each plan `[SECTION]` becomes a **`child` block** inside the `parent` content frame, which
`figma-page-setup` created. Create the `child` frame or frames **before any other mutation**.
Reparenting across `figma_execute` boundaries silently fails, so the frame that will hold a
section's instances must exist first.

```
[child] {SectionName}          (one per section — role name is literally "child")
  Auto-layout: vertical
  Width: fill container (STRETCH — set after appendChild into parent)
  Height: hug contents (or layoutGrow=1 for the block that absorbs slack)
  Gap:     spacing/child gap
  Padding: L/R spacing/child padding · T/B spacing/parent padding
           (a pure grouping cluster instead binds padding to spacing/0)
```

Bind gap and all four paddings on each `child`. Set `layoutAlign='STRETCH'`, `layoutGrow` and the
bindings **after** appending into `parent`. See `_figma-api-rules.md` › *Parent/child layout binding*.

Distribution, meaning centring or pinning to the bottom, is grow + align on a content `child`,
**never** a spacer frame.

Within a `child`, wrap runs of ≥2 loose atoms in a **`grandchild`** frame (gap `grandchild gap`,
padding 0). An atom here is text *or* a placed instance. The `grandchild` is the L3 tight-cluster
tier, and it is **axis-agnostic**, so a title+subtitle stack and a two-button action row are the
same tier on different axes.

**Do not skip creating the block frame first.** Do not wrap a padded frame, which is a component,
and do not wrap a single-child frame, which is a crop frame.
See `process/15-screen-compose.md` › *Not a tier*.

### B.2 — Optional: place [ANNOTATION] Stories sidebar

If the spec's traceability block is populated and the project hasn't opted out:

```
[ANNOTATION] Stories — {ScreenID}
  Position: to the right of the rightmost artboard, semantic/spacing/2xl gap
  Auto-layout: vertical
  Padding: semantic/spacing/sm
  Gap: semantic/spacing/xs
  Fill: semantic/color/surface/raised
  Radius: semantic/radius/sm

  Contents:
  - "Stories: DS-NNN, DS-NNN" (from the spec traceability block)
  - "Spec: <one-line excerpt of the spec purpose>"
  - "Spec sync-hash: {hash}"
```

This is a designer review aid. It is the **only artifact** this skill creates outside the Content
wrapper frame. It is never published, never instantiated, and never referenced by other skills.

### B.3 — Compose section by section

For each `[SECTION]` in the plan, in hierarchy order:

1. **Validate the component is `published`.** Re-check the inventory just before instantiation,
   because it may have changed since Phase A.
2. **`figma_instantiate_component`** with the published `componentKey`. Place inside the wrapper at
   the correct position.
3. **`figma_set_instance_properties`** for all overrides (TEXT, VARIANT, BOOLEAN, INSTANCE_SWAP).
   **Never** use `node.characters`. It bypasses the property system and lets placeholder text leak.
4. **Apply sizing per the breakpoint section**, using `layoutSizingHorizontal` and
   `layoutSizingVertical`. The default is hug on both axes unless the spec specifies fill.
5. **Verify token inheritance.** Confirm that no raw value overrides leaked in. On a variable mode
   mismatch, call `setExplicitVariableModeForCollection` recursively (see `_figma-api-rules.md`).
6. **`figma_take_screenshot`** of the section just composed (not the full page).
7. **Designer review.** The exits are accept, nudge, re-plan-section, and abort. The hard cap is
   **3 iterations per section**, after which review is forced.

### B.4 — Missing-component handling (no block)

If a planned component is no longer `published` (or never was):

1. **Place a labelled placeholder frame** in the slot:
   ```
   [MISSING] {Category/ComponentName} variant={X}
     Auto-layout: vertical
     Width: fill container
     Height: 80px (semantic/sizing/placeholder)
     Padding: semantic/spacing/md
     Fill: semantic/color/surface/error-subtle
     Radius: semantic/radius/sm
     Contents:
       - Text: "MISSING: {Category/ComponentName} variant={X}"
       - Text: "Needed for {ScreenID} — see inventory CMP-NNN"
   ```
2. **Append to `product-context/design/foundation-library/inventory.md`**:
   ```
   | CMP-NNN | Category/ComponentName | component | draft | Working / <Page Name> | Needed for {ScreenID} — <one-line desc from spec> | triggering_screen: {ScreenID} | requested_by: figma-screen-compose | requested_at: {sync-hash} |
   ```
   The `triggering_screen` and `requested_by` fields let `design-foundation-library` Phase B
   aggregate "what is the design system being asked for, and for which screens". That aggregate is
   a roadmap signal.
3. **Continue composing** the rest of the section. Do **not** halt. The designer resolves the queue
   in batch via `figma-component` later.

`figma-parking-lot` reads `draft` entries with `requested_by: figma-screen-compose` and surfaces
them as a needed-but-missing queue at the start of each session.

### B.5 — Visually-plausible-but-semantically-wrong detection

For every VARIANT selection, cross-check against the spec's explicit state-to-variant mapping. If
the spec is silent on which variant matches the state, **flag as a deviation rather than guessing**.
The canonical failure is composing Button/Neutral for a "Save" action when the intent, and the
design-system convention, is Button/Primary.

### B.6 — Write the composition log

After each frame is composed, append to
`product-context/design/figma/composition-logs/{ScreenID}_composition-log.md`:

```markdown
<!-- artifact: product-context/design/figma/composition-logs/{ScreenID}_composition-log.md | version: N | mode: figma-screen-compose | updated: YYYY-MM-DD | evidence: SPEC-<area>-<n>@vM -->

# Composition Log — {ScreenID}

## Frame 1.1 — {Frame name = SCR-NNN · <descriptor> …, per process/15 › Frame naming}

**Composed at:** YYYY-MM-DD HH:MM
**Spec sync-hash at composition:** {hash}
**Composition sync-hash:** {hash}
**Wrapper node:** {nodeId}

### Sections placed
| Section | Component | componentKey | nodeId | Property overrides | Source spec sections |
|---|---|---|---|---|---|
| PageHeader | Navigation/TopBar | ... | ... | TEXT pageTitle="<title>"; VARIANT density=comfortable; BOOLEAN showSearch=true | layout, content, visual |
| Hero | State/Empty | ... | ... | TEXT headline="<headline>"; INSTANCE_SWAP icon=Icon/Database | layout, components, content |

### Deviations accepted by designer
- (None) | OR | Spec silent on Save button variant → composed as Button/Primary per design-system convention. Designer accepted YYYY-MM-DD.

### Designer overrides accepted (post-composition, from figma-handoff)
- (None) | OR | YYYY-MM-DD: Designer changed Hero gap from semantic/spacing/lg to semantic/spacing/xl in Figma. Recorded as one-off; spec not updated.

### Missing components flagged
- (None) | OR | CMP-NNN ListItem variant=destructive — placeholder dropped, queued to inventory + parking-lot.

### Requirement gaps handed off
- (None) | OR | handoff <id> to definition: task name has no FLD row. Interim: free-text, required, no length limit.

### Token gaps flagged
- (None) | OR | spec references semantic/color/feedback/warning-strong — not in current Foundation collection. Composed with semantic/color/feedback/warning. Flagged for figma-tokens.

### Proposed spec edits (NOT auto-applied — designer must accept in spec MD)
- (None) | OR | Content section currently reads "Add record"; composed instance uses "Add your first record" per the spec's empty-state language. Recommend update.

---

<!-- composition-sync-hash: {hash} -->
```

The log is **append-only**. Re-running composition for this screen appends a new "Frame 1.X" block,
and old entries stay.

### B.7 — Back-pressure (none auto-applied)

**Back-pressure** is the set of messages this skill sends upstream when composition finds work that
another skill owns. None of it is applied automatically. After Phase B completes a screen, surface:

- Inventory `draft` entries written this run →
  "{N} components flagged as needed-but-missing. Run `figma-component` when ready."
- Token gaps flagged →
  "{N} token gaps. Run `figma-tokens` when ready."
- Requirement handoffs filed this run →
  "{N} requirement gaps handed off to Definition: <ids>. Frames use the stated interim choices."
- Spec edit proposals →
  "{N} spec edits proposed in commented blocks at the bottom of `product-context/specs/SPEC-<area>-<n>.md`. Review and accept manually."
- Story orphans (traceability references story IDs not in the story map) →
  "Run `scripts/sync-traceability`."

---

## Sync versioning

After Phase B writes or updates the composition log:

```bash
scripts/sync-status          # provenance/version staleness sweep over product-context
scripts/sync-traceability    # research → requirement → spec → code chain integrity
scripts/sync-composition     # validate composition ↔ spec ↔ inventory
```

> `scripts/sync-composition` is the re-pathed successor to the source's `sync-composition.js`. The
> central scripts pass must create it; see the port ledger. Until it exists, run the four checks by
> hand:
>
> 1. Every composition log references a real spec.
> 2. Every `[MISSING]` placeholder has a matching inventory `draft` row.
> 3. Every spec-edit proposal is still commented.
> 4. The spec sync-hash at composition matches a real spec revision.

---

## Develop-loop sync — asymmetric direction rules

| Direction | Trivial change (content/label) | Structural change |
|---|---|---|
| **Spec → Figma → Prototype** | Auto-sync | Flag drift, designer approves |
| **Figma → Spec (via composition log)** | **Always require approval** — proposed edit written as a commented block | **Always require approval** |

Why the asymmetry? The composition log is *evidence* of what got built, and the spec is the
*intent ledger*. Conflating them erodes the spec's role as single source of truth. Trivial drift is
recorded but never silently merged upward.

---

## Inputs / outputs summary

**Reads:**
- `product-context/specs/SPEC-<area>-<n>.md` — the spec
- `product-context/design/foundation-library/inventory.md` — filter to `status: published`
- Linked-library variable collections via `figma_get_variables`
- Current Figma page state
- `product-context/design/wireframes/manifest.md` — the screen's review row, the soft-gate check

**Writes:**
- Figma mutations (within the wrapper frame inside the Content sub-frame)
- Optional `[ANNOTATION] Stories` frame next to the rightmost artboard
- `product-context/design/figma/composition-logs/{ScreenID}_composition-log.md` (append-only)
- `product-context/design/foundation-library/inventory.md` — `draft` entries for missing components
- Commented-block proposed edits at the bottom of the spec MD (never auto-applied)

**Never writes:**
- Tokens / variables (delegate to `figma-tokens`)
- New components (delegate to `figma-component`)
- Spec body sections (proposes edits as comments only)
- Parking-lot moves (delegate to `figma-parking-lot`)

---

## Anti-patterns

- **Bypassing this skill with raw `figma_execute`.** Loses composition logging, screenshot review,
  and back-pressure.
- **Instantiating local or staged components.** No `componentKey` discipline, so library updates
  won't propagate.
- **Calling `node.characters` instead of `setProperties`.** Lets placeholder text leak.
- **Full-page screenshots.** Hide truncation, overlap, missing instances.
- **Skipping the wrapper frame.** Guarantees orphan nodes when later mutations try to reparent.
- **Auto-applying proposed spec edits.** Erodes the intent ledger.
- **Blocking on missing components.** Kills batch throughput. Use placeholder + queue.
- **Looping past 3 iterations on a single section.** Force designer review instead.

---

## Position in the Figma pipeline

| # | Skill | Status |
|---|---|---|
| 1 | `figma-connect` | Always first |
| 2 | `figma-handoff` | Detect designer changes |
| 3 | `figma-file-setup` | If new file |
| 4 | `figma-tokens` | Tokens before elements |
| 5 | `figma-page-setup` | Per new page |
| 6 | `figma-component` | Per new component |
| **7** | **`figma-screen-compose`** | **Per screen — places instances into the page-setup frames** |
| 8 | `figma-parking-lot` | End of completed page |
| 9 | `figma-inventory` | After lifecycle changes |
| 10 | `figma-audit` | Before library migration |
| 11 | `figma-docs` | After audit |
| 12 | `figma-library-mode` | Migration phase only |
