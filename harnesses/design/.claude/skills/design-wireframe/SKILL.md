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
> - **Common mistake:** making wireframes too polished — if stakeholders comment on aesthetics, it's too refined.

> **Write-scope.** Writes only to `product-context/design/wireframes/`. Stakeholder feedback flows
> back into the **spec** (`product-context/specs/…`, owned by `design-canvas`), not into the
> wireframe directly and never into Figma.

## Dependency check

### Hard (blocks if missing)

| Required | Provides | Check |
|---|---|---|
| Specs | frame inventory, layout, components, content, states | `product-context/specs/SPEC-*.md` exist |

### Soft (used if available, read-only)

- `requirements/stories/walking-skeleton.md` — flow order for wiring screens
- `requirements/ia/screen-inventory.md` — screen list and purposes
- `requirements/stories/story-map.md` — secondary flows

## Step 0 — ground & check staleness

0. **Traceability check.** Every wireframed screen traces to a spec. If there's no spec for a screen,
   that's a gap — wireframe nothing un-spec'd; flag it.
1. **Staleness sweep.** Run `scripts/sync-status`. Compare recorded spec versions against current
   specs. If a spec changed, report which wireframes are affected and ask: regenerate or proceed?
   Rebuild only affected wireframes — don't rebuild the full set.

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

Copy `templates/wireframe-style.css` → `product-context/design/wireframes/screens/style.css` if it
does not exist — static, never regenerated. It enforces monospace, a single accent colour for
clickable regions, no other colour.

### Step 2 — build screen by screen

For each spec in scope, read: frame inventory → how many wireframes; layout & content hierarchy →
spatial arrangement; components needed → use those labels exactly; states → each significant state
gets its own page; content specification → real labels, never lorem ipsum. Render the ASCII wireframe
using box-drawing characters `┌ ┐ └ ┘ ├ ┤ ─ │`, `↓`/`→` for auto-layout direction, `[sticky]`
`[scrollable]` `[collapsed]` annotations, `(optional)` for conditional regions, `{SlotName}` for
dynamic content, max width 72 characters. Wrap in HTML with the shared stylesheet, including the
review-framing header and a footer (screen name, spec reference, frame number). One HTML file per
frame per significant breakpoint, named `SPEC-<area>-<n>_<screen-name>[_state][_breakpoint].html`.

### Step 3 — wire navigation

Following the walking skeleton as the primary flow: mark clickable regions `[▸ Label →]`, wrap them
in `<a>` links to target screen files, wire IA navigation paths, add secondary-flow links from the
story map, ensure every screen is reachable from the index.

### Step 4 — generate index

Create `screens/index.html`: screen map (all screens + descriptions + links), flow diagram (walking-
skeleton order), legend (conventions), entry point for review.

### Step 5 — stakeholder review

Present for review. For each round, copy `templates/wireframe-feedback.tpl.md` →
`product-context/design/wireframes/feedback/round-N.md`. Collect structured feedback per screen
(missing / wrong / unnecessary / misplaced) and at the flow level (missing screens, wrong order, dead ends).

### Step 6 — incorporate feedback

For each piece of structural feedback: update the relevant **spec** (not the wireframe directly) —
this is a hand-off to `design-canvas` if you are not also operating that mode — then regenerate
affected wireframes, update the manifest, and repeat review if changes are significant.

### Step 7 — archive

When Figma execution begins: move wireframe HTML to `archive/`, note the archive date in the
manifest. Wireframes are no longer maintained or referenced.

## Create — paths & provenance

Stamp a provenance header on the manifest and generated pages:

```
<!-- artifact: product-context/design/wireframes/manifest.md | mode: design-wireframe | updated: <DATE> | evidence: SPEC-<area>-<n>.md@vN -->
```

Create parent dirs on first write. Never write outside `product-context/design/wireframes/**`.

## Fidelity anchoring rules (non-negotiable)

1. **Visual anchoring.** Monospace, box-drawing characters, no colour except a single accent for
   clickable regions. No CSS mistakable for design intent; no images, icons, gradients.
2. **Review framing.** Every page: *"You're reviewing STRUCTURE and FLOW. What's missing? What's in
   the wrong place? What shouldn't be here?"*
3. **Feedback capture.** The structured template feeds back into the **spec**, never into Figma.
4. **Deliberate disposability.** Archived when Figma starts; never maintained alongside high-fidelity work.
5. **Naming discipline.** This is `design-wireframe`, never "lo-fi prototype." `wireframes/`, never
   "low-fidelity prototype directory."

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

- **Specs are the source.** Wireframes render from specs; changes go to the spec first, then regenerate.
- **Component labels must match** the spec's component names. No invented names.
- **Use real content** from the spec's content specification. Lorem ipsum defeats content validation.
- **Walking skeleton first**, then secondary flows.
- **One wireframe per frame per significant breakpoint** — only where layout fundamentally changes.
- **Wireframes are disposable** — archived when Figma starts, never synced, never maintained.
- **If stakeholders comment on aesthetics, it's too refined** — strip it back.
- **Soft gate for composition.** When `figma-screen-compose` Phase A starts, it warns if no wireframe exists for the screen (soft gate — designer can proceed). The wireframe remains the structural validation gate before visual execution.
