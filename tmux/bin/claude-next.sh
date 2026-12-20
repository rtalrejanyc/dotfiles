#!/bin/bash
# Jump to the next Claude pane that needs you: '?' (waiting) first, then '✓' (done).
cur=$(tmux display -p '#{pane_id}')
list=$(tmux list-panes -a -f '#{==:#{@cc_role},claude}' -F '#{@claude_status} #{pane_id}')
for s in '?' '✓'; do
  # panes after the current one first, so repeated presses cycle
  ids=$(awk -v s="$s" '$1==s{print $2}' <<<"$list")
  [ -z "$ids" ] && continue
  next=$(awk -v c="$cur" 'f{print;exit} $0==c{f=1}' <<<"$ids")
  [ -z "$next" ] && next=$(head -1 <<<"$ids")
  [ "$next" = "$cur" ] && continue
  tmux switch-client -t "$next"; exit 0
done
tmux display-message 'No Claude session is waiting'
