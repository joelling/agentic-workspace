#!/bin/sh
# Seeded-CLEAN sh fixture — the control: run-quality asserts zero findings here.
set -u

tmp="$(mktemp)"
trap 'rm -f "$tmp"' EXIT
if [ -f "$tmp" ]; then
  echo "yes"
else
  echo "no"
fi
