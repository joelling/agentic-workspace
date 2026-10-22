# Interaction Design

> **Design role** | Skill: [`design-interaction`](../skills/design-interaction/SKILL.md) | Write-scope: `product-context/design/interaction/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps every Design mode shares live in the role
brain, [`CLAUDE.md`](../CLAUDE.md), which every Design session loads.

## Why this matters

Interaction design defines **how the product responds to user actions**. Without it, screens are
static pictures: nobody has decided what happens while data loads, when a form has errors, when the
person lacks permission, or when the network fails. Those states are where most usability problems
hide.

## The mental model

Treat every screen as a state machine. At any moment it is in one state; user actions and system
events move it to another. The work is to enumerate every state, define every transition and specify
the feedback. The discipline that holds it together is **given/when/then**: given a precondition,
when the person does something, then the system responds. It removes ambiguity, and it is what makes
a behaviour testable.

## Why patterns set a minimum state set

Most screens fall into a handful of interaction patterns (browse, form, dashboard, wizard, detail,
review). Each pattern has states that are easy to forget, such as filtered-with-no-results or a
stale dashboard. Starting from the pattern's minimum means those states are designed rather than
discovered in production.

## Why notifications are cited, never copied

The notification catalogue in `requirements/ia/notifications.md` is Definition's. A copied message
drifts the moment Definition changes it; a cited `NOTIF-NNN` cannot.

## Feeds into

- **[Content](09-content.md)**: error messages and empty states need words
- **[Accessibility](10-accessibility.md)**: every interaction needs a keyboard equivalent
- **[Canvas → Spec](13-canvas.md)**: states and behavioural specs are core spec sections
- **Figma components**: each state becomes a variant
