#!/bin/sh
# play-alert.sh — base-harness sound alert (Claude adapters only, inherited by every role).
#
# Plays a short chiptune cue so you can look away while Claude works:
#   needs-input   coin     — Claude needs you (AskUserQuestion / permission prompt / elicitation)
#   done          1-up     — a turn finished (Stop)
#   failed        aw       — a tool errored (PostToolUseFailure) / turn ended in error (StopFailure)
#   blocked       bump     — an action was denied (PermissionDenied)
#   agent-done    power-up — a background agent / subagent finished (SubagentStop)
#
# Wired in each role's adapters/claude/settings.json; the sound is chosen by $1.
# The hook payload arrives on stdin but is not needed here, so it is ignored.
#
# Never blocks or fails a turn: the player is detached (nohup ... &) and this
# script always exits 0. Two ways to mute:
#   HARNESS_SOUND_ALERTS=0    hard mute (CI/headless); always wins.
#   .audit/sound-muted flag   runtime mute, toggled by the /audio command (sound-alerts.sh).
# Cross-platform: afplay (macOS) -> paplay -> aplay -> ffplay; no player -> silent no-op.
set -u

# Muted? Nothing to do.
[ "${HARNESS_SOUND_ALERTS:-1}" = "0" ] && exit 0
root="${CLAUDE_PROJECT_DIR:-${CODEX_PROJECT_DIR:-$(pwd)}}"
[ -f "$root/.audit/sound-muted" ] && exit 0

name="${1:-}"
case "$name" in
  needs-input | done | failed | blocked | agent-done) : ;;
  *) exit 0 ;;  # unknown/absent cue — no-op rather than error
esac

# Resolve assets relative to this script so it works through the .claude/hooks symlink.
dir="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)" || exit 0
sound="$dir/sounds/$name.wav"
[ -f "$sound" ] || exit 0

# First available audio player wins.
player=""
for p in afplay paplay aplay ffplay; do
  if command -v "$p" >/dev/null 2>&1; then
    player="$p"
    break
  fi
done
[ -n "$player" ] || exit 0

case "$player" in
  afplay) nohup afplay "$sound" >/dev/null 2>&1 & ;;
  paplay) nohup paplay "$sound" >/dev/null 2>&1 & ;;
  aplay)  nohup aplay -q "$sound" >/dev/null 2>&1 & ;;
  ffplay) nohup ffplay -nodisp -autoexit -loglevel quiet "$sound" >/dev/null 2>&1 & ;;
esac

exit 0
