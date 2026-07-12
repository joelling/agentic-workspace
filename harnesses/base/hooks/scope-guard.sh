#!/bin/sh
# scope-guard.sh — codex PreToolUse hook enforcing the active role's write-scope.
#
# Codex has no per-path Write/Edit permission globs (Claude Code enforces the
# same scopes natively via adapters/claude/settings.json), so this hook reads
# the canonical manifest harnesses/<role>/scopes and blocks file-mutating tool
# calls that fall outside it.
#
# Scope semantics (matching the manifest header):
#   exact-path allow > deny > glob allow > default deny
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
    ' 2>/dev/null | sed -n 's/^\*\*\* \(Add\|Update\|Delete\) File: //p' || true)"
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

# normalize <path> — strip the workspace-root prefix and leading ./
normalize() {
  p="$1"
  case "$p" in
    "$root"/*) p="${p#"$root"/}" ;;
  esac
  while [ "${p#./}" != "$p" ]; do p="${p#./}"; done
  printf '%s' "$p"
}

check_path() {
  p="$(normalize "$1")"
  [ -n "$p" ] || return 0

  # 1. exact-path allow
  while read -r kind pattern; do
    case "$kind" in allow) ;; *) continue ;; esac
    case "$pattern" in *\**) continue ;; esac
    [ "$p" = "$pattern" ] && return 0
  done < "$scopes"

  # 2. deny
  while read -r kind pattern; do
    case "$kind" in deny) ;; *) continue ;; esac
    # shellcheck disable=SC2254
    case "$p" in $pattern)
      echo "scope-guard: '$p' is outside the $role role's write-scope (deny: $pattern in harnesses/$role/scopes)" >&2
      return 2 ;;
    esac
  done < "$scopes"

  # 3. glob allow
  while read -r kind pattern; do
    case "$kind" in allow) ;; *) continue ;; esac
    # shellcheck disable=SC2254
    case "$p" in $pattern) return 0 ;; esac
  done < "$scopes"

  # 4. default deny inside the governed content planes
  case "$p" in
    product-context/*|product-codebase/*)
      echo "scope-guard: '$p' is not in the $role role's write-scope (harnesses/$role/scopes) — switch roles rather than widening scope" >&2
      return 2
      ;;
  esac
  return 0
}

# The manifests use ** which POSIX case treats as * (matches across /) — the
# intended semantics. Comment lines and blanks are skipped by the kind filter.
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
