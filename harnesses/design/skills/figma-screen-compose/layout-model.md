# Screen layout model and frame naming

`figma-screen-compose` reads this before creating or retrofitting any screen frame. It is the one home
of the layout rules; the binding code is in `figma-plugin-api` › *Parent/child layout binding*, the
token definitions in `figma-tokens`, and the code-side mirror in Develop's
`implement-screen/layout-model.md`. Why the model exists: chapter 15.

## The parent/child layout model

Every screen is a strict **parent → child → grandchild** auto-layout tree in which
**all spacing binds to a variable — including zero**. This is the house layout contract: it makes
global rhythm
tunable from a handful of tokens and leaves no raw spacing number anywhere in the frame tree. Three
standardised nesting levels, tightest gap innermost.

**Structure.** The artboard/device frame holds:

- **Chrome** — status bar, home indicator, nav bar: untouched published components, siblings of
  `parent`, never wrapped by it.
- **`parent`** (L1) — the single content region between the chrome (the frame formerly called
  `body` / `Content`). Named literally `parent`.
- **`child`** (L2) — semantic content blocks inside `parent` (header · form · actions · footnote …).
  `parent` contains **only** `child` frames; every leaf element lives inside some `child`.
- **`grandchild`** (L3) — a tight cluster of **≥2 loose atoms** inside a `child` — text *or* placed
  instances (a title+subtitle header, a hero copy group, a two-button action row, a chip row). The
  tightest tier, and the only **axis-agnostic** one: a title+subtitle stack and a two-button row are
  the *same* tier on different axes, both at `semantic/spacing/layout/grandchild-gap` with no inset. Component
  internals are out of scope (a Card / Input owns its own spacing) — L3 governs only what the
  *screen* composes loosely. Applied where a cluster exists, **not** forced on every `child`.

**Not a tier.** Two shapes are routinely mistaken for containers and must not be named or bound —
in one product's frame audit they were about a third of all frames, and most of the apparent "drift":

- a frame carrying **its own padding** is a **component** (chip · sheet · card · list row), not a
  tier — componentise it, and its internals leave L3's scope by the rule above;
- a frame with **≤1 child and no gap/padding** is a **crop frame** (clipping a glow or bleed that
  overflows its box), not a container — leave it unnamed and unbound.

Both rules are corollaries of "L3 governs only what the screen composes loosely". They are written
out because the omission is what let a third of the frame tree drift onto raw primitives: with no
tier that fits, a composer reaches for a raw number rather than asking whether the thing is a tier
at all.

**Frame naming.** Every screen artboard frame — whether on its own per-screen working page or grouped
on a themed page (e.g. `🚧 States & Errors`) — carries **one** name, so the frame reads back to its
`SCR-NNN` and its `screen-inventory` row at a glance:

```
SCR-NNN · <descriptor>[ · <state>][ · <Breakpoint>]
```

- **`SCR-NNN`** — the stable screen ID from the `screen-inventory` row (the canonical screen SSOT).
- **` · `** — space · middot · space joins every segment. Never an em-dash, never a hyphen.
- **`<descriptor>`** — the canonical screen name from that same row
(`SCR-001 · Welcome & privacy intro`). A non-default state extends the chain with its role · surface
· state
  (`SCR-049 · Kid · Redeem · offline, can't redeem yet`) — a state is a *section of that screen's
  spec*, never a new `SCR-NNN`.
- **`· <Breakpoint>`** — the **trailing** segment (`Mobile` / `Tablet` / `Desktop` / `Wide`), appended
  **only when the screen is realised at more than one breakpoint**. It appears the moment a second
  breakpoint frame exists, and not before — so a single-breakpoint product (e.g. a mobile-only app)
  never carries it. Breakpoint count is decided per screen during page setup (`figma-screen-compose`); there is no
  product-level breakpoint setting to maintain.

Page setup in `figma-screen-compose` names the artboard to this convention, and composition reuses it (and applies
it to any state frame it clones). Neither invents a name the `screen-inventory` row doesn't back. The
spec's `## Figma reference` pointer and `figma_frame` field MUST match the name **verbatim** — that is
how the figma-console bridge resolves the frame by name.

**Six layout tokens** under `semantic/spacing/layout/` (aliases onto the spacing scale, tuned per
project; names and CSS names follow the `figma-tokens` schema):

| Token | Governs |
|---|---|
| `…/layout/parent-gap` | gap between `child` blocks inside `parent` |
| `…/layout/parent-padding` | `parent` padding (all sides) **and** every content `child`'s vertical (T/B) padding |
| `…/layout/child-gap` | gap between items inside a `child` |
| `…/layout/child-padding` | a content `child`'s horizontal (L/R) padding |
| `…/layout/grandchild-gap` | gap between atoms inside a `grandchild` cluster (tightest tier) |
| `…/layout/grandchild-padding` | a `grandchild`'s padding — aliases `semantic/spacing/none` (clusters add no inset) |

**Role → token binding:**

- **screen root** → gap + all four paddings = `semantic/spacing/none` (a *declared* zero, never an unset default).
- **`parent`** → gap = `parent-gap`; padding ×4 = `parent-padding`.
- **content `child`** → gap = `child-gap`; L/R = `child-padding`; **T/B = `parent-padding`** — vertical
  rhythm stays governed by one token; horizontal inset is the child's own.
- **`grandchild`** (tight cluster, either axis) → gap = `grandchild-gap`; padding = `grandchild-padding` (0).

This makes the geometry a function of a few base values: horizontal content inset =
`parent-padding + child-padding`; vertical margins/between-block = `2 × parent-padding`; and a
**three-tier gap ladder** — `grandchild-gap` (intra-cluster, tightest) < `child-gap` (items in a
block) < `2 × parent-padding` (between blocks). Set the base primitives so those match the design's
intended gutters; every screen re-breathes at once when they change.

**Distribution is grow + align, never spacer frames.** Never insert empty frames to push content
around. To centre or pin, give the content `child` `layoutGrow = 1` and set its
`primaryAxisAlignItems`: `CENTER` for a centred hero, `MIN` to hold content at the top so a trailing
`child` pins to the bottom. (Where a screen centred content via the old `body`'s own
`primaryAxisAlignItems`, preserve that — don't override an alignment the source already carried.)

> **Retrofitting an old `body` screen:** rename `body` → `parent`; segment its children into `child`
> blocks at the designer's own region boundaries (where grow-spacers sat); delete every spacer;
> reproduce their distribution with grow + align; wrap every run of ≥2 loose atoms in a `child` —
> text or instances, on either axis — into a `grandchild`, leaving padded frames (components) and
> single-child wrappers (crop frames) alone. Content, components and composition are preserved —
> only the spacing conforms to the tokens.
