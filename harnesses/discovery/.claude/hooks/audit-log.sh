#!/bin/sh
# audit-log.sh — base-harness audit hook (inherited by every role).
#
# Appends one line per agent tool-use to an append-only trail:
#   <iso-timestamp>  role=<active-role>  tool=<tool>  <compact tool input>
#
# Registered in base settings.json under PostToolUse so no role can opt out.
# The hook payload (JSON) arrives on stdin. The log lives at the workspace root
# under .audit/ (git-ignored) so it is never committed.
set -eu

root="${CLAUDE_PROJECT_DIR:-$(pwd)}"
log_dir="$root/.audit"
log_file="$log_dir/agent-actions.log"
mkdir -p "$log_dir"

ts="$(date -u +%Y-%m-%dT%H:%M:%SZ)"

role="unknown"
if [ -f "$root/.harness" ]; then
  role="$(tr -d '[:space:]' < "$root/.harness")"
fi

payload="$(cat)"
if command -v jq >/dev/null 2>&1; then
  tool="$(printf '%s' "$payload" | jq -r '.tool_name // "?"' 2>/dev/null || printf '?')"
  detail="$(printf '%s' "$payload" | jq -c '.tool_input // {}' 2>/dev/null || printf '{}')"
else
  tool="?"
  detail="$(printf '%s' "$payload" | tr '\n' ' ' | cut -c1-400)"
fi

printf '%s\trole=%s\ttool=%s\t%s\n' "$ts" "$role" "$tool" "$detail" >> "$log_file"
exit 0
