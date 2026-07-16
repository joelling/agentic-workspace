#!/bin/sh
# sound-alerts.sh — toggle the base-harness sound-alert mute at runtime.
#
# The /audio slash command calls this; play-alert.sh reads the flag it writes.
# It complements the HARNESS_SOUND_ALERTS=0 env var, which is the CI/headless
# HARD mute: env=0 always wins; otherwise this runtime flag decides.
#
#   sound-alerts.sh off       mute the cues for this workspace (create flag)
#   sound-alerts.sh on        un-mute (remove flag)
#   sound-alerts.sh status    report the current state
#   sound-alerts.sh           same as status
#
# The flag is a single empty file under the git-ignored .audit/ dir, resolved
# from the workspace root exactly like the other base hooks. Per-workspace and
# ephemeral. Subcommands are idempotent (safe to run twice). Always exits 0 on
# a valid subcommand so it can never fail a turn.
set -eu

root="${CLAUDE_PROJECT_DIR:-${CODEX_PROJECT_DIR:-$(pwd)}}"
flag="$root/.audit/sound-muted"

env_hard_mute=""
[ "${HARNESS_SOUND_ALERTS:-1}" = "0" ] && env_hard_mute=1

report() {
  if [ -n "$env_hard_mute" ]; then
    echo "sound alerts: MUTED — HARNESS_SOUND_ALERTS=0 (env hard override; unset it to let /audio decide)"
  elif [ -f "$flag" ]; then
    echo "sound alerts: OFF (muted via /audio off — run '/audio on' to re-enable)"
  else
    echo "sound alerts: ON"
  fi
}

case "${1:-status}" in
  off)
    mkdir -p "$root/.audit"
    : > "$flag"
    report
    ;;
  on)
    rm -f "$flag"
    report
    ;;
  status | "")
    report
    ;;
  *)
    echo "usage: sound-alerts.sh [on|off|status]" >&2
    exit 2
    ;;
esac
exit 0
