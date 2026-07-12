#!/bin/sh
# audit-log.sh — base-harness audit hook (inherited by every role).
#
# Appends one line per agent tool-use to an append-only trail:
#   <iso-timestamp>  role=<active-role>  agent=<active-agent>  tool=<tool>  <compact tool input>
#
# Registered under PostToolUse for both agent adapters so no role can opt out.
# The hook payload (JSON) arrives on stdin. Field names differ slightly between
# agents, so extraction is tolerant (.tool_name // .tool, .tool_input // .arguments).
# The log lives at the workspace root under .audit/ (git-ignored).
set -eu

root="${CLAUDE_PROJECT_DIR:-${CODEX_PROJECT_DIR:-$(pwd)}}"
log_dir="$root/.audit"
log_file="$log_dir/agent-actions.log"
mkdir -p "$log_dir"

ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

role="unknown"
agent="claude"
if [ -f "$root/.harness" ]; then
  # .harness is "<role> <agent>"; legacy one-field files read as agent=claude.
  read -r role agent < "$root/.harness" || true
  role="${role:-unknown}"
  agent="${agent:-claude}"
fi

payload="$(cat)"
if command -v jq >/dev/null 2>&1; then
  tool="$(printf '%s' "$payload" | jq -r '.tool_name // .tool // "?"' 2>/dev/null || printf '?')"
  detail="$(printf '%s' "$payload" | jq -c '.tool_input // .arguments // {}' 2>/dev/null || printf '{}')"
else
  tool="?"
  detail="$(printf '%s' "$payload" | tr '\n' ' ' | cut -c1-400)"
fi

printf '%s\trole=%s\tagent=%s\ttool=%s\t%s\n' "$ts" "$role" "$agent" "$tool" "$detail" >> "$log_file"
exit 0
