#!/bin/bash
# Add #{@claude_status} after the window name in the theme's window formats (idempotent).
add='#{?@claude_status, #{@claude_status},}'
for f in window-status-format window-status-current-format; do
  cur=$(tmux show -gv "$f")
  case "$cur" in *@claude_status*) continue ;; esac
  tmux set -g "$f" "${cur//\#W/#W$add}"
done
