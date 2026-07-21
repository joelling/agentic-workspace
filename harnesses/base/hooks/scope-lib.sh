# shellcheck shell=sh
# shellcheck disable=SC2034  # scope_reason is the out-param read by sourcing callers
#
# scope-lib.sh — the ONE write-scope matcher, shared by every enforcement layer.
#
# Sourced (never executed) by:
#   scope-guard.sh      agent-tool layer (codex PreToolUse hook)
#   git-scope-guard.sh  git layer (content-repo pre-commit hook)
#
# One matcher = one semantics: a path allowed at commit time is the same path
# allowed at tool time (the scope twin of the "only graph-compile parses the
# corpus" rule). Manifest format and precedence are documented in each
# harnesses/<role>/scopes header:
#
#   exact-path allow > deny > glob allow > default deny within the content planes
#
# The manifests use ** which POSIX case treats as * (matches across /) — the
# intended semantics. Comment lines and blanks are skipped by the kind filter.

# scope_normalize <path> <root> — print <path> relative to <root>, ./-stripped.
scope_normalize() {
  sn_p="$1"
  case "$sn_p" in
    "$2"/*) sn_p="${sn_p#"$2"/}" ;;
  esac
  while [ "${sn_p#./}" != "$sn_p" ]; do sn_p="${sn_p#./}"; done
  printf '%s' "$sn_p"
}

# scope_check <workspace-relative-path> <scopes-file> — match the path against
# the manifest. Returns 0 allow / no opinion; 1 denied by an explicit deny rule;
# 2 default-denied (inside a governed content plane with no allow). Sets
# scope_reason to "deny: <pattern>" or "default-deny" for callers' messages.
scope_check() {
  sc_p="$1"
  sc_scopes="$2"
  scope_reason=""
  [ -n "$sc_p" ] || return 0
  [ -f "$sc_scopes" ] || return 0

  # 1. exact-path allow
  while read -r kind pattern; do
    case "$kind" in allow) ;; *) continue ;; esac
    case "$pattern" in *\**) continue ;; esac
    [ "$sc_p" = "$pattern" ] && return 0
  done < "$sc_scopes"

  # 2. deny
  while read -r kind pattern; do
    case "$kind" in deny) ;; *) continue ;; esac
    # shellcheck disable=SC2254
    case "$sc_p" in $pattern) scope_reason="deny: $pattern"; return 1 ;; esac
  done < "$sc_scopes"

  # 3. glob allow
  while read -r kind pattern; do
    case "$kind" in allow) ;; *) continue ;; esac
    # shellcheck disable=SC2254
    case "$sc_p" in $pattern) return 0 ;; esac
  done < "$sc_scopes"

  # 4. default deny inside the governed content planes
  case "$sc_p" in
    product-context/*|product-codebase/*) scope_reason="default-deny"; return 2 ;;
  esac
  return 0
}
