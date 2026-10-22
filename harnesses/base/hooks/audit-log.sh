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
#
# The log is private (mode 600) and holds no secrets: known token shapes, auth
# headers and *_TOKEN= style assignments are replaced with [REDACTED] before
# anything is written, and long strings (file bodies from Write/Edit) are cut to
# a short prefix plus their length.
set -eu
umask 077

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

# redact — mask credentials in the text on stdin. Runs over the raw payload,
# before any truncation, so a cut can never leave half a token behind.
redact() {
  sed -E \
    -e 's#(gh[pousr]_|github_pat_|figd_|npm_|glpat-|xox[abprs]-)[A-Za-z0-9_-]{8,}#\1[REDACTED]#g' \
    -e 's#(^|[^A-Za-z0-9_-])(sk-([a-z]+-)?)[A-Za-z0-9_-]{20,}#\1\2[REDACTED]#g' \
    -e 's#AKIA[0-9A-Z]{16}#AKIA[REDACTED]#g' \
    -e 's#([Bb]earer +)[A-Za-z0-9._~+/=-]{8,}#\1[REDACTED]#g' \
    -e 's#([Aa]uthorization: *([Bb]asic|[Tt]oken) +)[A-Za-z0-9._~+/=-]{8,}#\1[REDACTED]#g' \
    -e 's#([A-Za-z0-9_]*([Tt][Oo][Kk][Ee][Nn]|[Ss][Ee][Cc][Rr][Ee][Tt]|[Pp][Aa][Ss][Ss][Ww][Oo]?[Rr][Dd]|[Aa][Pp][Ii]_?[Kk][Ee][Yy]|[Pp][Rr][Ii][Vv][Aa][Tt][Ee]_[Kk][Ee][Yy])[A-Za-z0-9_]*)=[^ "\\]+#\1=[REDACTED]#g'
}

payload="$(cat | redact)"
if command -v jq >/dev/null 2>&1; then
  tool="$(printf '%s' "$payload" | jq -r '.tool_name // .tool // "?"' 2>/dev/null || printf '?')"
  detail="$(printf '%s' "$payload" | jq -c '
    def trunc:
      if type == "string" and length > 300 then .[0:120] + "...[+\(length - 120) chars]"
      elif type == "object" then map_values(trunc)
      elif type == "array" then map(trunc)
      else . end;
    (.tool_input // .arguments // {}) | trunc
  ' 2>/dev/null || printf '{}')"
else
  tool="?"
  detail="$(printf '%s' "$payload" | tr '\n' ' ' | cut -c1-400)"
fi

printf '%s\trole=%s\tagent=%s\ttool=%s\t%s\n' "$ts" "$role" "$agent" "$tool" "$detail" >> "$log_file"
# Logs created before this hook set umask 077 were world-readable; tighten them.
chmod 600 "$log_file" 2>/dev/null || :
exit 0
