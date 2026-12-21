local gh = function(repo) return 'https://github.com/' .. repo end

-- Build steps, run by vim.pack after a plugin is installed or updated
vim.api.nvim_create_autocmd('PackChanged', {
    callback = function(ev)
        local name, kind = ev.data.spec.name, ev.data.kind
        if kind ~= 'install' and kind ~= 'update' then return end
        if name == 'telescope-fzf-native.nvim' then
            vim.system({ 'make' }, { cwd = ev.data.path }):wait()
        elseif name == 'nvim-treesitter' and kind == 'update' then
            if not ev.data.active then vim.cmd.packadd('nvim-treesitter') end
            vim.cmd('TSUpdate')
        end
    end,
})

vim.pack.add({
    { src = gh('catppuccin/nvim'), name = 'catppuccin' },
    gh('nvim-lua/plenary.nvim'),
    gh('nvim-tree/nvim-web-devicons'),
    gh('nvim-lualine/lualine.nvim'),
    gh('folke/which-key.nvim'),

    -- navigation
    gh('MunifTanjim/nui.nvim'),
    gh('s1n7ax/nvim-window-picker'),
    gh('nvim-neo-tree/neo-tree.nvim'),
    { src = gh('nvim-telescope/telescope.nvim'), version = 'v0.2.1' },
    gh('nvim-telescope/telescope-fzf-native.nvim'),
    gh('stevearc/aerial.nvim'),

    -- treesitter
    gh('nvim-treesitter/nvim-treesitter'),
    gh('nvim-treesitter/nvim-treesitter-textobjects'),

    -- editing
    { src = gh('saghen/blink.cmp'), version = vim.version.range('1.*') },
    { src = gh('altermo/ultimate-autopair.nvim'), version = 'v0.6' },
    gh('lewis6991/gitsigns.nvim'),
    gh('OXY2DEV/markview.nvim'),

    -- language servers
    gh('neovim/nvim-lspconfig'),
    gh('mason-org/mason.nvim'),
    gh('mason-org/mason-lspconfig.nvim'),
    gh('folke/lazydev.nvim'),

    -- debugging and tests
    gh('mfussenegger/nvim-dap'),
    gh('nvim-neotest/nvim-nio'),
    gh('rcarriga/nvim-dap-ui'),
    gh('leoluz/nvim-dap-go'),
    gh('mfussenegger/nvim-dap-python'),
    gh('nvim-neotest/neotest'),
    gh('fredrikaverpil/neotest-golang'),
    gh('nvim-neotest/neotest-python'),
}, { confirm = false })

require('plugins.ui')
require('plugins.navigation')
require('plugins.treesitter')
require('plugins.editing')
require('plugins.debug')
require('plugins.test')
