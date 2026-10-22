# Phase B — sync a Figma library change into code

Runs whenever the Figma library changes: Design publishes, revises or deprecates a component,
revises a token or a graphic, migrates the library (Design migrates Figma first, then you rebuild),
or someone reports drift. It is a read-only plan that a human approves, then a scoped execute.

## Plan (read-only)

1. **Diff Figma against code.**
   - Tokens: current Figma variable values against the `tokens/build/` output.
   - Components: published Figma components against the code inventory: missing, revised,
     deprecated.
   - Assets: exported SVGs against the current Figma illustrations and graphics.
   - Mappings: Figma node IDs with no `figma-mapping.json` entry, and entries whose node no longer
     exists.
2. **Write the delta report:** tokens to rebuild; components to add, update or deprecate; assets to
   export, re-export or deprecate; mappings to add, refresh or remove.
3. **Get approval** for the delta before changing anything. For a token-value mismatch the answer
   is always "rebuild from Figma"; confirm Figma is authoritative.

## Execute (only the approved delta)

1. **Rebuild tokens:** pull the variables into `tokens/source/`, build into `tokens/build/`, emit the
   parity report, re-stamp provenance.
2. **Update components:** a new Figma component gets a skeleton bound to tokens; a revised one gets
   its variants and props matched to Figma; a deprecated one is marked deprecated, not deleted.
3. **Update assets:** re-export a changed SVG (never hand-patch one), export and map a new one,
   mark a deprecated one.
4. **Refresh `figma-mapping.json`.** Remove an orphan only after the delta flagged it.
5. **Refresh Code Connect** for changed components, if it is available.
6. **Bump the manifest** with a version and change summary, and update `_upstream.md`.

## Drift types

| Drift | How you see it | Fix |
|---|---|---|
| Token value | The parity report shows a built value ≠ the live Figma value, fonts included | Rebuild from Figma |
| Component variants | The Figma variant set ≠ the code variant set | Change the code to match Figma, never the reverse |
| Asset | An exported SVG ≠ the current Figma graphic, or a mapped asset whose node is gone | Re-export from Figma; mark orphans |
| Mapping | A Figma node with no mapping, or a mapping with no live node | Add the mapping; flag orphans for removal |
