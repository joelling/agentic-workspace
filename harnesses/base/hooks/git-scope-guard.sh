#!/bin/sh
# git-scope-guard.sh — content-repo pre-commit hook enforcing the active role's
# write-scope at the git layer.
#
# The agent-tool layer (claude settings globs; codex scope-guard.sh where hooks
# fire) gates the Write/Edit tools, but shell writes (redirects, tee, npm
# scripts) bypass it, and codex does not load project-scope hooks at all. The
# commit is the one chokepoint every runtime shares — this hook re-checks the
# STAGED PATHS of a content-repo commit against the same canonical manifest
# (harnesses/<role>/scopes) via the shared matcher (hooks/scope-lib.sh), so a
# path allowed at tool time is exactly a path allowed at commit time.
#
# Posture: ENFORCE for agents, ADVISE for humans. Agent sessions are detected
# by environment (Claude Code exports CLAUDECODE; codex sandboxed commands
# export CODEX_SANDBOX); a human committing directly gets a warning and the
# commit proceeds — sanctioned human flows, like committing an ADR into
# decisions/ (owned by no role), stay friction-free. Set
# AW_SCOPE_ENFORCE=1 to opt a human shell into strict mode; agents blocked
# here use the approved route or file a handoff, never bypass.
#
# Approved cross-role changes: a path the manifest marks `ask` passes only when
# scripts/cross-role makes the commit (it sets AW_CROSS_ROLE_COMMIT). That
# command labels the commit and tells the owning role. A deny is never lifted.
#
# Infrastructure carve-outs (checked before the manifest, deliberately NOT in
# the manifests — those also govern the agent Write/Edit tools, where these
# paths must keep going through their CLIs):
#   handoffs/**  (active role's OWN repo only)  written+committed by scripts/handoff;
#                                               the other plane's handoffs/ stays blocked
#                                               (repo-isolation invariant, process/01-handoff.md)
#   product-context/INDEX.md                    generated graph block, rewritten at session
#                                               start by scripts/graph-compile --quiet (a full
#                                               build); --index rewrites only the block
#
# Installed as <content-repo>/.git/hooks/pre-commit by scripts/install-git-hooks
# (a relative symlink; scripts/bootstrap runs it after cloning). Fails open on a
# missing workspace/manifest/lib — scripts/doctor asserts the wiring.
set -u

toplevel="$(git rev-parse --show-toplevel 2>/dev/null)" || exit 0
root="$(cd "$toplevel/.." 2>/dev/null && pwd)" || exit 0
[ -d "$root/harnesses" ] || exit 0   # not inside an agentic workspace

lib="$root/harnesses/base/hooks/scope-lib.sh"
[ -f "$lib" ] || exit 0
# shellcheck source=scope-lib.sh
. "$lib"

role=""
if [ -f "$root/.harness" ]; then
  read -r role _agent < "$root/.harness" || :
fi
# shellcheck disable=SC2194  # constant word, variable patterns — the membership idiom
case " discovery definition design develop " in
  *" $role "*) : ;;
  *) exit 0 ;;   # no active role — nothing to enforce
esac
scopes="$root/harnesses/$role/scopes"
[ -f "$scopes" ] || exit 0

enforce=0
if [ -n "${CLAUDECODE:-}" ] || [ -n "${CODEX_SANDBOX:-}" ] || [ "${AW_SCOPE_ENFORCE:-}" = "1" ]; then
  enforce=1
fi

repo="$(basename "$toplevel")"
# The repo whose handoffs/ this role may commit (mirror of scripts/handoff's
# role_repo): develop owns the codebase, every other role the context.
case "$role" in
  develop) own_repo="product-codebase" ;;
  *)       own_repo="product-context" ;;
esac

if git rev-parse --verify HEAD >/dev/null 2>&1; then
  against=HEAD
else
  against="$(git hash-object -t tree /dev/null)"   # first commit: diff vs the empty tree
fi

# Deletions are violations too — removing a spec from Develop breaks the chain
# as surely as editing it. --no-renames splits a rename into D+A so both sides
# are checked. core.quotePath=false keeps non-ASCII names (specs/café.md) as
# raw bytes instead of a quoted "specs/caf\303\251.md" that no pattern matches.
staged="$(git -c core.quotePath=false diff --cached --name-only --no-renames --diff-filter=ACMD "$against")"
[ -n "$staged" ] || exit 0

violations=0
while IFS= read -r path; do
  [ -n "$path" ] || continue
  wpath="$repo/$path"
  case "$path" in
    handoffs/*)
      [ "$repo" = "$own_repo" ] && continue   # scripts/handoff writing its own repo
      ;;
  esac
  case "$wpath" in
    product-context/INDEX.md) continue ;;      # generated graph block (any graph-compile write)
  esac
  sc_rc=0
  scope_check "$wpath" "$scopes" || sc_rc=$?
  [ "$sc_rc" -eq 0 ] && continue
  [ "$sc_rc" -eq 3 ] && [ "${AW_CROSS_ROLE_COMMIT:-}" = "1" ] && continue
  violations=$((violations + 1))
  if [ "$sc_rc" -eq 3 ]; then
    echo "git-scope-guard: '$wpath' belongs to another role. With the human's approval, commit it with scripts/cross-role commit; otherwise file a handoff (scripts/handoff)" >&2
    continue
  fi
  echo "git-scope-guard: '$wpath' is outside the $role role's write-scope (harnesses/$role/scopes) and closed to agents — leave it to a human, or report it with scripts/handoff" >&2
done <<EOF
$staged
EOF

if [ "$violations" -gt 0 ]; then
  if [ "$enforce" -eq 1 ]; then
    # No bypass hint here: this message is read by the agent being blocked.
    # Humans who set AW_SCOPE_ENFORCE=1 already know how to unset it.
    echo "git-scope-guard: commit blocked — $violations staged path(s) outside the $role write-scope. Use scripts/cross-role commit or scripts/handoff as named above; do not bypass this hook." >&2
    exit 1
  fi
  echo "git-scope-guard: warning — $violations staged path(s) outside the $role write-scope (human commit allowed; AW_SCOPE_ENFORCE=1 makes this blocking)." >&2
fi
exit 0
