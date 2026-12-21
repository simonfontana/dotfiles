-- basedpyright gives the hover docs; ruff's would duplicate them
vim.api.nvim_create_autocmd('LspAttach', {
    callback = function(ev)
        local client = vim.lsp.get_client_by_id(ev.data.client_id)
        if client and client.name == 'ruff' then
            client.server_capabilities.hoverProvider = false
        end
    end,
})
