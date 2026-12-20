# completion (-C: reuse the cached dump, skip the security check)
autoload -Uz compinit && compinit -C
zstyle ':completion:*' matcher-list 'm:{a-z}={A-Z}' # case-insensitive
zstyle ':completion:*' menu select

# Catppuccin Mocha colors for zsh-syntax-highlighting (must come before it loads)
source ~/dotfiles/zsh/catppuccin_mocha-zsh-syntax-highlighting.zsh

source /opt/homebrew/opt/antidote/share/antidote/antidote.zsh
antidote load ${ZDOTDIR:-$HOME}/.zsh_plugins.txt

# history, shared across tmux panes
HISTFILE=~/.zsh_history
HISTSIZE=50000
SAVEHIST=50000
setopt share_history hist_ignore_all_dups hist_ignore_space hist_reduce_blanks

# vi mode
bindkey -v
KEYTIMEOUT=1 # no delay after Esc
bindkey "^H" backward-delete-char
bindkey "^?" backward-delete-char

# history-substring-search: type a prefix, then Up/Down (or k/j in normal mode)
bindkey '^[[A' history-substring-search-up
bindkey '^[[B' history-substring-search-down
bindkey -M vicmd 'k' history-substring-search-up
bindkey -M vicmd 'j' history-substring-search-down

# Catppuccin Mocha for tools with their own themes
export BAT_THEME='Catppuccin Mocha'
export EZA_CONFIG_DIR=~/.config/eza # theme.yml (eza looks in ~/Library on macOS otherwise)

# aliases
alias grep='grep -E'
alias ls='eza --icons=auto'
alias la='eza -la --classify --sort=modified --git --icons=auto' # newest at bottom, like ls -latr
alias lt='eza --tree --level=2 --icons=auto'
alias top='btop'
alias rm='rm -i'
alias vd='vimdiff'
alias c='bat --paging=never'
alias l='less'
alias h='head'
alias t='tail'
alias vim='nvim'
alias v='vim'

# git
alias gits='git status'
alias gitl='git log'
alias gitd='git diff'
alias gitds='git diff --staged'
alias gita='git add'
alias gitaa='git add -A'
alias gitc='git commit'
alias gitcm='git commit -m'
alias gitp='git push'
alias gitpl='git pull'
alias gitb='git branch'
alias gitco='git checkout'
alias gitst='git stash'

# fzf (Homebrew): Ctrl-T files, Ctrl-R history, Alt-C cd
export FZF_DEFAULT_OPTS="--tmux 80% \
--color=bg+:#313244,bg:#1E1E2E,spinner:#F5E0DC,hl:#F38BA8 \
--color=fg:#CDD6F4,header:#F38BA8,info:#CBA6F7,pointer:#F5E0DC \
--color=marker:#B4BEFE,fg+:#CDD6F4,prompt:#CBA6F7,hl+:#F38BA8 \
--color=selected-bg:#45475A,border:#6C7086,label:#CDD6F4" # Catppuccin Mocha
export FZF_DEFAULT_COMMAND='fd --type f --hidden --exclude .git'
export FZF_CTRL_T_COMMAND=$FZF_DEFAULT_COMMAND
export FZF_CTRL_T_OPTS="--preview 'bat --color=always --style=numbers --line-range=:200 {}'"
export FZF_ALT_C_COMMAND='fd --type d --hidden --exclude .git'
source <(fzf --zsh)

# ~/.local/bin is added in ~/.zshenv
export PATH="/Library/TeX/texbin:$PATH"

# pager: Homebrew less. -R colors, -F quit if one screen, -i smart-case search,
# -M position in prompt, -j.3 keep matches off the top edge, mouse wheel scrolling
export PAGER=less
export LESS='-R -F -i -M -j.3 --mouse --wheel-lines=3 --use-color'
export MANPAGER="sh -c 'col -bx | bat -l man -p'" # colored man pages (still less underneath)
export MANROFFOPT='-c'

# claude code + tmux helpers (cn, cw, cr, cs, cdone)
export EDITOR=nvim
source ~/dotfiles/zsh/claude.zsh
