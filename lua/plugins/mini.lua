-- Collection of independent mini.nvim modules
-- https://github.com/nvim-mini/mini.nvim
return {
    -- Remove buffers while preserving window layout
    {
        'nvim-mini/mini.bufremove',
        keys = {
            {
                '<leader>q',
                function() require('mini.bufremove').wipeout(0) end,
                desc = 'Close current buffer',
            },
        },
        opts = {},
    },

    -- Auto-highlight other uses of the word under the cursor
    {
        'nvim-mini/mini.cursorword',
        event = 'VeryLazy',
        opts = {},
    },

    -- Notifications and LSP progress messages
    {
        'nvim-mini/mini.notify',
        opts = {},
    },

    -- Autopairs (parenthesis, quotes, etc.)
    {
        'nvim-mini/mini.pairs',
        event = 'InsertEnter',
        opts = {},
    },

    -- Split/join code blocks and arrays etc.
    {
        'nvim-mini/mini.splitjoin',
        event = 'VeryLazy',
        opts = {
            mappings = {
                toggle = '<leader>sj',
                split = '',
                join = '',
            },
        },
    },

    -- Surrounding actions (parenthesis, quotes, etc.)
    {
        'nvim-mini/mini.surround',
        event = 'VeryLazy',
        opts = {
            mappings = {
                add = 'gsa',
                delete = 'gsd',
                replace = 'gsr',
                find = 'gsf',
                find_left = 'gsF',
                highlight = 'gsh',
                update_n_lines = 'gsn',
            },
        },
    },
}
