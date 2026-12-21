-- Installed in the background; a no-op once they are there
require('nvim-treesitter').install({
    'bash', 'c', 'cpp', 'go', 'gomod', 'gosum', 'html', 'json', 'lua',
    'python', 'rust', 'toml', 'vim', 'vimdoc', 'yaml',
})

-- Highlighting and indentation for every filetype that has a parser
vim.api.nvim_create_autocmd('FileType', {
    callback = function(ev)
        local lang = vim.treesitter.language.get_lang(ev.match)
        if not (lang and vim.treesitter.language.add(lang)) then return end
        vim.treesitter.start(ev.buf, lang)
        if vim.treesitter.query.get(lang, 'indents') then
            vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
    end,
})

require('nvim-treesitter-textobjects').setup({
    select = { lookahead = true },
    move = { set_jumps = true },
})

local select = require('nvim-treesitter-textobjects.select')
for keys, query in pairs({
    aa = '@parameter.outer',
    ia = '@parameter.inner',
    af = '@function.outer',
    ['if'] = '@function.inner',
    ac = '@class.outer',
    ic = '@class.inner',
}) do
    vim.keymap.set({ 'x', 'o' }, keys, function() select.select_textobject(query, 'textobjects') end)
end

local move = require('nvim-treesitter-textobjects.move')
for keys, m in pairs({
    [']m'] = { move.goto_next_start, '@function.outer' },
    [']]'] = { move.goto_next_start, '@class.outer' },
    [']M'] = { move.goto_next_end, '@function.outer' },
    [']['] = { move.goto_next_end, '@class.outer' },
    ['[m'] = { move.goto_previous_start, '@function.outer' },
    ['[['] = { move.goto_previous_start, '@class.outer' },
    ['[M'] = { move.goto_previous_end, '@function.outer' },
    ['[]'] = { move.goto_previous_end, '@class.outer' },
}) do
    vim.keymap.set({ 'n', 'x', 'o' }, keys, function() m[1](m[2], 'textobjects') end)
end
