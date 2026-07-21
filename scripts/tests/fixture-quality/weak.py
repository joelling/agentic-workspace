#!/usr/bin/env python3
"""Seeded-WEAK python fixture for scripts/tests/run-quality — every line here that looks
wrong is wrong on purpose: one specimen per iso5055-scan python check. The fixture-quality
directory is excluded from real scans (iso5055-scan EXCLUDE_DIRS), so these seeds can never
fail the live gate; run-quality asserts the scanner still catches each of them."""
import marshal
import os
import subprocess
import tempfile


def insecure(cmd):
    subprocess.run(cmd, shell=True)          # py-shell CWE-78 (+ py-unchecked-run CWE-252)
    os.system(cmd)                           # py-shell CWE-78
    eval("1 + 1")                            # py-eval CWE-95
    # iso5055: allow CWE-95
    eval("2 + 2")                            # waiver above has NO reason -> must still fire
    return tempfile.mktemp()                 # py-mktemp CWE-377


def brittle(path):
    try:
        data = open(path).read()             # py-open-leak CWE-772
    except:                                  # py-bare-except CWE-396
        data = ""
    try:
        marshal.loads(b"")                   # py-unsafe-load CWE-502
    except ValueError:
        pass                                 # py-swallowed CWE-390
    return data


def hot(paths):
    for p in paths:
        subprocess.run(["true", p], check=True)   # py-spawn-loop CWE-1050


def waived(paths):
    for p in paths:
        # iso5055: allow CWE-1050 reasoned waiver — run-quality asserts it suppresses AND stays visible
        subprocess.run(["true", p], check=True)


def sprawling(n):
    total = 0
    if n > 1:
        total += 1
    if n > 2:
        total += 1
    if n > 3:
        total += 1
    if n > 4:
        total += 1
    if n > 5:
        total += 1
    if n > 6:
        total += 1
    if n > 7:
        total += 1
    if n > 8:
        total += 1
    if n > 9:
        total += 1
    if n > 10:
        total += 1
    if n > 11:
        total += 1
    if n > 12:
        total += 1
    if n > 13:
        total += 1
    if n > 14:
        total += 1
    if n > 15:
        total += 1
    if n > 16:
        total += 1
    if n > 17:
        total += 1
    if n > 18:
        total += 1
    if n > 19:
        total += 1
    if n > 20:
        total += 1
    if n > 21:                               # 21 branches -> complexity 22 > limit 20
        total += 1
    return total
