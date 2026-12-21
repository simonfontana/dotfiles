local map = function(mode, keys, action, desc)
    vim.keymap.set(mode, keys, action, { silent = true, desc = desc })
end

-- Move the line or selection up and down, as in VS Code
map('n', '<A-j>', ':m .+1<CR>==')
map('n', '<A-k>', ':m .-2<CR>==')
map('i', '<A-j>', '<Esc>:m .+1<CR>==gi')
map('i', '<A-k>', '<Esc>:m .-2<CR>==gi')
map('x', '<A-j>', ":m '>+1<CR>gv=gv")
map('x', '<A-k>', ":m '<-2<CR>gv=gv")

-- Move between windows. This takes over Ctrl+L, which by default also
-- clears multiple cursors and redraws the screen.
map('n', '<C-h>', '<C-w>h')
map('n', '<C-j>', '<C-w>j')
map('n', '<C-k>', '<C-w>k')
map('n', '<C-l>', '<C-w>l')

-- Resize windows
map('n', '<C-Up>', ':resize -2<CR>')
map('n', '<C-Down>', ':resize +2<CR>')
map('n', '<C-Left>', ':vertical resize -2<CR>')
map('n', '<C-Right>', ':vertical resize +2<CR>')

-- Keep the selection when indenting
map('x', '<', '<gv')
map('x', '>', '>gv')

-- Debugger
map('n', '<F1>', '<cmd>DapStepOver<CR>', 'Step over')
map('n', '<F2>', '<cmd>DapStepInto<CR>', 'Step into')
map('n', '<F3>', '<cmd>DapStepOut<CR>', 'Step out')
map('n', '<F4>', function() require('dapui').toggle() end, 'Debugger window')
map('n', '<F5>', '<cmd>DapToggleBreakpoint<CR>', 'Breakpoint')
map('n', '<F9>', '<cmd>DapContinue<CR>', 'Continue')

-- Leader keys, shown by which-key
local gitsigns = require('gitsigns')
local neotest = require('neotest')
local builtin = require('telescope.builtin')

require('which-key').add({
    { '<leader>a', '<cmd>AerialToggle<CR>', desc = 'Aerial' },
    { '<leader>e', '<cmd>Neotree toggle reveal<CR>', desc = 'Explorer' },
    { '<leader>q', '<cmd>confirm q<CR>', desc = 'Quit' },
    { '<leader>w', '<cmd>w!<CR>', desc = 'Save' },
    { '<leader>/', 'gcc', desc = 'Comment line', remap = true },
    { '<leader>/', 'gc', desc = 'Comment selection', mode = 'x', remap = true },

    { '<leader>d', group = 'Debug' },
    { '<leader>db', '<cmd>DapToggleBreakpoint<CR>', desc = 'Breakpoint' },
    { '<leader>dc', '<cmd>DapContinue<CR>', desc = 'Continue' },
    { '<leader>di', '<cmd>DapStepInto<CR>', desc = 'Step into' },
    { '<leader>do', '<cmd>DapStepOver<CR>', desc = 'Step over' },
    { '<leader>du', '<cmd>DapStepOut<CR>', desc = 'Step out' },
    { '<leader>dl', function() require('dap-go').debug_last_test() end, desc = 'Debug last test (Go)' },
    { '<leader>dr', function() require('dapui').open({ reset = true }) end, desc = 'Reset window' },
    { '<leader>dw', function() require('dapui').toggle() end, desc = 'Toggle window' },
    { '<leader>dh', function() require('dap.ui.widgets').hover() end, desc = 'Hover', mode = { 'n', 'x' } },
    { '<leader>dj', function() require('dap.ui.widgets').preview() end, desc = 'Preview', mode = { 'n', 'x' } },

    { '<leader>f', group = 'Find' },
    { '<leader>fb', function() builtin.buffers({ previewer = false }) end, desc = 'Buffers' },
    { '<leader>fC', builtin.commands, desc = 'Commands' },
    { '<leader>fd', builtin.find_files, desc = 'Files in cwd' },
    { '<leader>ff', builtin.git_files, desc = 'Files in project' },
    { '<leader>fg', builtin.live_grep, desc = 'Grep' },
    { '<leader>fr', builtin.resume, desc = 'Resume search' },
    { '<leader>fR', builtin.oldfiles, desc = 'Recent files' },
    { '<leader>fw', builtin.grep_string, desc = 'Word under cursor' },

    { '<leader>g', group = 'Git' },
    { '<leader>gb', function() gitsigns.blame_line({ full = true }) end, desc = 'Blame' },
    { '<leader>gd', gitsigns.preview_hunk_inline, desc = 'Show deleted lines' },
    { '<leader>gD', gitsigns.diffthis, desc = 'Diff' },
    { '<leader>gp', gitsigns.preview_hunk, desc = 'Preview hunk' },
    { '<leader>gr', gitsigns.reset_hunk, desc = 'Reset hunk' },
    { '<leader>gs', gitsigns.stage_hunk, desc = 'Stage hunk' },

    { '<leader>l', group = 'LSP', mode = { 'n', 'x' } },
    { '<leader>la', vim.lsp.buf.code_action, desc = 'Code action', mode = { 'n', 'x' } },
    { '<leader>lf', function() vim.lsp.buf.format({ async = true }) end, desc = 'Format', mode = { 'n', 'x' } },
    { '<leader>lh', vim.lsp.buf.hover, desc = 'Hover documentation' },
    { '<leader>li', '<cmd>checkhealth vim.lsp<CR>', desc = 'Info' },
    { '<leader>lr', vim.lsp.buf.rename, desc = 'Rename' },
    { '<leader>ls', vim.lsp.buf.signature_help, desc = 'Signature' },

    { '<leader>t', group = 'Test' },
    { '<leader>td', function() require('dap-go').debug_test() end, desc = 'Debug nearest test (Go)' },
    { '<leader>tD', function() neotest.run.run({ strategy = 'dap' }) end, desc = 'Debug nearest test' },
    { '<leader>tf', function() neotest.run.run(vim.fn.expand('%')) end, desc = 'Run tests in file' },
    { '<leader>tr', function() neotest.output_panel.open() end, desc = 'Test output' },
    { '<leader>ts', function() neotest.summary.toggle() end, desc = 'Summary window' },
    { '<leader>tt', function() neotest.run.run() end, desc = 'Run nearest test' },
    { '<leader>tw', function() neotest.watch.toggle() end, desc = 'Toggle watch' },
})
