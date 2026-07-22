#!/bin/sh
# Human-in-the-loop reproduction loop (diagnosing-bugs, Phase 1 route 10 — last resort).
# Copy to product-codebase/scripts/debug/hitl-<bug>.sh, edit the steps, run with sh.
# The agent runs the script; the human follows prompts in their terminal. Delete at
# Phase 6 cleanup. POSIX sh so the template itself passes the framework's quality gate.
#
# Two helpers:
#   step "<instruction>"          -> show instruction, wait for Enter
#   capture NAME "<question>"     -> show question, append NAME=answer to the record
#
# At the end, captured values are printed as KEY=VALUE lines for the agent to parse.
set -eu

captured=""

step() {
  printf '\n>>> %s\n' "$1"
  printf '    [Enter when done] '
  read -r _ignored
}

capture() {
  cap_name="$1"
  cap_question="$2"
  printf '\n>>> %s\n' "$cap_question"
  printf '    > '
  read -r cap_answer
  captured="${captured}${cap_name}=${cap_answer}
"
}

# --- edit below ---------------------------------------------------------

step "Open the app at http://localhost:3000 and sign in."

capture ERRORED "Click the 'Export' button. Did it throw an error? (y/n)"

capture ERROR_MSG "Paste the error message (or 'none'):"

# --- edit above ---------------------------------------------------------

printf '\n--- Captured ---\n'
printf '%s' "$captured"
