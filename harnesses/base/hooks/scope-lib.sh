# shellcheck shell=sh
# shellcheck disable=SC2034  # scope_reason is the out-param read by sourcing callers
#
# scope-lib.sh — the ONE write-scope matcher, shared by every enforcement layer.
#
# Sourced (never executed) by:
#   scope-guard.sh      agent-tool layer (codex PreToolUse hook)
#   git-scope-guard.sh  git layer (content-repo pre-commit hook)
#   scripts/cross-role  the approved route for a path marked ask
#
# One matcher = one semantics: a path allowed at commit time is the same path
# allowed at tool time (the scope twin of the "only graph-compile parses the
# corpus" rule). Manifest format and precedence are documented in each
# harnesses/<role>/scopes header:
#
#   exact-path allow > deny > ask > glob allow > default deny within the content planes
#
# The manifests use ** which POSIX case treats as * (matches across /) — the
# intended semantics. Comment lines and blanks are skipped by the kind filter.

# scope_lexical <path> — collapse //, . and .. segments without touching the
# filesystem (the target may not exist yet). A leading / is kept; a .. that
# climbs above a relative path's start is kept as-is.
scope_lexical() {
  sl_in="$1"
  sl_abs=""
  case "$sl_in" in /*) sl_abs="/" ;; esac
  sl_out=""
  sl_old_ifs="$IFS"
  IFS=/
  set -f
  # shellcheck disable=SC2086  # deliberate split on /
  set -- $sl_in
  set +f
  IFS="$sl_old_ifs"
  for sl_seg in "$@"; do
    case "$sl_seg" in
      ""|.) ;;
      ..)
        case "$sl_out" in
          ""|..|*/..) sl_out="${sl_out:+$sl_out/}.." ;;
          */*) sl_out="${sl_out%/*}" ;;
          *) sl_out="" ;;
        esac
        ;;
      *) sl_out="${sl_out:+$sl_out/}$sl_seg" ;;
    esac
  done
  printf '%s%s' "$sl_abs" "$sl_out"
}

# scope_normalize <path> <root> — print <path> relative to <root>, with ./, //
# and .. resolved first, so product-codebase/../product-context/x cannot pass
# as a codebase path. A relative path is read as relative to <root>.
scope_normalize() {
  sn_root="$(scope_lexical "$2")"
  case "$1" in
    /*) sn_p="$(scope_lexical "$1")" ;;
    *)  sn_p="$(scope_lexical "$sn_root/$1")" ;;
  esac
  case "$sn_p" in
    "$sn_root"/*) sn_p="${sn_p#"$sn_root"/}" ;;
  esac
  printf '%s' "$sn_p"
}

# scope_fold <text> — lowercase, so matching ignores case. macOS (APFS) and
# Windows filesystems are case-insensitive by default: Product-Context/x.md is
# the same file as product-context/x.md there and must meet the same rules.
scope_fold() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]'
}

# scope_check <workspace-relative-path> <scopes-file> — match the path against
# the manifest. Returns 0 allow / no opinion; 1 denied by an explicit deny rule;
# 2 default-denied (inside a governed content plane with no allow); 3 ask (another
# role's path, open once a human approves). Sets scope_reason to "deny: <pattern>",
# "ask: <pattern>" or "default-deny" for callers' messages.
scope_check() {
  sc_p="$(scope_fold "$1")"
  sc_scopes="$2"
  scope_reason=""
  [ -n "$sc_p" ] || return 0
  [ -f "$sc_scopes" ] || return 0

  # Patterns are folded too, so matching is case-insensitive on every OS. On
  # macOS this stops Product-Context/ from slipping past the denies. On a
  # case-sensitive filesystem a differently-cased path is a separate file, but
  # nothing legitimate lives at one inside a workspace, so folding costs nothing.

  # 1. exact-path allow
  while read -r kind pattern; do
    case "$kind" in allow) ;; *) continue ;; esac
    case "$pattern" in *\**) continue ;; esac
    [ "$sc_p" = "$(scope_fold "$pattern")" ] && return 0
  done < "$sc_scopes"

  # 2. deny
  while read -r kind pattern; do
    case "$kind" in deny) ;; *) continue ;; esac
    sc_pat="$(scope_fold "$pattern")"
    # shellcheck disable=SC2254
    case "$sc_p" in $sc_pat) scope_reason="deny: $pattern"; return 1 ;; esac
  done < "$sc_scopes"

  # 3. ask
  while read -r kind pattern; do
    case "$kind" in ask) ;; *) continue ;; esac
    sc_pat="$(scope_fold "$pattern")"
    # shellcheck disable=SC2254
    case "$sc_p" in $sc_pat) scope_reason="ask: $pattern"; return 3 ;; esac
  done < "$sc_scopes"

  # 4. glob allow
  while read -r kind pattern; do
    case "$kind" in allow) ;; *) continue ;; esac
    sc_pat="$(scope_fold "$pattern")"
    # shellcheck disable=SC2254
    case "$sc_p" in $sc_pat) return 0 ;; esac
  done < "$sc_scopes"

  # 5. default deny inside the governed content planes
  case "$sc_p" in
    product-context/*|product-codebase/*) scope_reason="default-deny"; return 2 ;;
  esac
  return 0
}
