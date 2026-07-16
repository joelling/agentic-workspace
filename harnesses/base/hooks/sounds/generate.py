#!/usr/bin/env python3
"""generate.py — build the base-harness alert tones (stdlib only, no deps).

Emits two 8-bit-style chiptune WAVs next to this script, played by
`../play-alert.sh`:

  needs-input.wav  coin — Claude needs you (a question, a permission prompt, …)
  done.wav         1-up — a turn finished

The tones are square waves (the Mario/NES timbre) with a short attack and a
per-note decay. Build once and commit the WAVs so the hook has no runtime
dependency on Python; re-run this only to re-tune. Deterministic — same output
every run.

    python3 harnesses/base/hooks/sounds/generate.py
"""
import math
import os
import struct
import wave

SR = 44100  # sample rate (Hz)

# Note frequencies (Hz).
B5, E6 = 987.77, 1318.51
E5, G5, E6b, C6, D6, G6 = 659.25, 783.99, 1318.51, 1046.50, 1174.66, 1567.98
C5, A4, F4, D4 = 523.25, 440.00, 349.23, 293.66  # failed (descending "aw")
G4, G3, E3 = 392.00, 196.00, 164.81  # agent-done (G4) + blocked (G3, E3 "bump")


def _square(freq, t, duty=0.5):
    if freq <= 0:
        return 0.0
    return 1.0 if (freq * t) % 1.0 < duty else -1.0


def note(freq, dur, vol=0.30, decay=True, duty=0.5):
    """One square-wave note with a click-free attack/release and optional decay."""
    n = int(SR * dur)
    attack = int(SR * 0.004)
    release = int(SR * 0.006)
    out = []
    for i in range(n):
        t = i / SR
        env = 1.0
        if i < attack:
            env *= i / attack
        if i > n - release:
            env *= max(0.0, (n - i) / release)
        if decay:
            env *= math.exp(-3.0 * t / dur)
        out.append(_square(freq, t, duty) * vol * env)
    return out


def write(path, samples):
    with wave.open(path, "w") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(SR)
        frames = b"".join(
            struct.pack("<h", int(max(-1.0, min(1.0, s)) * 32767)) for s in samples
        )
        w.writeframes(frames)


def main():
    here = os.path.dirname(os.path.abspath(__file__))

    # coin: bright two-note rise — short, attention-grabbing.
    coin = note(B5, 0.085, decay=False) + note(E6, 0.52, decay=True)
    write(os.path.join(here, "needs-input.wav"), coin)

    # 1-up: cheerful rising arpeggio landing on a held top note.
    oneup = []
    for f in (E5, G5, E6b, C6, D6):
        oneup += note(f, 0.13, vol=0.28, decay=False)
    oneup += note(G6, 0.42, vol=0.30, decay=True)
    write(os.path.join(here, "done.wav"), oneup)

    # failed: descending "aw" — a tool errored (PostToolUseFailure) or the turn
    # ended on an error (StopFailure).
    failed = (
        note(C5, 0.11, decay=False)
        + note(A4, 0.11, decay=False)
        + note(F4, 0.11, decay=False)
        + note(D4, 0.30, decay=True)
    )
    write(os.path.join(here, "failed.wav"), failed)

    # blocked: low double "bump" — an action was denied (PermissionDenied).
    blocked = note(G3, 0.05, vol=0.32, decay=False) + note(E3, 0.13, vol=0.32, decay=True)
    write(os.path.join(here, "blocked.wav"), blocked)

    # agent-done: quick rising power-up — a background agent / subagent finished
    # (SubagentStop). Shorter and snappier than the held 1-up so they don't blur.
    agent_done = []
    for f in (G4, C5, E5, G5):
        agent_done += note(f, 0.06, vol=0.28, decay=False)
    agent_done += note(C6, 0.16, vol=0.30, decay=True)
    write(os.path.join(here, "agent-done.wav"), agent_done)

    print("wrote needs-input, done, failed, blocked, agent-done (.wav) to", here)


if __name__ == "__main__":
    main()
