vim.cmd.colorscheme('catppuccin-mocha')

require('which-key').setup({})

require('lualine').setup({
    options = {
        section_separators = { left = '', right = '' },
    },
    sections = {
        lualine_a = { 'mode' },
        lualine_b = { 'branch', 'diff', 'diagnostics' },
        lualine_c = {
            { 'filename', separator = '' },
            { 'filetype', icon_only = true, padding = { left = 0, right = 1 } },
        },
        lualine_x = {
            { 'fileformat', separator = '' },
            'encoding',
        },
        lualine_y = { 'progress' },
        lualine_z = { 'selectioncount', 'location' },
    },
})
