#!/usr/bin/env python3
"""Seeded-CLEAN python fixture — the control: run-quality asserts zero findings here."""
import subprocess


def safe(cmd_argv):
    proc = subprocess.run(cmd_argv, capture_output=True, text=True, check=False)
    return proc.returncode


def careful(path):
    try:
        with open(path, encoding="utf-8") as fh:
            return fh.read()
    except OSError:
        return ""
