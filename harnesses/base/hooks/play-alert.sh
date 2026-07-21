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
#
# Optional macOS output-device pin (per-stream; does NOT change the system default) so cues
# can play on, say, the built-in speakers even while system audio is on your earphones:
#   HARNESS_SOUND_DEVICE   env: durable default device NAME (persists across ephemeral workspaces)
#   .audit/sound-device    per-workspace pin written by /audio (sound-alerts.sh); WINS over the env.
# Routing uses ffmpeg's audiotoolbox output device (macOS only). If ffmpeg / CoreAudio / the named
# device is unavailable it falls back to the normal player chain — a cue is never silent. Because
# a pinned device is not the system default, the Mac volume keys can't reach it, so an optional cue
# volume (0-100 %) applies at playback:
#   HARNESS_SOUND_VOLUME   env: durable default volume; .audit/sound-volume flag WINS over it.
# The device pin and volume are both resolved fresh on every cue (device indices renumber when
# earphones connect/disconnect), and the ffmpeg listing runs in a detached --route worker so the
# hook itself never blocks the turn.
set -u

# --- PATH hardening (must precede any `command -v`) --------------------------------------
# Hooks fire with whatever PATH the agent inherited. When the desktop app is launched from
# Finder/Dock (not a terminal) that PATH is minimal — /usr/bin:/bin — and excludes Homebrew /
# MacPorts. `command -v ffmpeg` then fails, the macOS output-device pin is silently skipped,
# and cues fall back to the system-default device (e.g. earphones) instead of the pinned
# speakers — sounding, from the user's chair, like "the alert stopped working". Prepend the
# usual local bin dirs so ffmpeg (and paplay/aplay/ffplay) resolve regardless of launch
# context; afplay lives in /usr/bin and is always reachable. The --route worker re-execs $0,
# so it runs this too.
for _bindir in /opt/homebrew/bin /usr/local/bin /opt/local/bin; do
  case ":$PATH:" in
    *":$_bindir:"*) ;;
    *) [ -d "$_bindir" ] && PATH="$_bindir:$PATH" ;;
  esac
done
export PATH

# --- detached worker: resolve a macOS output device by NAME and route this cue to it ---
# Spawned only by the foreground below via `nohup "$0" --route ...`, so the synchronous ffmpeg
# device listing runs OFF the hook's critical path and is resolved FRESH every time.
#   $2 sound file   $3 device name   $4 fallback player   $5 volume percent (may be empty)
if [ "${1:-}" = "--route" ]; then
  sound="${2:-}"
  device="${3:-}"
  fallback="${4:-}"
  vol_pct="${5:-}"
  case "$vol_pct" in ''|*[!0-9]*) vol_pct="" ;; esac

  volflag=""
  afplay_v=""
  paplay_v=""
  if [ -n "$vol_pct" ]; then
    afplay_v="$(awk -v p="$vol_pct" 'BEGIN{printf "%.4f", p/100}' 2>/dev/null)"
    # ffmpeg 7.x+ removed the -vol option (it errors out: "Unrecognized option 'vol'"), which
    # silently broke every routed cue that had a volume set. The `volume` audio filter is a core
    # filter present on all ffmpeg versions, so -af volume=<0..1> is the portable replacement.
    volflag="-af volume=$afplay_v"
    paplay_v="$((vol_pct * 65536 / 100))"
  fi

  idx=""
  if [ -n "$device" ] && [ -n "$sound" ] && command -v ffmpeg >/dev/null 2>&1; then
    idx="$(
      ffmpeg -hide_banner -f lavfi -i anullsrc=r=44100:cl=mono \
             -f audiotoolbox -list_devices true -audio_device_index 0 -t 0.01 - 2>&1 \
      | sed -n 's/^\[[^][]*\][[:space:]]*\[\([0-9][0-9]*\)\][[:space:]]*\(.*\)$/\1|\2/p' \
      | awk -F'|' -v d="$device" '
          BEGIN { want = tolower(d) }
          { n = $2; sub(/[[:space:]]+$/, "", n); low = tolower(n) }
          low == want      { print $1; exit }
          index(low, want) { if (cand == "") cand = $1 }
          END              { if (cand != "") print cand }
        '
    )"
  fi

  if [ -n "$idx" ]; then
    # shellcheck disable=SC2086  # $volflag is intentionally word-split into flag + value
    exec ffmpeg -hide_banner -loglevel quiet -nostdin -i "$sound" \
                -f audiotoolbox -audio_device_index "$idx" $volflag - >/dev/null 2>&1
  fi

  # Resolution failed / no ffmpeg / device gone -> normal player. Never silent.
  if [ -n "$fallback" ] && command -v "$fallback" >/dev/null 2>&1; then
    case "$fallback" in
      afplay) exec afplay ${afplay_v:+-v $afplay_v} "$sound" >/dev/null 2>&1 ;;
      paplay) exec paplay ${paplay_v:+--volume $paplay_v} "$sound" >/dev/null 2>&1 ;;
      aplay)  exec aplay -q "$sound" >/dev/null 2>&1 ;;
      ffplay) exec ffplay -nodisp -autoexit -loglevel quiet ${vol_pct:+-volume $vol_pct} "$sound" >/dev/null 2>&1 ;;
      *)      exec "$fallback" "$sound" >/dev/null 2>&1 ;;
    esac
  fi
  command -v afplay >/dev/null 2>&1 && exec afplay ${afplay_v:+-v $afplay_v} "$sound" >/dev/null 2>&1
  exit 0
fi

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
dir="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)" || exit 0
sound="$dir/sounds/$name.wav"
[ -f "$sound" ] || exit 0

# First available audio player wins (also the fallback for a routed cue).
player=""
for p in afplay paplay aplay ffplay; do
  if command -v "$p" >/dev/null 2>&1; then
    player="$p"
    break
  fi
done

# Optional cue volume (0-100 %). Flag WINS over the env default; ignore any non-integer.
vol_pct="${HARNESS_SOUND_VOLUME:-}"
if [ -f "$root/.audit/sound-volume" ]; then
  v="$(cat "$root/.audit/sound-volume" 2>/dev/null)" || v=""
  [ -n "$v" ] && vol_pct="$v"
fi
case "$vol_pct" in ''|*[!0-9]*) vol_pct="" ;; esac

# Optional per-stream device pin (macOS only). Flag WINS over the env default.
device="${HARNESS_SOUND_DEVICE:-}"
if [ -f "$root/.audit/sound-device" ]; then
  d="$(cat "$root/.audit/sound-device" 2>/dev/null)" || d=""
  [ -n "$d" ] && device="$d"
fi
if [ -n "$device" ] && [ "$(uname -s 2>/dev/null)" = "Darwin" ] \
   && command -v ffmpeg >/dev/null 2>&1; then
  nohup "$0" --route "$sound" "$device" "$player" "$vol_pct" </dev/null >/dev/null 2>&1 &
  exit 0
fi

[ -n "$player" ] || exit 0

# Precompute per-player volume flags for the direct (unrouted) path.
afplay_v=""
paplay_v=""
if [ -n "$vol_pct" ]; then
  afplay_v="$(awk -v p="$vol_pct" 'BEGIN{printf "%.4f", p/100}' 2>/dev/null)"
  paplay_v="$((vol_pct * 65536 / 100))"
fi

case "$player" in
  afplay) nohup afplay ${afplay_v:+-v $afplay_v} "$sound" >/dev/null 2>&1 & ;;
  paplay) nohup paplay ${paplay_v:+--volume $paplay_v} "$sound" >/dev/null 2>&1 & ;;
  aplay)  nohup aplay -q "$sound" >/dev/null 2>&1 & ;;
  ffplay) nohup ffplay -nodisp -autoexit -loglevel quiet ${vol_pct:+-volume $vol_pct} "$sound" >/dev/null 2>&1 & ;;
esac

exit 0
