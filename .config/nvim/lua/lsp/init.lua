-- Neovim's API and the plugins' types for lua_ls
require('lazydev').setup({
    library = {
        { path = '${3rd}/luv/library', words = { 'vim%.uv' } },
    },
})

require('lsp.gopls')
require('lsp.ruff')

require('mason').setup()
-- Enables every language server Mason has installed
require('mason-lspconfig').setup()

-- Everything Mason installs, by Mason's package names. Done here rather
-- than with mason-lspconfig's ensure_installed, which skips headless runs.
local packages = {
    'basedpyright', 'golangci-lint-langserver', 'gopls', 'lua-language-server', 'ruff', 'rust-analyzer',
    'debugpy', 'delve', 'golangci-lint',
}
local registry = require('mason-registry')
registry.refresh(function()
    for _, name in ipairs(packages) do
        local pkg = registry.get_package(name)
        if not pkg:is_installed() and not pkg:is_installing() then pkg:install() end
    end
end)

vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(ev)
        local buf = ev.buf
        local map = function(keys, fn)
            -- nowait: don't wait to see if gr is the start of grn, grr and so on
            vim.keymap.set('n', keys, fn, { buffer = buf, nowait = true })
        end
        map('gd', vim.lsp.buf.definition)
        map('gD', vim.lsp.buf.declaration)
        map('gi', vim.lsp.buf.implementation)
        map('go', vim.lsp.buf.type_definition)
        map('gr', vim.lsp.buf.references)
        map('gs', vim.lsp.buf.signature_help)
        map('gl', vim.diagnostic.open_float)

        -- Highlight other uses of the word under the cursor
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client:supports_method('textDocument/documentHighlight', buf) then
            local group = vim.api.nvim_create_augroup('LspHighlight' .. buf, { clear = false })
            vim.api.nvim_clear_autocmds({ group = group, buffer = buf })
            vim.api.nvim_create_autocmd({ 'CursorHold', 'CursorHoldI' }, {
                group = group, buffer = buf, callback = vim.lsp.buf.document_highlight,
            })
            vim.api.nvim_create_autocmd({ 'CursorMoved', 'CursorMovedI' }, {
                group = group, buffer = buf, callback = vim.lsp.buf.clear_references,
            })
        end
    end,
})
