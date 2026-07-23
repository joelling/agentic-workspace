#!/bin/sh
# verify-edit.sh — Develop-harness post-edit verification hook (Claude surface).
#
# The tdd chapter's "tests close, they don't start" is doctrine; this hook is the
# mechanism (the base thesis applied: a prompt is a hope — a hook is a guarantee).
# After every Write/Edit under product-codebase/, run the product's DECLARED fast
# check and feed failures straight back to the agent (exit 2 → stderr becomes
# blocking feedback the model must address).
#
# The check is opt-in by convention, sibling to lint:design / audit:code (ch. 23):
#   - npm stack:  a "verify:fast" script in product-codebase/package.json
#   - any stack:  an executable product-codebase/scripts/verify-fast
# Neither present → exit 0 silently (nothing declared, nothing enforced). Keep
# verify:fast seconds-scale (typecheck / lint / affected tests); the full suite
# still closes /implement-spec step 5 — this hook narrows the feedback loop, it
# does not replace the close.
#
# Claude-only, like play-alert.sh (codex does not yet load project-scope hooks —
# see harnesses/CODEX-PORT.md gap 4).
set -u

root="${CLAUDE_PROJECT_DIR:-$(pwd)}"
cb="$root/product-codebase"

[ -d "$cb" ] || exit 0

# Hook payload (JSON) arrives on stdin; tolerate both field spellings like audit-log.sh.
payload="$(cat)"
command -v jq >/dev/null 2>&1 || exit 0
file_path="$(printf '%s' "$payload" | jq -r '(.tool_input // .arguments // {}).file_path // empty' 2>/dev/null || true)"
[ -n "$file_path" ] || exit 0

# Only product-codebase edits are verified; handoff queue records are not product code.
case "$file_path" in
  "$cb"/*) : ;;
  product-codebase/*) : ;;
  *) exit 0 ;;
esac
case "$file_path" in
  */handoffs/*) exit 0 ;;
esac

run_check() {
  if [ -f "$cb/package.json" ] && grep -q '"verify:fast"' "$cb/package.json"; then
    (cd "$cb" && npm run -s verify:fast) 2>&1
    return $?
  fi
  if [ -x "$cb/scripts/verify-fast" ]; then
    (cd "$cb" && ./scripts/verify-fast) 2>&1
    return $?
  fi
  return 0
}

out="$(run_check)" && exit 0
{
  printf 'verify:fast failed after editing %s\n' "$file_path"
  printf '%s\n' "$out"
  printf 'Fix before continuing — the output above is from the product'\''s declared fast check.\n'
} >&2
exit 2
