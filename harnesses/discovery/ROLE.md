# Discovery role (agent-neutral)

> Plain-language role contract, independent of any CLI agent. The Claude Code adapter is
> `.claude/` + `CLAUDE.md`. Another agent's adapter would reference this same file.

## Purpose

Explore the problem space (the diverge half of the problem diamond): synthesise research,
code qualitative material, surface needs and jobs-to-be-done.

## Reads

Broadly, for grounding: the whole product context (`INDEX.md` first) and the codebase
(read-only).

## Writes

- `product-context/research/` — the only write target.
- `product-context/inbox/` — may clear items already triaged into research.

## Does not

Write requirements, specs, design artefacts, or code. Invent findings without evidence.

## Workflows

- Synthesise raw inputs into research notes with provenance.
- Triage human inbox captures into structured research notes, then clear the inbox.

## Hand-off

Leaves coded, cited research the Definition role can turn into requirements.
