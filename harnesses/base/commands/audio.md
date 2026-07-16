---
description: Turn Claude's chiptune sound alerts on/off, or pick the macOS output device and cue volume
argument-hint: [on|off|status|devices|device <name>|device off|volume <0-100>|volume off]
allowed-tools: Bash($CLAUDE_PROJECT_DIR/.claude/hooks/sound-alerts.sh:*), Bash(.claude/hooks/sound-alerts.sh:*)
---

Manage the base-harness sound alerts — the chiptune cues fired by `play-alert.sh`
(coin / 1-up / aw / bump / power-up).

Run the toggler with the requested action and report its result verbatim (the
`devices` / `status` output can be multi-line). Do nothing else.

```
"$CLAUDE_PROJECT_DIR/.claude/hooks/sound-alerts.sh" $ARGUMENTS
```

**Mute**
- `off` mutes the cues for this workspace (writes the git-ignored `.audit/sound-muted` flag).
- `on` un-mutes.
- `status`, or no argument, reports mute + device + volume state.

**Output device** (macOS only; needs `ffmpeg` — `brew install ffmpeg`)
- `devices` lists the available CoreAudio output devices.
- `device <name>` pins the cues to that device (matched case-insensitively) using `ffmpeg`'s
  audiotoolbox output, so the cues play there **even when system audio is routed to your earphones** —
  routing is per-stream and does not change the system default. Writes `.audit/sound-device`.
- `device off` clears the pin (cues follow the system output again).
- `device` with no name shows the current pin.

**Volume**
- `volume <0-100>` sets the cue volume percentage (writes `.audit/sound-volume`). Because a pinned
  device is not the system default, the Mac volume keys can't reach it — this is how you turn those
  cues down. `100` = the cue's authored level, `0` = silent.
- `volume off` reverts to the authored level; `volume` with no number shows the current setting.

Notes:
- The `HARNESS_SOUND_ALERTS=0` env var is a separate **hard** mute for CI/headless runs and always
  wins until it is unset — `/audio on` cannot override it.
- `HARNESS_SOUND_DEVICE` / `HARNESS_SOUND_VOLUME` env vars act as durable defaults (handy since the
  `.audit/` flags are per-workspace and ephemeral); a `/audio device`/`volume` flag **overrides** them
  for the current workspace.
