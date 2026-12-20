# Claude Code + tmux helpers. One tmux window per task, named cc-<task>:
# Claude on the left, a shell on the right.
#   cn <task> [prompt]   new task in the current dir
#   cw <task> [prompt]   new task in its own git worktree (../<repo>-<task>, branch <task>)
#   cr [task]            resume an old conversation (claude --resume) in a new window
#   cs                   pick a Claude session (fzf popup with live preview)   [tmux: M-f]
#   cdone [task]         close a task window (offers to remove its worktree)
# Status per window (● working, ? needs you, ✓ done) comes from Claude hooks ->
# ~/dotfiles/tmux/bin/claude-status.sh.

_CC_BIN=~/dotfiles/tmux/bin

_cc_need_tmux() { [[ -n $TMUX ]] || { echo "cc: not inside tmux" >&2; return 1 } }

# _cc_open <task> <dir> [claude args...]  -> prints the new window id
_cc_open() {
  local task=$1 dir=$2; shift 2
  local win pane
  win=$(tmux new-window -d -P -F '#{window_id}' -n "cc-$task" -c "$dir") || return
  pane=$(tmux display -p -t "$win" '#{pane_id}')
  tmux set -w -t "$win" automatic-rename off \; set -w -t "$win" allow-rename off
  tmux set -p -t "$pane" @cc_role claude
  tmux split-window -h -d -l 40% -t "$pane" -c "$dir"
  tmux send-keys -t "$pane" "claude${@:+ ${(j: :)${(q)@}}}" Enter
  tmux select-window -t "$win"
  print -r -- "$win"
}

cn() {
  _cc_need_tmux || return
  [[ -n $1 ]] || { echo "usage: cn <task> [prompt]" >&2; return 1 }
  local task=$1; shift
  _cc_open "$task" "$PWD" "$@" >/dev/null
}

cw() {
  _cc_need_tmux || return
  [[ -n $1 ]] || { echo "usage: cw <task> [prompt]" >&2; return 1 }
  local task=$1; shift
  local root wt win
  root=$(git rev-parse --show-toplevel 2>/dev/null) || { echo "cw: not in a git repo" >&2; return 1 }
  wt="${root:h}/${root:t}-$task"
  if [[ ! -d $wt ]]; then
    if git -C "$root" show-ref --verify --quiet "refs/heads/$task"; then
      git -C "$root" worktree add "$wt" "$task" || return
    else
      git -C "$root" worktree add -b "$task" "$wt" || return
    fi
  fi
  win=$(_cc_open "$task" "$wt" "$@") || return
  tmux set -w -t "$win" @cc_worktree "$wt"
}

cr() {
  _cc_need_tmux || return
  _cc_open "${1:-resume}" "$PWD" --resume >/dev/null
}

cs() {
  _cc_need_tmux || return
  tmux display-popup -E -w 85% -h 85% "$_CC_BIN/claude-pick.sh"
}

cdone() {
  _cc_need_tmux || return
  local win wt main
  if [[ -n $1 ]]; then
    win=$(tmux list-windows -a -F '#{window_id} #{window_name}' | awk -v n="cc-$1" '$2==n{print $1; exit}')
    [[ -n $win ]] || { echo "cdone: no window cc-$1" >&2; return 1 }
  else
    win=$(tmux display -p '#{window_id}')
  fi
  wt=$(tmux show -wqv -t "$win" @cc_worktree)
  if [[ -n $wt && -d $wt ]]; then
    git -C "$wt" status --short
    if read -q "?Remove worktree $wt (branch is kept)? [y/N] "; then
      echo
      main=$(git -C "$wt" worktree list --porcelain | awk 'NR==1{print $2}')
      cd "$main" && git worktree remove "$wt" || { echo "cdone: worktree not removed (dirty? use git worktree remove --force)" >&2; return 1 }
    else
      echo
    fi
  fi
  tmux kill-window -t "$win"
}
