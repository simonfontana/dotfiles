require('blink.cmp').setup({
    keymap = {
        preset = 'default',
        -- Enter accepts only an item you moved to; otherwise a new line
        ['<CR>'] = { 'accept', 'fallback' },
        ['<C-j>'] = { 'select_next', 'fallback' },
        ['<C-k>'] = { 'select_prev', 'fallback' },
        ['<C-u>'] = { 'scroll_documentation_up', 'fallback' },
        ['<C-d>'] = { 'scroll_documentation_down', 'fallback' },
    },
    completion = {
        list = { selection = { preselect = false } },
        documentation = { auto_show = true },
    },
    signature = { enabled = true },
    sources = {
        default = { 'lazydev', 'lsp', 'path', 'snippets', 'buffer' },
        providers = {
            lazydev = { name = 'LazyDev', module = 'lazydev.integrations.blink', score_offset = 100 },
            buffer = { min_keyword_length = 3 },
        },
    },
})

require('ultimate-autopair').setup({})

require('gitsigns').setup()

require('markview').setup({})
