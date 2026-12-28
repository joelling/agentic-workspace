#!/bin/sh
# scope-guard.sh — codex PreToolUse hook enforcing the active role's write-scope.
#
# Codex has no per-path Write/Edit permission globs (Claude Code enforces the
# same scopes natively via adapters/claude/settings.json), so this hook reads
# the canonical manifest harnesses/<role>/scopes and blocks file-mutating tool
# calls that fall outside it.
#
# Scope semantics (matching the manifest header):
#   exact-path allow > deny > ask > glob allow > default deny
# This hook can only block or pass, so it passes an `ask` path with a reminder to
# get approval. The git layer then holds the commit to scripts/cross-role.
# The default-deny applies inside the governed content planes
# (product-context/, product-codebase/); paths outside them fall through to
# the agent's own sandbox + approval policy, mirroring Claude Code's
# ask-on-unlisted behaviour.
#
# Contract: a violation prints the reason to stderr and exits 2 (block);
# anything else exits 0 (allow / no opinion).
set -eu

root="${CLAUDE_PROJECT_DIR:-${CODEX_PROJECT_DIR:-$(pwd)}}"

role="unknown"
if [ -f "$root/.harness" ]; then
  read -r role _agent < "$root/.harness" || true
  role="${role:-unknown}"
fi
scopes="$root/harnesses/$role/scopes"
[ -f "$scopes" ] || exit 0   # no manifest for this role — nothing to enforce

payload="$(cat)"
command -v jq >/dev/null 2>&1 || exit 0

tool="$(printf '%s' "$payload" | jq -r '.tool_name // .tool // ""' 2>/dev/null || printf '')"

# Collect candidate write-target paths (newline-separated), tolerant of both
# agents' payload shapes. apply_patch carries its targets inside the patch text.
paths="$(printf '%s' "$payload" | jq -r '
  (.tool_input // .arguments // {}) as $in |
  [$in.file_path?, $in.path?, $in.notebook_path?, $in.filePath?] | map(select(. != null and . != "")) | .[]
' 2>/dev/null || true)"

case "$tool" in
  Write|Edit|MultiEdit|NotebookEdit|write_file|create_file|edit|edit_file|str_replace|str_replace_editor)
    ;;
  apply_patch|patch)
    patch_paths="$(printf '%s' "$payload" | jq -r '
      (.tool_input // .arguments // {}) | (.patchText // .patch // .input // "")
    ' 2>/dev/null | sed -nE 's/^\*\*\* (Add File|Update File|Delete File|Move to): //p' || true)"
    paths="$(printf '%s\n%s' "$paths" "$patch_paths")"
    ;;
  *)
    exit 0   # not a file-mutating tool — no opinion (shell writes: see note below)
    ;;
esac
# Shell-command writes (redirects, tee, mv into a denied prefix) are not fully
# parseable here; they surface via the agent's approval policy and the audit
# log. Documented as a residual gap in ARCHITECTURE.md.

[ -n "$paths" ] || exit 0

# Matching lives in the shared lib (also used by the git-layer pre-commit hook)
# so both enforcement layers carry ONE semantics. Missing lib fails open, like
# the missing-jq / missing-manifest cases above — doctor asserts its presence.
lib="$root/harnesses/base/hooks/scope-lib.sh"
[ -f "$lib" ] || exit 0
# shellcheck source=scope-lib.sh
. "$lib"
scope_reason=""

check_path() {
  p="$(scope_normalize "$1" "$root")"
  scope_check "$p" "$scopes" && return 0
  cp_rc=$?
  if [ "$cp_rc" -eq 3 ]; then
    echo "scope-guard: '$p' belongs to another role. Have the human approve this change, then commit it with scripts/cross-role commit" >&2
    return 0
  fi
  if [ "$cp_rc" -eq 1 ]; then
    echo "scope-guard: '$p' is outside the $role role's write-scope ($scope_reason in harnesses/$role/scopes)" >&2
  else
    echo "scope-guard: '$p' is not in the $role role's write-scope (harnesses/$role/scopes) — no role owns it; leave it to a human" >&2
  fi
  return 2
}

rc=0
old_ifs="$IFS"
IFS='
'
for path in $paths; do
  IFS="$old_ifs"
  check_path "$path" || rc=2
  IFS='
'
done
IFS="$old_ifs"
exit "$rc"
