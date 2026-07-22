#!/bin/sh
# Seeded-WEAK sh fixture for scripts/tests/run-quality — deliberately wrong, one specimen
# per curated sh check (+ an SC2086 for the shellcheck engine when it is installed).
# Excluded from real scans via iso5055-scan's EXCLUDE_DIRS.
set -u

out=/tmp/quality-fixture.$$          # sh-tmp-predictable CWE-377
echo "hi" > "$out"
eval "echo $1"                       # sh-eval CWE-95
grep -c hi $1                        # SC2086 (shellcheck engine): unquoted positional
rm -f "$out"
