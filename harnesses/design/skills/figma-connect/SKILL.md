---
name: figma-connect
description: >
  Manages the figma-console plugin MCP connection. Use at the start of every Figma work session
  to confirm the connection is live, and whenever it is stuck, stale, unresponsive, or needs a
  reset. Triggers on: "figma not responding", "connection stuck", "plugin not connecting",
  "restart figma", "figma MCP issue", "reconnect figma", "kill channels", "figma session", or
  whenever any figma_ tool call fails or returns an unexpected error. Also use proactively before
  any design work to confirm which file is active and the connection is healthy. First sub-skill
  of both the design-foundation-library and design-screen-compose umbrellas — always invoked first.
---

# figma-console MCP — Connection Management

> ⚠️ This skill covers the figma-console plugin MCP only.
> It uses tools from the `figma-console` MCP server and connects via WebSocket on ports
> 9223–9232. That is the write-capable Plugin API path the whole Figma pipeline depends on.
> It is NOT the official Figma Dev Mode MCP. That one is REST-based, does read-only cloud
> extraction, and its tools come from an MCP server named `Figma` or `figma-developer-mcp`.
> If you see tools from an MCP server named `Figma` but none from `figma-console`, you are
> on the wrong MCP. Go to Step 0.

---

## Step 0 — Pre-flight: verify the MCP server is configured (ALWAYS run first)

Before calling any tool, check whether the figma-console MCP tool `figma_get_status` is available in the
tool list.

If tools from the `figma-console` MCP server are NOT available, the server did not start for
this session. The harness wires it already: the Design and Develop adapters
(`adapters/claude/mcp.json`, `adapters/codex/config.toml`) launch
`scripts/mcp/figma-console-mcp`, which runs a pinned `figma-console-mcp` release through `npx`.
Do not install it globally or add it to the host config by hand. Check, in order:

1. **Active role.** Run `scripts/harness status`. The role must be `design` or `develop`, and
   the root `.mcp.json` must list `figma-console`. If not, the human runs
   `scripts/harness use design` and starts a new session.
2. **Server approval.** Claude Code asks once before starting servers from a project
   `.mcp.json`. Ask the human to run `/mcp` and approve `figma-console` if it shows as pending
   or failed.
3. **Launcher.** The launcher needs Node (`npx`). If `/mcp` shows the server failing, ask the
   human to run `scripts/mcp/figma-console-mcp` in a terminal and report the error.
4. **Restart.** MCP servers load at session start, so after any fix the human starts a new
   session. Then confirm the `figma-console` MCP tools appear before proceeding.

If tools from the `figma-console` MCP server ARE available, proceed to Step 1.

---

## Step 1 — Check status

Call `figma_get_status`. If it returns a healthy connection and lists an active file, confirm the
file name with the user and proceed to Step 4.

> The server may run on port 9224, or higher, if 9223 is taken by another instance. This is
> normal: the plugin scans all ports and connects automatically.

---

## Step 2 — Soft refresh (try first if Step 1 is unhealthy)

1. `figma_clear_console` — flush stale logs.
2. `figma_reload_plugin` — reload the figma-console plugin.
3. `figma_reconnect` — re-establish the MCP channel.
4. `figma_get_status` again — if healthy, proceed to Step 4.

---

## Step 3 — Hard reset (if soft refresh failed)

Guide the user through this sequence in the order given. The order matters.

1. In Figma: close the figma-console plugin panel (Plugins menu → close).
2. Here: `figma_reconnect` to reset the MCP side.
3. In Figma: reopen the plugin (Plugins → figma-console → Open).
4. Here: `figma_get_status` to verify.
5. Here: `figma_list_open_files` to confirm available files.

If still failing after the hard reset, ask the user to:
- quit and relaunch Figma entirely;
- confirm the figma-console plugin is installed and enabled (not just the official Figma Dev Mode plugin);
- check that `figma-console-mcp` appears in the MCP host config (see Step 0).

---

## Step 4 — Confirm active file

Once connected, always do three things:

- Confirm which file is currently active, using `figma_list_open_files`.
- Ask the user to click into the correct file if multiple are open.
- Note the file name, and use it to set session context.

---

## Key rules

- Never start design work until the connection is confirmed healthy.
- If a tool call fails mid-session, run Step 2 before assuming it's a design error.
- Document which file was active at session start in your response to the user.
- If the user says "Figma MCP" without specifying which, always clarify. There are two
  distinct systems, the figma-console plugin and the official Dev Mode, and conflating them
  wastes significant diagnostic time.
