<!-- artifact: specs/architecture/quality.md | mode: design-architecture | updated: <DATE> | evidence: requirements/PRD.md; the other architecture concern files -->

# Quality — Architecture (v0.1)

> **Answers: *how do we know it's good enough?*** The **NFR realisation matrix**: each quality
> requirement, where it is *stated* (its upstream SSOT), and where the architecture *meets* it.
>
> **This file points; it never restates.** A row is a pointer pair. The moment a row grows prose,
> that prose belongs in the concern file that owns it — this matrix is how you find it, not where it
> lives. Rows for qualities the architecture does *not* own (accessibility, content) still belong
> here, pointing at their real owner, so the matrix stays a complete map.

| Quality requirement | Stated in | Realised by |
|---|---|---|
| <e.g. concurrency correctness> | `PRD.md` §N; `BR-NN` | [`runtime.md`](runtime.md) contracts |
| <e.g. privacy / data minimisation> | `PRD.md` §N | [`security.md`](security.md) posture |
| <e.g. offline resilience> | [[INT-NN]] | [`runtime.md`](runtime.md) §4 |
| <e.g. cost ceiling> | `PRD.md` §N | [`operations.md`](operations.md) §3; decision trail `ADR-<n>` |
| <e.g. durability> | `PRD.md` §N | [`operations.md`](operations.md) §1 |
| <e.g. accessibility floor> | harness non-negotiable | *not an architecture concern* — `design/accessibility/` |
