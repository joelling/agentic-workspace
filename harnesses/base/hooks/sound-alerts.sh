#!/bin/sh
# sound-alerts.sh — toggle the mute AND manage the macOS output-device pin / cue volume at runtime.
#
# The /audio slash command calls this; play-alert.sh reads the flags it writes.
# It complements the HARNESS_SOUND_ALERTS=0 env var, which is the CI/headless
# HARD mute: env=0 always wins; otherwise this runtime flag decides.
#
#   sound-alerts.sh off              mute the cues for this workspace (create flag)
#   sound-alerts.sh on               un-mute (remove flag)
#   sound-alerts.sh status           report mute + device + volume (default)
#   sound-alerts.sh devices          list macOS output devices (needs ffmpeg)
#   sound-alerts.sh device <name>    pin cues to that output device (per-workspace)
#   sound-alerts.sh device off       clear the pin (revert to HARNESS_SOUND_DEVICE / default)
#   sound-alerts.sh device           show the current pin
#   sound-alerts.sh volume <0-100>   set the cue volume percentage (per-workspace)
#   sound-alerts.sh volume off       clear it (revert to HARNESS_SOUND_VOLUME / authored level)
#   sound-alerts.sh volume           show the current volume
#   sound-alerts.sh doctor           end-to-end self-check: PATH, ffmpeg, device->index, live cue
#
# The flags are single files under the git-ignored .audit/ dir, resolved from the workspace root
# exactly like the other base hooks. Per-workspace and ephemeral. Subcommands are idempotent.
# Precedence: a per-workspace pin/volume flag (.audit/sound-device, .audit/sound-volume) WINS over
# HARNESS_SOUND_DEVICE / HARNESS_SOUND_VOLUME (durable defaults). This intentionally differs from the
# mute, whose env var is a hard CI kill-switch — a device/volume is a preference, so /audio stays
# authoritative. Always exits 0 on a valid subcommand so it can never fail a turn.
set -eu

# PATH hardening — mirror play-alert.sh so `ffmpeg` (device list/route) resolves even under a
# minimal launch PATH (Finder/Dock gives /usr/bin:/bin, no Homebrew). Without this, `/audio
# devices` and `device <name>` would report "ffmpeg not found" on a machine that has it.
for _bindir in /opt/homebrew/bin /usr/local/bin /opt/local/bin; do
  case ":$PATH:" in
    *":$_bindir:"*) ;;
    *) [ -d "$_bindir" ] && PATH="$_bindir:$PATH" ;;
  esac
done
export PATH

root="${CLAUDE_PROJECT_DIR:-${CODEX_PROJECT_DIR:-$(pwd)}}"
flag="$root/.audit/sound-muted"
devfile="$root/.audit/sound-device"
volfile="$root/.audit/sound-volume"

env_hard_mute=""
[ "${HARNESS_SOUND_ALERTS:-1}" = "0" ] && env_hard_mute=1
env_device="${HARNESS_SOUND_DEVICE:-}"
env_volume="${HARNESS_SOUND_VOLUME:-}"

report() {
  if [ -n "$env_hard_mute" ]; then
    echo "sound alerts: MUTED — HARNESS_SOUND_ALERTS=0 (env hard override; unset it to let /audio decide)"
  elif [ -f "$flag" ]; then
    echo "sound alerts: OFF (muted via /audio off — run '/audio on' to re-enable)"
  else
    echo "sound alerts: ON"
  fi
}

report_device() {
  pinned=""
  if [ -f "$devfile" ]; then
    pinned="$(cat "$devfile" 2>/dev/null)" || pinned=""
  fi
  if [ -n "$pinned" ]; then
    echo "sound device: pinned to '$pinned' (via /audio; overrides HARNESS_SOUND_DEVICE)"
  elif [ -n "$env_device" ]; then
    echo "sound device: '$env_device' (from HARNESS_SOUND_DEVICE env; '/audio device <name>' overrides per-workspace)"
  else
    echo "sound device: default (no pin; cues follow the system output)"
  fi
}

report_volume() {
  pinned=""
  if [ -f "$volfile" ]; then
    pinned="$(cat "$volfile" 2>/dev/null)" || pinned=""
  fi
  if [ -n "$pinned" ]; then
    echo "sound volume: ${pinned}% (via /audio; overrides HARNESS_SOUND_VOLUME)"
  elif [ -n "$env_volume" ]; then
    echo "sound volume: ${env_volume}% (from HARNESS_SOUND_VOLUME env; '/audio volume <0-100>' overrides per-workspace)"
  else
    echo "sound volume: default (cue's authored level)"
  fi
}

# Emit "index|name" per macOS output device, or nothing. NEVER fails (safe to capture under set -e).
list_output_devices() {
  command -v ffmpeg >/dev/null 2>&1 || return 0
  [ "$(uname -s 2>/dev/null)" = "Darwin" ] || return 0
  ffmpeg -hide_banner -f lavfi -i anullsrc=r=44100:cl=mono \
         -f audiotoolbox -list_devices true -audio_device_index 0 -t 0.01 - 2>&1 \
    | sed -n 's/^\[[^][]*\][[:space:]]*\[\([0-9][0-9]*\)\][[:space:]]*\(.*\)$/\1|\2/p' \
    || true
  return 0
}

print_device_list() {   # $1 = "index|name" listing (may be empty)
  printf '%s\n' "$1" | awk -F'|' 'NF>=2 { printf "  [%s] %s\n", $1, $2 }'
}

do_device_list() {
  devs="$(list_output_devices)"
  if [ -z "$devs" ]; then
    if ! command -v ffmpeg >/dev/null 2>&1; then
      echo "sound device: ffmpeg not found — install it to list/route output devices (brew install ffmpeg)"
    elif [ "$(uname -s 2>/dev/null)" != "Darwin" ]; then
      echo "sound device: routing is macOS-only (audiotoolbox); cues use the default player on this platform"
    else
      echo "sound device: no output devices reported by ffmpeg"
    fi
    report_device
    return 0
  fi
  echo "available output devices:"
  print_device_list "$devs"
  report_device
}

do_device_set() {   # $* = requested name (already shifted past 'device')
  name="$*"
  name="$(printf '%s' "$name" | sed 's/^[[:space:]]*//; s/[[:space:]]*$//')"
  [ -z "$name" ] && { report_device; return 0; }
  command -v ffmpeg >/dev/null 2>&1 || {
    echo "sound device: ffmpeg not found — needed to validate/route devices (brew install ffmpeg)" >&2
    return 2
  }
  [ "$(uname -s 2>/dev/null)" = "Darwin" ] || {
    echo "sound device: routing is macOS-only (audiotoolbox); cannot pin '$name' here" >&2
    return 2
  }
  devs="$(list_output_devices)"
  canon="$(printf '%s\n' "$devs" | awk -F'|' -v d="$name" '
      BEGIN { want = tolower(d) }
      NF < 2 { next }
      { n = $2; low = tolower(n) }
      low == want      { print n; hit = 1; exit }
      index(low, want) { if (cand == "") cand = n }
      END              { if (!hit && cand != "") print cand }
    ')"
  if [ -z "$canon" ]; then
    echo "sound device: no output device matches '$name'. Available:" >&2
    print_device_list "$devs" >&2
    return 2
  fi
  mkdir -p "$root/.audit"
  printf '%s\n' "$canon" > "$devfile"
  echo "sound device: pinned to '$canon' — cues route here even when system audio is elsewhere"
}

do_volume_set() {   # $1 = requested percentage
  n="$1"
  case "$n" in
    ''|*[!0-9]*)
      echo "sound volume: '$n' is not a whole number 0-100" >&2
      return 2 ;;
  esac
  if [ "$n" -ge 0 ] && [ "$n" -le 100 ]; then
    mkdir -p "$root/.audit"
    printf '%s\n' "$n" > "$volfile"
    echo "sound volume: set to ${n}% — applied to cues (incl. the pinned device the Mac volume keys can't reach)"
  else
    echo "sound volume: '$n' out of range (use 0-100)" >&2
    return 2
  fi
}

# Resolve a pinned device NAME to its live CoreAudio index (or nothing). Never fails.
resolve_device_index() {   # $1 = device name
  printf '%s\n' "$(list_output_devices)" | awk -F'|' -v d="$1" '
      BEGIN { want = tolower(d) }
      NF < 2 { next }
      { n = $2; sub(/[[:space:]]+$/, "", n); low = tolower(n) }
      low == want      { print $1; exit }
      index(low, want) { if (cand == "") cand = $1 }
      END              { if (cand != "") print cand }
    ' || true
}

# End-to-end self-check: prints where each layer stands, then plays ONE real cue synchronously
# through the SAME code the hook fires (play-alert.sh --route) so a regression is a one-command
# diagnosis, not an investigation. Plays even when muted (that's the point of a test) but says so.
do_doctor() {
  echo "-- audio cue self-check --------------------------------"
  report
  report_device
  report_volume
  echo ""

  if command -v ffmpeg >/dev/null 2>&1; then
    echo "ffmpeg   : $(command -v ffmpeg)  ok (device routing available)"
  else
    echo "ffmpeg   : NOT FOUND on PATH  -- a device pin cannot be honoured; cues would use the default player on the system-default device (this is the classic minimal-PATH failure)"
  fi
  if command -v afplay >/dev/null 2>&1; then
    echo "afplay   : $(command -v afplay)  ok"
  else
    echo "afplay   : not found"
  fi
  os="$(uname -s 2>/dev/null || echo '?')"
  if [ "$os" = "Darwin" ]; then
    echo "platform : $os (audiotoolbox routing supported)"
  else
    echo "platform : $os (routing is macOS-only; default player used)"
  fi

  # Effective device / volume: the per-workspace flag WINS over the env default (as at play time).
  device=""
  if [ -f "$devfile" ]; then device="$(cat "$devfile" 2>/dev/null || true)"; fi
  [ -z "$device" ] && device="$env_device"
  vol=""
  if [ -f "$volfile" ]; then vol="$(cat "$volfile" 2>/dev/null || true)"; fi
  [ -z "$vol" ] && vol="$env_volume"
  case "$vol" in ''|*[!0-9]*) vol="" ;; esac

  dir="$(CDPATH='' cd -- "$(dirname -- "$0")" && pwd)" || dir="."
  sound="$dir/sounds/needs-input.wav"
  palert="$dir/play-alert.sh"
  echo ""
  if [ ! -f "$sound" ]; then
    echo "cue file : MISSING ($sound)"
    return 0
  fi
  echo "cue file : $sound  ok"
  if [ -f "$flag" ]; then
    echo "NOTE     : cues are currently MUTED (/audio off) -- the live hook would stay silent; testing the audio path anyway."
  fi
  echo ""

  if [ -n "$device" ] && [ "$os" = "Darwin" ] && command -v ffmpeg >/dev/null 2>&1; then
    idx="$(resolve_device_index "$device")"
    if [ -n "$idx" ]; then
      echo "route    : '$device' -> CoreAudio index [$idx]"
    else
      echo "route    : '$device' did NOT match a live device -> the hook would fall back to the default player (system-default device)"
    fi
    echo "playing a test cue (coin) via the real routing worker ..."
    if [ -f "$palert" ] && "$palert" --route "$sound" "$device" "afplay" "$vol"; then
      echo "verdict  : PASS (exit 0). If you heard the cue on '$device', routing works end to end."
    else
      echo "verdict  : FAIL -- the routing worker returned non-zero. Is the device connected? Try '/audio devices'."
    fi
  else
    echo "route    : none (no pin / no ffmpeg / non-macOS) -- cue plays on the system-default device"
    afv=""
    if [ -n "$vol" ]; then afv="$(awk -v p="$vol" 'BEGIN{printf "%.4f", p/100}' 2>/dev/null || true)"; fi
    echo "playing a test cue (coin) via afplay ..."
    if command -v afplay >/dev/null 2>&1 && afplay ${afv:+-v $afv} "$sound"; then
      echo "verdict  : PASS (exit 0) on the system-default device."
    else
      echo "verdict  : FAIL -- afplay missing or errored."
    fi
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
  devices)
    do_device_list
    ;;
  device)
    shift
    case "${1:-}" in
      "")                            report_device ;;
      list | ls)                     do_device_list ;;
      off | clear | none | default | reset)  rm -f "$devfile"; report_device ;;
      *)                             do_device_set "$@" || exit $? ;;
    esac
    ;;
  volume | vol)
    shift
    case "${1:-}" in
      "")                            report_volume ;;
      off | clear | none | default | reset)  rm -f "$volfile"; report_volume ;;
      *)                             do_volume_set "$1" || exit $? ;;
    esac
    ;;
  doctor | test | selftest | diagnose)
    do_doctor
    ;;
  status | "")
    report
    report_device
    report_volume
    ;;
  *)
    echo "usage: sound-alerts.sh [on|off|status|devices|device <name>|device off|volume <0-100>|volume off|doctor]" >&2
    exit 2
    ;;
esac
exit 0
