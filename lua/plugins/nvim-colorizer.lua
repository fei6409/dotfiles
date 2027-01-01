-- Highlight color code
-- https://github.com/catgoose/nvim-colorizer.lua
local filetypes = {
    'css',
    'html',
    'log',
    'lua',
    'markdown',
    'sh',
    'text',
    'vim',
    'zsh',
}

return {
    'catgoose/nvim-colorizer.lua',
    ft = filetypes,
    opts = {
        filetypes = filetypes,
        user_default_options = {
            xterm = true,
        },
    },
}
