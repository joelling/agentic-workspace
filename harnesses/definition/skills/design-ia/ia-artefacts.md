# IA artefact formats

Read the section for the artefact you are writing. Every file opens with its provenance header and
lives under `product-context/requirements/ia/`.

## Screen inventory — `screen-inventory.md`

One entry per screen or view. This is the junction that records which stories each screen serves;
`graph-compile` reads `Stories served` as the `serves` edge, and Design's specs resolve the
story-to-screen mapping from it.

```markdown
### SCR-004 — <Screen Name>
SCR-004 [[SCR-004]]
**Route / path:** /example/path   (omit for overlays and views that share a parent route)
**Type:** full screen | view | modal | drawer
**Purpose:** one sentence on why this screen exists.
**Primary personas:** <Persona> [[PER-NNN]], <Persona>
**Stories served:** DS-017, DS-021   [[DS-017]] [[DS-021]]
**Entry points:** <how users get here — e.g. "Global nav › Reports", "Action on SCR-002">
**Role restrictions:** <role names> — or "All roles"
```

| Type | Definition | Use when |
|---|---|---|
| Full screen | Owns its own route; appears in navigation | The destination warrants a dedicated URL and back-navigation |
| View | A distinct state within a screen (tab, sidebar panel); shares the parent route | Content is too coupled for a separate URL |
| Modal | Blocks the underlying screen; requires explicit dismiss | Confirmations, focused tasks, forms not worth a full page |
| Drawer | Slides in from an edge; the screen beneath stays partly visible | Detail expansion, secondary panels, filter panes |

When in doubt, use the Back-button test: if the user would expect Back to return to the previous
screen, it is a full screen; if Back would feel wrong, it is a view or an overlay.

**Content hierarchy** goes under each screen entry: **primary** content (immediately visible),
**secondary** (on scroll or interaction), **tertiary** (on demand), plus the available actions and
who can perform each. Never flatten everything to primary.

**`figma-readiness` is shared-write.** Each row also carries `figma-readiness`
(`not-started` → `placeholder` → `partial` → `ready`) and a Figma frame pointer. Design's
`design-canvas` readiness handshake sets them; the rest of the row is yours. `/spec-now` gates a
release slice on `ready`. Keep no separate Figma-realisation table.

## Sitemap — `sitemap.md`

The tree of full screens and their routes, with views and overlays nested under their parent. Design
turns it into the Figma page list. A taxonomy (content types, categories, label conventions) goes
here as a section, or in its own note, when the content variety warrants one.

## Navigation model — `navigation-model.md`

```markdown
### Global navigation
| Label | Icon (if any) | Route | Roles visible to | Order |

### Local navigation
| Label | Type (tab / sidebar / breadcrumb) | Parent screen (SCR-NNN) | Roles visible to |

### Entry points
| Entry point | Context provided | Landing screen | What the user expects |
```

"Roles visible to" is derived from `rbac.md`; the role matrix itself never lives here.

## RBAC matrix — `rbac.md`

The source of truth for role permissions.

```markdown
| Role | Feature / Capability | Access (read / write / admin / none) | Screen IDs (SCR-NNN) | Notes |
```

## Data dictionary — `data-dictionary.md`

Every field that appears on any screen, normalised into one catalog of data at rest. The
source-screen back-references find every screen that surfaces a field.

```markdown
| Field ID | Field name | Type | Validation | Format | Source screens (SCR-NNN) | Notes |
```

## Notification catalog — `notifications.md`

A notification is a messaging artefact: text, channel, recipient, trigger. Its message text is
canonical here; the trigger logic lives in Design's interaction specs. Stories cite it as
`[NOTIF-NNN]`.

```markdown
### NOTIF-012 — <short name>
NOTIF-012 [[NOTIF-012]] · triggered by BR-14 [[BR-14]]
| Channel | Recipient role | Copy template | Trigger event | Variables | Notes |
| in-app / email / push / SMS | … | … | … | … | … |
```

## Integration register — `integration-register.md`

Every boundary the front end depends on, one entry per dependency.

```markdown
### INT-01 [[INT-01]] — <agnostic name>  ·  kind: platform | rpc | external
- **What it is (agnostic):** <the dependency in agnostic wording>
- **Direction / trigger:** <client → service, when>
- **Data across the boundary:** <in / out>
- **Contract & failure modes:** <invariants>; raises → [EXC-NN] [[EXC-NN]]
- **Fallback:** <degraded path>
- **Binds to:** `architecture/<concern>.md` §INT-NN (<concrete provider — Design owns this line>)
- **Depended on by:** DS-NNN [[DS-NNN]]
```

`platform` is a managed service (auth, realtime, storage); `rpc` is an atomic server-side function
the client calls; `external` is a true third party (email, push). The `Binds to` target is usually
`architecture/stack.md`, or `architecture/runtime.md` for a mutating operation's contract.

## Data flows — `data-flows.md`

Data in motion, the companion to the data dictionary's data at rest. Two parts:

- **Lifecycles (`DF-NN`):** how a key datum is born, mutates, propagates and dies. Each cites the
  fields it touches (`FLD-NNN`), its governing `[BR-NN]`, any `[INT-NN]` that moves it, and the
  stories that read or mutate it. A Mermaid flow helps where a lifecycle branches.
- **CRUD × role matrix:** who may create, read, update or delete each entity, using the roles from
  `rbac.md`, each cell `C`, `R`, `U`, `D` or `—`. It surfaces invariants that exist nowhere else as a
  checkable statement, such as "no human role may update a ledger row".

A story reaches a data-flow through the entity it touches (`DS → entity → DF`), as a `moves-data`
edge, never an acceptance criterion. That keeps the story agnostic while letting a sprint snapshot
pull the data a slice moves.
