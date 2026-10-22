# Phase A — bootstrap the code library (runs once)

Runs after the Design harness publishes the Figma Foundation file, and only once a spec sanctions
the stack and the first slice. Learn what Figma publishes from
`[[product-context/design/foundation-library/inventory.md]]`.

1. **Confirm the stack.** Take the framework and platform targets from the driving spec and record
   them in the manifest's `Tech stack` block. Style Dictionary is the token transformer in every
   project. If the spec does not fix the stack, flag the gap and stop.
2. **Scaffold the library.** Create `product-codebase/src/design-system/` with `tokens/` and
   `components/`, the manifest from `templates/library-code-manifest.md`, and
   `figma-mapping.json` from `templates/figma-mapping.json`. Stamp provenance.
3. **Initialise Style Dictionary.** Write `tokens/config.json` with the platform targets. The
   token source is the live Figma variables, pulled through the figma-console MCP at build time.
4. **First token build.** Pull the variables into `tokens/source/`, build into `tokens/build/`,
   and emit the parity report: per variable, the built value beside the live Figma value, font
   families included. Record mismatches in the manifest's *Token build status* and the PR.
5. **Scaffold component skeletons.** For each seed component in the published Figma library,
   generate a skeleton in `components/` with matching variants and props, styled with the built
   token variables. Add nothing the spec does not sanction.
6. **Export seed assets.** Export each published illustration or custom graphic from the Icons &
   Illustrations file into `assets/` as optimised SVG, using the figma-console export with
   `format: SVG` on the node. Stamp provenance. Export icons only if the project does not use an
   icon library.
7. **Write `figma-mapping.json`**, mapping each seed Figma node ID to its code path, for components
   and assets.
8. **Write Code Connect files** only if the Figma plan supports Code Connect: one
   `code-connect/<Component>.figma.tsx` per component, through the Code Connect CLI.
9. **Record upstream.** Write `_upstream.md` with the Figma library version you mirrored.

Done when the token build, the parity report, the skeletons, the assets and the mapping exist, and
the manifest records the stack and the build status. Storybook is optional; scaffold it only if the
project uses it.
