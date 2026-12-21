-- neo-tree needs no setup call; <leader>e opens it

local telescope = require('telescope')
telescope.setup({
    defaults = {
        layout_config = {
            -- can't be 1.0; https://github.com/nvim-telescope/telescope.nvim/issues/2508
            width = 0.99,
        },
    },
})
-- Built by make on install (see init.lua); without it Telescope still works
pcall(telescope.load_extension, 'fzf')

require('aerial').setup({
    on_attach = function(bufnr)
        -- Jump to the previous or next symbol
        vim.keymap.set('n', '{', '<cmd>AerialPrev<CR>', { buffer = bufnr })
        vim.keymap.set('n', '}', '<cmd>AerialNext<CR>', { buffer = bufnr })
    end,
})
