#!/bin/bash
# Claude Code hook: show per-window Claude state in the tmux status bar.
# Usage (from ~/.claude/settings.json hooks): claude-status.sh start|working|waiting|done|end
cat >/dev/null 2>&1            # drain hook JSON on stdin
[ -n "$TMUX_PANE" ] || exit 0  # not running inside tmux

case "$1" in
  start)   s=''  ; tmux set -p -t "$TMUX_PANE" @cc_role claude ;;
  working) s='●' ;;
  waiting) s='?' ;;
  done)    s='✓' ;;
  end)     s=''  ; tmux set -pu -t "$TMUX_PANE" @cc_role ;;
  *)       s=''  ;;
esac
tmux set -w -t "$TMUX_PANE" @claude_status "$s" 2>/dev/null

# ring the bell in that pane so tmux flags the window
if [ "$1" = waiting ] || [ "$1" = done ]; then
  tty=$(tmux display -p -t "$TMUX_PANE" '#{pane_tty}' 2>/dev/null)
  [ -w "$tty" ] && printf '\a' > "$tty"
fi
exit 0
