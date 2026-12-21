-- neotest's diagnostics on one line
vim.diagnostic.config({
    virtual_text = {
        format = function(diagnostic)
            return (diagnostic.message:gsub('%s+', ' '):gsub('^%s+', ''))
        end,
    },
}, vim.api.nvim_create_namespace('neotest'))

require('neotest').setup({
    adapters = {
        require('neotest-golang')({ go_test_args = { '-v', '-count=1', '-timeout=60s' } }),
        require('neotest-python'),
    },
})
