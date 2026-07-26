<!-- artifact: SCR-001_composition-log | mode: design-screen-compose | updated: 2026-06-02 | evidence: screen-inventory@v1 -->

# SCR-001 — composition log

Regression fixture for the home-guard: this file is *named after* SCR-001 [[SCR-001]] but lives
outside that entity's declared home (`requirements/ia/screen-inventory.md`). It is **evidence about**
the screen, not the screen's definition site, so it must compile to a `document` node and must not
claim SCR-001's `path` — otherwise it shadows the register and defeats the own-entity exemption there.
