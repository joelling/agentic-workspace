---
description: Turn Claude's chiptune sound alerts on or off for this workspace
argument-hint: [on|off|status]
allowed-tools: Bash($CLAUDE_PROJECT_DIR/.claude/hooks/sound-alerts.sh:*), Bash(.claude/hooks/sound-alerts.sh:*)
---

Toggle the base-harness sound alerts — the chiptune cues fired by `play-alert.sh`
(coin / 1-up / aw / bump / power-up).

Run the toggler with the requested action and report its one-line result verbatim.
Do nothing else.

```
"$CLAUDE_PROJECT_DIR/.claude/hooks/sound-alerts.sh" $ARGUMENTS
```

- `off` mutes the cues for this workspace (writes the git-ignored `.audit/sound-muted` flag).
- `on` un-mutes.
- `status`, or no argument, reports the current state.

Note: the `HARNESS_SOUND_ALERTS=0` env var is a separate **hard** mute for CI/headless
runs and always wins until it is unset — `/audio on` cannot override it.
