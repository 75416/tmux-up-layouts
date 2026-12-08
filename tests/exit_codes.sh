#!/usr/bin/env bash
# shellcheck shell=bash
# Exit code contract for bin/tmux-up.
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fails=0

expect() {
  local want="$1"
  shift
  "$@" >/dev/null 2>&1
  local got=$?
  if [ "$got" -eq "$want" ]; then
    printf 'ok   exit %s: %s\n' "$want" "$*"
  else
    printf 'fail exit %s (got %s): %s\n' "$want" "$got" "$*"
    fails=$((fails + 1))
  fi
}

expect 0 "$ROOT/bin/tmux-up" --list
expect 0 "$ROOT/bin/tmux-up" --help
expect 2 "$ROOT/bin/tmux-up" --nope
expect 3 "$ROOT/bin/tmux-up" --layout missing

if [ "$fails" -ne 0 ]; then
  exit 1
fi
printf 'exit codes ok\n'
