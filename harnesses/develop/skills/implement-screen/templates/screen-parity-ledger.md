<!-- artifact: product-codebase/src/screens/parity-ledger.md | mode: implement-screen | updated: <DATE> -->

# Screen ↔ Figma frame parity ledger (advisory)

Append-only, code-side evidence that each shipped screen was diffed against its approved Figma frame.
**Advisory:** drift is reported here and resolved consciously (fixed in code, or the frame flagged to
Design) — never silently shipped. Rows are appended by `scripts/parity-diff --ledger`, which embeds
the measured `px-diff N%` (threshold + ignored chrome bands) in the notes; the Verdict is the
human/agent reading of the diff image, never the number alone. The screenshots + diff image live in
the screen's PR; this ledger is the greppable index. One row per screen per check (a re-check after
a frame revision adds a new row).

| Screen (SCR) | Figma frame (name · node-id) | Checked | Verdict | Drift notes | Spec |
|---|---|---|---|---|---|
| SCR-001 Welcome | Onboard · Welcome · 4:3391 | <DATE> | match / drift | e.g. body font mono vs TASA Explorer (→ design-component-library token re-sync) | SPEC-onb-1 |

<!--
Verdict:
  match  — running screen reproduces the frame (typography, colour, spacing, variants, layout, icons, states)
  drift  — one or more differences; each named in Drift notes with its resolution route
Resolution routes for drift:
  token mismatch (font/colour/size)     → design-component-library re-sync from live Figma (ch.18) — NOT a per-screen patch
  missing/wrong component               → design-component-library grows/fixes the atom/molecule first, then recompose
  frame itself wrong                    → switch to the Design harness, amend the spec/frame (asymmetry rule)
  layout/composition error in this code → fix here, re-diff, update the row
-->
