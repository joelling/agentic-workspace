---
name: design-wireframe
description: >
  Builds clickable ASCII wireframes from specs for structural and flow validation before Figma.
  Static HTML with monospace styling — deliberately rough to elicit feedback on structure, not
  aesthetics. Disposable: archived when Figma begins. Creates artefacts into
  product-context/design/wireframes/. Triggers on: "wireframe", "ascii wireframe", "clickable
  wireframe", "structural review", "flow validation", "validate layout", "wireframe this screen",
  "sketch the flow", or when specs are ready and the designer wants structural validation before
  Figma. Second of the four sequential Develop-loop modes (canvas → wireframe → screen-compose →
  prototype). Soft gate before screen-compose; archived when Figma starts.
---

# Clickable ASCII Wireframe — structural validation before Figma

> **Quick reference**
> - **Purpose:** validate flow, layout, and content hierarchy with stakeholders before Figma investment.
> - **Inputs:** specs (hard dep), walking skeleton, screen inventory.
> - **Outputs:** clickable HTML wireframes → `product-context/design/wireframes/`.
> - **Hard rules:** fidelity anchoring is non-negotiable. No colour, no polish. Feedback flows into the **spec**, not Figma. Archived when Figma starts.
> - **Common mistake:** making wireframes too polished. If stakeholders comment on aesthetics, the wireframe is too refined.

> **Write-scope.** Write-scope is the set of paths a mode may write to. This mode writes only to
> `product-context/design/wireframes/`.
>
> Stakeholder feedback flows back into the **spec**, which lives at `product-context/specs/…` and is
> owned by `design-canvas`. It does not flow into the wireframe directly, and never into Figma.

## Dependency check

### Hard (blocks if missing)

| Required | Provides | Check |
|---|---|---|
| Specs | frame inventory, layout, components, content, states | `product-context/specs/SPEC-*.md` exist |

### Soft (used if available, read-only)

- `requirements/stories/walking-skeleton.md` — flow order for wiring screens
- `requirements/ia/screen-inventory.md` — screen list and purposes
- `requirements/stories/story-map.md` — secondary flows

The **walking skeleton** is the thinnest end-to-end path through the product, touching every
backbone activity. Here it sets the order in which screens are wired.

## Step 0 — ground & check staleness

Start with the traceability check. Every wireframed screen traces to a spec. Where a screen has no
spec, that is a gap: flag it, and wireframe nothing un-spec'd.

Then sweep for staleness. Run `scripts/sync-status`, and compare the recorded spec versions against
the current specs. If a spec has changed, report which wireframes are affected and ask whether to
regenerate or proceed. Rebuild only the affected wireframes, not the full set.

## Workflow

### Step 1 — scaffold

Create the directory if absent:

```
product-context/design/wireframes/
├── manifest.md
├── feedback/
├── archive/
└── screens/
    ├── index.html
    └── style.css
```

Copy `templates/wireframe-style.css` to `product-context/design/wireframes/screens/style.css` if
that file does not already exist. The stylesheet is static and never regenerated. It enforces
monospace type and a single accent colour for clickable regions, with no other colour.

### Step 2 — build screen by screen

For each spec in scope, read five sections and let each one drive part of the wireframe:

| Spec section | What it determines |
|---|---|
| frame inventory | how many wireframes |
| layout & content hierarchy | spatial arrangement |
| components needed | the component labels, used exactly as the spec names them |
| states | each significant state gets its own page |
| content specification | real labels, never lorem ipsum |

Then render the ASCII wireframe using these conventions:

- box-drawing characters `┌ ┐ └ ┘ ├ ┤ ─ │` for structure
- `↓`/`→` for auto-layout direction
- `[sticky]` `[scrollable]` `[collapsed]` annotations
- `(optional)` for conditional regions
- `{SlotName}` for dynamic content
- a maximum width of 72 characters

Wrap the result in HTML that uses the shared stylesheet. Include the review-framing header, plus a
footer carrying the screen name, the spec reference and the frame number. The **review-framing
header** is the prompt at the top of every page that tells the reviewer which kind of feedback is
wanted; its exact wording is fixed by fidelity anchoring rule 2 below.

Produce one HTML file per frame per significant breakpoint, named
`SPEC-<area>-<n>_<screen-name>[_state][_breakpoint].html`.

### Step 3 — wire navigation

Take the walking skeleton as the primary flow. Mark clickable regions with `[▸ Label →]`, and wrap
each one in an `<a>` link pointing at the target screen file. Wire the IA navigation paths, then add
secondary-flow links from the story map. Every screen must be reachable from the index.

### Step 4 — generate index

Create `screens/index.html`. It carries four things: a screen map listing every screen with its
description and link, a flow diagram in walking-skeleton order, a legend covering the conventions,
and the entry point for review.

### Step 5 — stakeholder review

Present the wireframes for review. For each round, copy `templates/wireframe-feedback.tpl.md` to
`product-context/design/wireframes/feedback/round-N.md`.

Collect structured feedback at two levels. Per screen, ask what is missing, what is wrong, what is
unnecessary, and what is misplaced. At the flow level, ask about missing screens, wrong order, and
dead ends.

### Step 6 — incorporate feedback

For each piece of structural feedback, update the relevant **spec** rather than the wireframe
directly. That is a hand-off to `design-canvas` if you are not also operating that mode. Then
regenerate the affected wireframes, update the manifest, and repeat the review if the changes are
significant.

### Step 7 — archive

When Figma execution begins, move the wireframe HTML to `archive/` and note the archive date in the
manifest. Wireframes are no longer maintained or referenced after that point.

## Create — paths & provenance

Stamp a provenance header on the manifest and generated pages:

```
<!-- artifact: product-context/design/wireframes/manifest.md | mode: design-wireframe | updated: <DATE> | evidence: SPEC-<area>-<n>.md@vN -->
```

Create parent dirs on first write. Never write outside `product-context/design/wireframes/**`.

## Fidelity anchoring rules (non-negotiable)

**Fidelity anchoring** is the set of rules that keep the wireframe visibly rough, so that reviewers
stay on structure instead of drifting to surface. None of the five is negotiable.

1. **Visual anchoring.** Monospace, box-drawing characters, no colour except a single accent for
   clickable regions. No CSS mistakable for design intent; no images, icons, gradients.
2. **Review framing.** Every page carries this header:
   *"You're reviewing STRUCTURE and FLOW. What's missing? What's in the wrong place? What shouldn't be here?"*
3. **Feedback capture.** The structured template feeds back into the **spec**, never into Figma.
4. **Deliberate disposability.** Archived when Figma starts; never maintained alongside high-fidelity work.
5. **Naming discipline.** The mode is `design-wireframe`, never "lo-fi prototype." The directory is
   `wireframes/`, never "low-fidelity prototype directory."

### Example wireframe

```
┌─────────────────────────────────────────┐
│ TopNav [sticky]                         │
│  Logo   [▸ Search →]   [▸ Profile →]   │
├─────────────────────────────────────────┤
│ →                                       │
│ ┌───────────┐ ┌───────────────────────┐ │
│ │ Sidebar ↓ │ │ Main Content ↓        │ │
│ │ [▸ Users] │ │ ┌───────────────────┐  │ │
│ │   Reports │ │ │ PageHeader        │  │ │
│ │   Settings│ │ │ "Active Records"  │  │ │
│ │           │ │ ├───────────────────┤  │ │
│ │           │ │ │ DataTable         │  │ │
│ │           │ │ │  [scrollable]     │  │ │
│ │           │ │ ├───────────────────┤  │ │
│ │           │ │ │ ActionBar         │  │ │
│ │           │ │ │ [▸ Add New →]     │  │ │
│ │           │ │ └───────────────────┘  │ │
│ └───────────┘ └───────────────────────┘ │
└─────────────────────────────────────────┘
```

## Output checklist

- [ ] `product-context/design/wireframes/manifest.md` — screen mappings + review status `[synthesis]`
- [ ] `product-context/design/wireframes/screens/index.html` — entry point with screen map + flow `[synthesis]`
- [ ] `product-context/design/wireframes/screens/style.css` — monospace, no polish `[pure template]`
- [ ] `product-context/design/wireframes/feedback/round-N.md` — structured feedback per round `[pure template]`
- [ ] All pages include the review-framing header
- [ ] All clickable regions link to correct target screens
- [ ] Walking-skeleton flow navigable end-to-end
- [ ] Component labels match spec frame/component names; real content, no lorem ipsum
- [ ] All screens reachable from the index

## Rules

- Specs are the source. Wireframes render from specs, so a change goes to the spec first, and the
  wireframe is regenerated afterwards.
- Component labels match the spec's component names. Do not invent names.
- Use real content from the spec's content specification. Lorem ipsum defeats content validation.
- Wire the walking skeleton first, then the secondary flows.
- One wireframe per frame per significant breakpoint, and only where the layout fundamentally
  changes.
- Wireframes are disposable. They are archived when Figma starts, never synced, never maintained.
- If stakeholders comment on aesthetics, the wireframe is too refined. Strip it back.
- Soft gate for composition. A **soft gate** warns rather than blocks. When `figma-screen-compose`
  Phase A starts, it warns if no wireframe exists for the screen, and the designer can proceed. The
  wireframe remains the structural validation gate before visual execution.
