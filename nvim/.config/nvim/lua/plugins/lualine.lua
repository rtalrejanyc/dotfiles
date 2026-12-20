return {
    'nvim-lualine/lualine.nvim',
    event = 'VeryLazy', -- after first screen draw
    dependencies = { 'nvim-tree/nvim-web-devicons' },
    opts = {
        options = { theme = 'onedark_vivid' },
    },
}
