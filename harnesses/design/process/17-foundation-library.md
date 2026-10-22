# Foundation Library

> **Design role** | Skill: [`design-foundation-library`](../skills/design-foundation-library/SKILL.md) (umbrella over `figma-tokens`, `figma-component`, `figma-parking-lot`, `figma-inventory`, `figma-audit`, `figma-docs`, `figma-library-mode`) | Write-scope: `product-context/design/foundation-library/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats live in the umbrella and its sub-skills, the Plugin API rules in `figma-plugin-api`, and the
steps every Design mode shares in the role brain, [`CLAUDE.md`](../CLAUDE.md).

## Why this matters

Every screen is assembled from the library, whether a designer draws it or `design-screen-compose`
drafts it. If the library is inconsistent, every screen inherits the inconsistency; if it is sound,
a change made once reaches every screen that uses it. That is why the library is treated as the
**durable** design surface and per-sprint working files as **disposable** scratch space: the library
is what persists, what publishes, and what every sprint consumes.

## The mental model

The library is a supply chain. Tokens are the raw materials, components are the parts, and published
library files are the warehouse that working files draw from. This mode owns the parts; screen
composition assembles them. Phase A builds the supply chain once, from the visual and content
direction. Phase B keeps it stocked as sprints ask for parts it does not have yet, which arrive as
`draft` inventory rows, parked components or designer overrides that `figma-handoff` classifies.

## Why three tiers of tokens

Primitives hold the only raw values; semantic tokens give them a purpose; component tokens tie them to
a part. A change at the right tier then reaches exactly what it should: re-tune a primitive and
every role that aliases it moves; re-point a semantic role and every component that uses it follows.
A raw value anywhere above the primitive tier breaks that chain silently, which is why the rule is
zero hardcoded values in any library component.

## Why one name grammar, collections by mode, and code names on the variable

A token name is read by three audiences: a designer in the variable picker, an agent binding it
through the Plugin API, and a developer typing a CSS custom property. One grammar
(`tier/category/role/variant/state`, lowercase kebab) lets each of them guess a name correctly, lets
a test reject a malformed one, and keeps names inside the design-tokens format, so the pull into
code never has to escape anything.

Collections group tokens by what changes them (light and dark, large to small screens, or nothing)
rather than by topic, because a mode belongs to a collection: a topic-based collection either carries
modes most of its tokens ignore or splits one topic's dark-mode values from their light ones.

The CSS name is stored on each variable, as its Web code syntax, instead of being derived by a
transform on the code side. Figma's Dev Mode then shows designers the name developers use, the pull
reads one field instead of re-deriving a rule, and a rename in Figma is a deliberate, visible change
to that field. Because a variable cannot move between collections, a reorganisation is a migration
(new variable, alias the old one to it, rebind, retire a publish later) rather than a rename, which
is why `figma-tokens` keeps a procedure for it.

## Why the library is the Figma side only

The context plane holds guidance (`FOUNDATION.md`) and the inventory; the token **values** live in
Figma, the visual source of truth, and in code (`product-codebase/src/design-system/`), built from
Figma. Keeping a value mirror here would create a third copy that drifts. Develop's
`design-component-library` builds the code side; this mode triggers it after publication, and Figma is
always the source of that mirror, never the reverse.

## Why the inventory is a ledger

Figma knows what a component looks like, not where it is in its life: whether it was requested by a
screen, parked, audited or published, and which screens asked for it. The inventory records that, in
one format, with an ID per asset that the knowledge graph links to. Clustering `draft` requests across
screens is how a missing template shows up before anyone builds the same thing twice.

## Why rendering decisions go to Develop as context

Publication and token revisions reach code on their own, through the code mirror. A decision that
changes how code must render something beyond a value does not: a new token tier, a binding rule
(all spacing binds, including zero), the `parent → child → grandchild` layout model, or a component's
state model. Code built before it is now wrong, and nothing in the token pipeline says so. That is why
such a decision is filed as a `context` handoff to Develop the moment it is recorded.

## Feeds into

- **[Screen compose](15-screen-compose.md)**: published components are the only parts composition places
- **Develop's `design-component-library`**: publication and token revisions trigger the code mirror
- **[Prototype](16-prototype.md)**: consumes the code mirror
- **`design-governance`**: versioning and deprecation; recurring patterns come back as candidates
