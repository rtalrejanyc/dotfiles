local group = vim.api.nvim_create_augroup('user_config', { clear = true })

-- notes: soft-wrap at word boundaries; j/k move by screen line
vim.api.nvim_create_autocmd('FileType', {
    group = group,
    pattern = { 'markdown', 'text' },
    callback = function(args)
        vim.wo.wrap = true
        vim.wo.linebreak = true
        vim.wo.breakindent = true
        vim.keymap.set({ 'n', 'x' }, 'j', "v:count ? 'j' : 'gj'", { buffer = args.buf, expr = true })
        vim.keymap.set({ 'n', 'x' }, 'k', "v:count ? 'k' : 'gk'", { buffer = args.buf, expr = true })
    end,
})

vim.api.nvim_create_autocmd('TextYankPost', {
    group = group,
    callback = function() vim.hl.on_yank() end,
})
