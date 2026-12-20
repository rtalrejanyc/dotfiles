#!/bin/bash
# fzf picker over every Claude pane in every tmux session; Enter switches to it.
export FZF_DEFAULT_OPTS=''   # avoid --tmux: we're usually already in a popup
sel=$(tmux list-panes -a -f '#{==:#{@cc_role},claude}' \
        -F '#{pane_id}	#{session_name}:#{window_index}	#{window_name}	#{?@claude_status,#{@claude_status}, }	#{pane_current_path}' |
      fzf --delimiter='\t' --with-nth=2,4,3,5 --reverse --no-sort \
          --header='Claude sessions  (● working  ? needs you  ✓ done)' \
          --preview='tmux capture-pane -ep -t {1} | grep -v "^\s*$" | tail -n 60' \
          --preview-window='down,65%,follow') || exit 0
tmux switch-client -t "${sel%%	*}"
