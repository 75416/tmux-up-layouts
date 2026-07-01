#!/usr/bin/env bash
# shellcheck shell=bash
# Shared helpers for tmux-up and the layout test suite.

list_layouts() {
  local dir="${1:-layouts}"
  local file
  for file in "$dir"/*.yaml; do
    [ -e "$file" ] || continue
    basename "$file" .yaml
  done
}

layout_field() {
  local file="$1"
  local key="$2"
  awk -v want="$key" '
    /^[[:space:]]*#/ { next }
    /^[^[:space:]][^:]*:/ {
      line = $0
      split(line, parts, ":")
      if (parts[1] == want) {
        sub(/^[^:]*:[[:space:]]*/, "", line)
        print line
        exit
      }
    }
  ' "$file"
}

parse_layout() {
  local file="$1"
  awk '
    /^[[:space:]]*#/ { next }
    /^[[:space:]]*-[[:space:]]*name:/ {
      name = $0
      sub(/^[[:space:]]*-[[:space:]]*name:[[:space:]]*/, "", name)
      panes = 1
      layout = "tiled"
      next
    }
    /^[[:space:]]+panes:/ {
      panes = $2
      next
    }
    /^[[:space:]]+layout:/ {
      layout = $0
      sub(/^[[:space:]]*layout:[[:space:]]*/, "", layout)
      printf "%s|%s|%s\n", name, panes, layout
    }
  ' "$file"
}

count_windows() {
  parse_layout "$1" | wc -l | tr -d ' '
}
