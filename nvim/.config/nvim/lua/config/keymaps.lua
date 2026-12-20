-- leader must be set before lazy.nvim loads plugins
vim.g.mapleader = ' '
vim.g.maplocalleader = ' '

local map = vim.keymap.set -- noremap + silent-friendly by default

map('n', '<Space>', '<Nop>')

-- buffer navigation (<S-x> is defined in plugins/snacks.lua)
map('n', '<leader><Tab>', '<cmd>b#<cr>', { desc = 'Alternate buffer' })
map('n', '<S-l>', '<cmd>bnext<cr>', { desc = 'Next buffer' })
map('n', '<S-h>', '<cmd>bprevious<cr>', { desc = 'Previous buffer' })

map('n', '<leader>sp', '<cmd>vsplit<cr>', { desc = 'Vertical split' })
map('n', '<leader>w', '<cmd>w<cr>', { desc = 'Write' })
map('n', '<leader>q', '<cmd>q!<cr>', { desc = 'Quit' })
-- <C-h/j/k/l> window moves come from vim-tmux-navigator

-- comment toggling with the built-in `gc` (Comment.nvim no longer needed).
-- Terminals send <C-/> as either <C-/> or <C-_>.
for _, lhs in ipairs({ '<C-/>', '<C-_>' }) do
  map('n', lhs, 'gcc', { remap = true, desc = 'Toggle comment' })
  map('x', lhs, 'gc', { remap = true, desc = 'Toggle comment' })
end

-- send an @file#Lx-y reference to the Claude pane in this tmux window, then focus it
local function claude_ref()
  if not vim.env.TMUX then return vim.notify('claude: not in tmux', vim.log.levels.WARN) end
  local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), ':.')
  local ref = '@' .. path
  local mode = vim.fn.mode()
  if mode == 'v' or mode == 'V' or mode == '\22' then
    local s, e = vim.fn.line('v'), vim.fn.line('.')
    if s > e then s, e = e, s end
    ref = ref .. '#L' .. s .. (e ~= s and ('-' .. e) or '')
    vim.api.nvim_feedkeys(vim.api.nvim_replace_termcodes('<Esc>', true, false, true), 'n', false)
  end
  local out = vim.fn.system({ 'tmux', 'list-panes', '-t', vim.env.TMUX_PANE,
    '-f', '#{==:#{@cc_role},claude}', '-F', '#{pane_id}' })
  local pane = out:match('%%%d+')
  if not pane then return vim.notify('claude: no Claude pane in this window', vim.log.levels.WARN) end
  vim.fn.system({ 'tmux', 'send-keys', '-t', pane, '-l', ref .. ' ' })
  vim.fn.system({ 'tmux', 'select-pane', '-t', pane })
end
vim.keymap.set({ 'n', 'x' }, '<leader>cc', claude_ref, { desc = 'Send file/lines to Claude pane' })

map('x', '<', '<gv')
map('x', '>', '>gv')
