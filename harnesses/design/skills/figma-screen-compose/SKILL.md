---
name: figma-screen-compose
description: >
  Drafts one screen in Figma from its spec: gathers the product's principles and the designer's
  existing screens, sets up the page, plans the composition for review, then places published
  components section by section and logs what it built. Triggers on: "compose <screen>", "first
  draft of SCR-", "draft this screen in figma", "assemble the screen", "add page for", "fill the
  page". Not for a whole sprint's working file (design-screen-compose) or building components
  (figma-component).
---

# Screen composition — a first draft of one screen

> **Design role.** Writes the sprint's Figma working file, the composition log in
> `design/figma/composition-logs/`, `draft` rows in the inventory, and proposals as commented blocks
> at the end of a spec. **Before the first `figma_execute`:** load the `figma-plugin-api` skill
> (`harnesses/design/skills/figma-plugin-api/SKILL.md`) and follow it. Layout and frame naming:
> [`layout-model.md`](layout-model.md) in this folder. Run **Before you write** and **Close out** in
> the Design role rules. Why: chapter [`15-screen-compose.md`](../../process/15-screen-compose.md).

Composition is **assembly, not fabrication**: it places published library components, following the
spec, into a draft the designer reacts to. The spec says what the screen must do; it does not say how
it is laid out, because Figma owns layout. Layout decisions come from the product's declared
principles, its patterns and the screens the designer has already built. **Phase A** plans without
touching Figma; **Phase B** builds, section by section, with the designer reviewing each.

## Hard rules

- **Brief first.** No draft without the generation brief (A.1). If the composition principles are
  missing or thin, stop and work them out with the designer; never fall back on generic layout.
- **Every layout decision cites its reason**: a principle, a pattern or an example screen.
- **Published library instances only**, with a valid `componentKey` and `published` in the inventory.
  Never a local, parking-lot or detached component. Use the **highest-level** published component that
  fits: an organism before its molecules, a molecule before its atoms.
- **Never build components here.** A missing one gets a placeholder and an inventory request (B.4).
- **Never reach inside an instance.** Set its properties with `setProperties`, never by editing a
  nested layer or `node.characters`; a needed change with no property is a component gap.
- **Zero hardcoded values**; every value comes from the variables on the published components.
- **The layout model holds**: no absolute x/y, gap and all four paddings bound on every frame
  (including zero), clusters wrapped in a `grandchild`, distribution by grow and align
  ([`layout-model.md`](layout-model.md)).
- **Discover tokens across linked libraries**; `getLocalVariableCollectionsAsync()` alone reports
  "no variables" when the tokens live in the library.
- **Create a section's `child` frame before anything goes into it**; reparenting across
  `figma_execute` calls silently fails.
- **Screenshot each section, not the page**: a full-page shot hides truncation and overlap.
- **Never edit the spec.** Every proposed change, even a label, is a commented block at its end.
- **The composition log is append-only**, and a section gets at most three review rounds before the
  designer decides.

## Step 0 — is upstream current?

`figma-connect` has confirmed the bridge. Then check:

| What | Check |
|---|---|
| Spec | committed; note `git -C product-context log -1 --format=%h -- specs/SPEC-<area>-<n>.md`. If the screen has a log, the spec has no commits since the one it records |
| Inventory | updated since this screen was last composed |
| Tokens | `figma_get_variables` with linked libraries returns the Foundation collections |

Report anything stale and ask whether to proceed, refresh or stop.

## Phase A — plan (read-only on Figma)

### A.1 Generation brief

Gather what shapes the draft, before reading the spec's details:

1. `design/foundation-library/FOUNDATION.md`: brand attributes, visual principles and the
   **composition principles** (density, hierarchy, actions, navigation, data, domain conventions).
2. `research/design-brief.md` principles; `design/content/voice-tone.md`.
3. Earned principles in `design/governance/design-principles.md` and patterns in
   `pattern-library.md` (`GP-`, `PA-`).
4. **Example screens**: two or three screens marked `figma-readiness: ready` in the screen inventory
   that are closest in pattern (a list to a list, a form to a form). Read their frames: structure,
   component choices, density.

If FOUNDATION.md has no composition principles, or they do not answer how this kind of screen is laid
out, **stop**. Tell the designer what is missing and run `design-visual`'s composition-principles step
with them. Resume once it is written.

### A.2 Read the spec, the inventory and the tokens

From the spec: the frame inventory (one frame per state), the traceability block (stories, rules,
interaction specs), components needed, states, the content specification (strings come from
`design/content/`), the accessibility specification and the breakpoint notes. From the inventory: only
`published` rows. From Figma: the linked-library token catalogue and the page's current state.

### A.3 Plan

For each frame, each section, each breakpoint: the component, its property values, its sizing, and
the reason.

```
Frame 1.1 — SCR-012 · Claims list
  [SECTION] Header (chrome)
    Navigation/TopBar [componentKey …]  TEXT title="Your claims" (content: claims.title)
    why: composition principle "Navigation: stack with a titled top bar"
  [child] Summary
    Card/Summary [componentKey …]  VARIANT density=compact
    why: principle "Density: compact for repeat users"; matches example SCR-004
  [child] List
    List/Claim [componentKey …]  SLOT rows ← List/Row ×n
    why: pattern PA-003 "list with status"; highest-level component that fits
```

### A.4 Gaps

| Gap | Record | The designer |
|---|---|---|
| Missing component | named by the spec, not `published` | accepts a placeholder, or stops for `figma-component` |
| Token gap | the spec implies a token the Foundation lacks | it goes to `figma-tokens`; the placeholder uses the nearest token |
| Spec contradiction | content for a state that does not exist, and the like | edits the spec, then Phase A re-runs |
| Ambiguous spec | order or breakpoint behaviour unstated | decides, or accepts the stated assumption as a deviation |
| Plausible but wrong | the spec does not say which variant means which state (Primary or Neutral for "Save") | decides; never guess silently |
| Missing principle | no principle or example decides a layout question | answers it; it goes to FOUNDATION.md through `design-visual` |
| Missing requirement | a field, exception, rule, screen, notification or register state `requirements/` lacks | nothing: file the handoff now (below) and compose to the stated interim choice |

**A missing requirement is filed the moment it is found**:
`scripts/handoff file --ref <SCR-NNN or register ID> --what "<gap>; interim: <what the frame shows>"`.
An interaction state is Design's own and goes to `design-interaction` instead.

When planning several screens, also report section compositions that recur across them ("12 of 14
list screens share Header → Filter → List"): a template candidate for `design-foundation-library`.

### A.5 Designer checkpoint

Show the plan, its reasons and the gaps. The designer approves, edits the spec (Phase A re-runs),
accepts a named deviation, or stops.

## Page setup (when the screen's page does not exist yet)

1. **Page** named `NN - <Screen Name>`, inserted before `🅿️ Parking Lot`, which always stays last.
2. **Breakpoints** from the spec's breakpoint notes, else by product: mobile-only gets Mobile;
   responsive gets each one used; a web app gets at least Desktop and Wide.

   | Breakpoint | Frame |
   |---|---|
   | Mobile | 390 × 844 |
   | Tablet | 768 × 1024 |
   | Desktop | 1440 × 900 |
   | Wide | 1920 × 1080 |

   Arrange them left to right, Mobile to Wide, `semantic/spacing/3xl` apart.
3. **Artboard** per breakpoint, named to the frame-naming rule in [`layout-model.md`](layout-model.md):
   vertical auto-layout, the breakpoint's width, hug height, fill `semantic/color/background/primary`,
   gap and paddings bound to the zero token (a declared zero). Inside it: the **Header** and **Footer**
   chrome frames (horizontal, fill width, fixed height, holding published chrome components), and the
   single **`parent`** content frame between them (vertical, fill, `semantic/spacing/layout/parent-gap`,
   `…/parent-padding` on all four sides).
4. **Staging frame** `[STAGING] <Page Name>` to the left of the leftmost artboard,
   `semantic/spacing/2xl` away: vertical, 400 wide, hug height, no fill. New local components are
   held here before the Parking Lot.
5. **Page annotation** `[ANNOTATION] Page Info` at the top left, outside the artboards: page name,
   version, date and status (Draft, Review, Final).

Layer names: `[FRAME]` for structure, `[SECTION]` for named content sections, `[STAGING]`,
`[ANNOTATION]`; component instances keep their component's name; artboards take the frame name.

## Phase B — build (mutates Figma)

1. **`child` frames first.** For each planned section, create its `child` inside `parent`, append it,
   then stretch, grow and bind it as [`layout-model.md`](layout-model.md) says.
2. **Optional stories annotation** to the right of the rightmost artboard: the story IDs from the
   spec's traceability block, the spec purpose and the spec commit. It is the only thing created
   outside the artboards, and is never published.
3. **Each section, in order:** re-check the component is `published`; instantiate it with
   `figma_instantiate_component`; set every property with `figma_set_instance_properties`; apply the
   sizing; confirm no raw value leaked in (apply the variable mode recursively on a mismatch); take a
   screenshot of the section; the designer accepts, nudges, re-plans or stops (three rounds at most).
4. **Missing component** (no block): place a `[MISSING] <Category/Name> variant=<x>` placeholder in the
   slot, append a `draft` row to the inventory in its template's columns (next `CMP-NNN`,
   `triggering_screen` = this screen, `requested_by` = `figma-screen-compose`), and carry on.
5. **Variant check**: every variant chosen matches the spec's state mapping; where the spec is silent,
   it is a deviation for the designer, never a guess.
6. **Log** each frame by appending to `<SCR-NNN>_composition-log.md`:

   ```markdown
   ## Frame 1.1 — SCR-012 · Claims list
   **Composed:** YYYY-MM-DD HH:MM · **Spec commit at composition:** <hash> · SPEC-CLM-1 [[SPEC-CLM-1]]
   **Brief:** FOUNDATION.md@vN composition principles; examples SCR-004 [[SCR-004]]; patterns PA-003 [[PA-003]]
   | Section | Component | componentKey | nodeId | Properties set | Why |
   |---|---|---|---|---|---|
   **Deviations accepted** · **Missing components** (CMP-NNN [[CMP-NNN]]) · **Requirement handoffs** ·
   **Token gaps** · **Proposed spec edits** (also as commented blocks in the spec)
   ```

   A re-run appends a new frame entry; old entries stay.
7. **Report back**: components requested (run `figma-component` when ready), token gaps
   (`figma-tokens`), requirement handoffs filed, spec edits proposed, and any story IDs not in the
   story map. Run `scripts/sync-composition`.

*Done when* every planned section is placed or has a placeholder, every deviation is the designer's
decision, the log records the spec commit and the brief, and `sync-composition` lists nothing for the
screen.
