<!-- artifact: screen-inventory | mode: design-ia | updated: 2026-06-02 | evidence: story-map@v1 -->

# Screen inventory

### SCR-001 — Sign-in

**Stories served:** DS-001 [[DS-001]], DS-002 [[DS-002]]

figma-readiness: ready

## Notes

A bare in-register mention of SCR-001 must stay silent: this file is that entity's home, so the
block is in-file and there is no cross-file edge to make traversable. If a file elsewhere that is
merely named `SCR-001_*.md` is allowed to claim the path, this line wrongly raises
`fk-without-wikilink` — at error severity, because `requirements/` is a strict dir.
