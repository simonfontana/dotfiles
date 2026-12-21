vim.opt.tabstop = 4
vim.opt.softtabstop = 4
vim.opt.shiftwidth = 4
vim.opt.expandtab = true

vim.opt.wrap = false

vim.opt.swapfile = false
vim.opt.backup = false
vim.opt.undofile = true

vim.opt.hlsearch = false

vim.opt.scrolloff = 4
vim.opt.signcolumn = 'yes'
vim.opt.isfname:append('@-@')

vim.opt.updatetime = 250
vim.opt.timeoutlen = 200

vim.opt.colorcolumn = '120'

vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true

-- Share the clipboard with the desktop (wl-copy)
vim.opt.clipboard = 'unnamedplus'

-- neo-tree opens directories instead of netrw
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Show the file in the window title
vim.opt.title = true

-- Diagnostics as text at the end of the line; off by default since 0.11
vim.diagnostic.config({ virtual_text = true })
