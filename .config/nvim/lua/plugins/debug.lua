require('dapui').setup()
require('dap-go').setup()
-- debugpy is installed by Mason (see lua/lsp/init.lua)
require('dap-python').setup(vim.fn.stdpath('data') .. '/mason/packages/debugpy/venv/bin/python')
