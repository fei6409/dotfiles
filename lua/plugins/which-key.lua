-- Neovim keymap lookup
-- https://github.com/folke/which-key.nvim
return {
    'folke/which-key.nvim',
    event = 'VeryLazy',
    opts = {
        preset = 'modern',
        spec = {
            { '<leader>c', group = 'CodeCompanion', mode = { 'n', 'v' } },
            { '<leader>h', group = 'Git Hunk' },
            { '<leader>m', group = 'Markdown' },
            { '<leader>s', group = 'Search', mode = { 'n', 'x' } },
            { '<leader>sl', group = 'Search LSP' },
            { 'gr', group = 'LSP', mode = { 'n', 'x' } },
            { 'grc', group = 'LSP Calls' },
            { 'gs', group = 'Surround', mode = { 'n', 'v' } },
            { 'gsa', desc = 'Surround: Add', mode = { 'n', 'v' } },
            { 'gsd', desc = 'Surround: Delete' },
            { 'gsr', desc = 'Surround: Replace' },
            { 'gsf', desc = 'Surround: Find right' },
            { 'gsF', desc = 'Surround: Find left' },
            { 'gsh', desc = 'Surround: Highlight' },
            { 'gsn', desc = 'Surround: Update n_lines' },
        },
    },
    keys = {
        {
            '<leader>?',
            function() require('which-key').show { global = false } end,
            desc = 'which-key: Buffer Local Keymaps',
        },
    },
}
