#!/usr/bin/env node
// @joelling/create-agentic-workspace — the upstream-linked flavour.
// Same initializer, with clone + upstream-remote mode as the default:
// the scaffold keeps joelling/agentic-workspace as an `upstream` remote so
// framework updates are one `git fetch upstream && git merge upstream/main` away.
if (!process.argv.includes("--degit")) {
  process.argv.splice(2, 0, "--upstream");
}
await import("create-agentic-workspace/bin/create-agentic-workspace.js");
