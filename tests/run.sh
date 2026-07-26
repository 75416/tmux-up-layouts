#!/usr/bin/env bash
# shellcheck shell=bash
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
fails=0

pass() { printf 'ok   %s\n' "$1"; }
fail() { printf 'fail %s\n' "$1"; fails=$((fails + 1)); }

check_syntax() {
  local f
  for f in "$ROOT/bin/tmux-up" "$ROOT/lib/layouts.sh" "$ROOT/tests/run.sh"; do
    if bash -n "$f"; then
      pass "syntax ${f#$ROOT/}"
    else
      fail "syntax ${f#$ROOT/}"
    fi
  done
}

check_layout_files() {
  local f name
  for f in "$ROOT"/layouts/*.yaml; do
    name="$(basename "$f")"
    if [ -s "$f" ]; then
      pass "non-empty $name"
    else
      fail "non-empty $name"
    fi
    if [ -n "$(layout_field "$f" session)" ]; then
      pass "session $name"
    else
      fail "session $name"
    fi
    if parse_layout "$f" | grep -q '|'; then
      pass "windows $name"
    else
      fail "windows $name"
    fi
  done
}

check_parse_shape() {
  local rows line name panes wlayout
  rows="$(parse_layout "$ROOT/layouts/webhook.yaml")"
  while IFS= read -r line; do
    [ -n "$line" ] || continue
    name="${line%%|*}"
    panes="${line#*|}"
    panes="${panes%%|*}"
    wlayout="${line##*|}"
    if [ -n "$name" ] && [ -n "$panes" ] && [ -n "$wlayout" ]; then
      pass "window $name"
    else
      fail "window $name"
    fi
  done <<< "$rows"
}

check_dry_run() {
  local out
  out="$("$ROOT/bin/tmux-up" --layout webhook --dry-run 2>&1)"
  if printf '%s' "$out" | grep -q 'new-session'; then
    pass "dry run emits new-session"
  else
    fail "dry run emits new-session"
  fi
  if printf '%s' "$out" | grep -q 'split-window'; then
    pass "dry run emits split-window"
  else
    fail "dry run emits split-window"
  fi
}

. "$ROOT/lib/layouts.sh"

check_syntax
check_layout_files
check_parse_shape
check_dry_run

if [ "$fails" -ne 0 ]; then
  printf '%d checks failed\n' "$fails"
  exit 1
fi
printf 'all checks passed\n'
