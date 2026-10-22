# Prototype

> **Design role** | Skill: [`design-prototype`](../skills/design-prototype/SKILL.md) | Write-scope: `product-context/design/prototype/`

This chapter explains why the mode exists and how it connects to the others. The steps, rules and
formats the agent follows live in the skill, and the steps every Design mode shares live in the role
brain, [`CLAUDE.md`](../CLAUDE.md), which every Design session loads.

## Why this matters

Figma screens show what a design looks like. A coded prototype shows what it *feels* like:
transitions, responsive behaviour, real data flow, keyboard navigation and screen-reader
announcements can only be judged in something that runs. The prototype closes the gap between static
screens and user testing.

## Why code lives here at all

The house rules keep code in `product-codebase` and out of `product-context`. The prototype is the
one exception: it is throwaway code that proves the experience, never imported by the product and
never the production build. That is why the skill confirms the stack and scope with the designer
before writing any code, why the prototype's dependencies and build output are git-ignored, and why
the workspace's scripts skip `node_modules` when they read `product-context`.

## The mental model

You are turning a visual blueprint into something people can use, break and react to, without
building production infrastructure. The **spec** says what each screen contains and why, **Figma**
shows how it looks, and the **story map** says the order people move through it.

## Position in the Develop loop

```
Spec ◄──sync──► Figma Screens ◄──sync──► Prototype
   ▲                                         │
   └────────────────── sync ──────────────────┘
```

The spec owns intent, Figma owns visual execution, and the prototype owns interaction fidelity. The
loop is asymmetric: small changes sync automatically, but a structural change always goes through
the designer and lands in the spec first, because the spec is the contract and the others are
evidence. The prototype's sync check is the one place drift between the three is detected and
logged.

## Feeds into

- **`design-validation`**: the prototype is a test subject for review and usability testing
- **The spec**: discoveries flow back as proposed edits
- **Figma screens**: approved improvements propagate back
- **Develop's `design-component-library`**: when the code library exists the prototype consumes it;
  when it does not, that gap is handed to Develop
