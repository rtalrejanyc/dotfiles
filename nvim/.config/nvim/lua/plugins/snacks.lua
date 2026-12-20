-- File picker, explorer and buffer delete. Loaded on first keypress.
return {
    'folke/snacks.nvim',
    lazy = true,
    opts = {
        picker = { enabled = true },
        explorer = { enabled = true },
    },
    keys = {
        { '<leader>f', function() Snacks.picker.files() end, desc = 'Find file' },
        { '<leader>b', function() Snacks.picker.buffers() end, desc = 'Buffers' },
        { '<leader>/', function() Snacks.picker.grep() end, desc = 'Grep' },
        { '<leader>r', function() Snacks.picker.recent() end, desc = 'Recent files' },
        { '<leader>e', function() Snacks.explorer() end, desc = 'Explorer' },
        { '<S-x>', function() Snacks.bufdelete() end, desc = 'Delete buffer' },
    },
}
