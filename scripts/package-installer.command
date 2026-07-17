#!/bin/sh
# package-installer.command — double-clickable (macOS) wrapper: builds the
# pass-around snapshot installer from the current HEAD into dist/.
cd "$(dirname "$0")/.." || exit 1
scripts/package-installer
status=$?
echo
if [ "$status" -eq 0 ] && command -v open >/dev/null 2>&1; then
  open dist
fi
printf 'Press Return to close this window.'
read -r _
exit "$status"
