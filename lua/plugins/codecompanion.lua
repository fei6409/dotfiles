-- Generic LLM support
-- https://github.com/olimorris/codecompanion.nvim

local has_gemini = (os.getenv('LOCAL_GEMINI_API_KEY') or '') ~= '' and (os.getenv('LOCAL_GEMINI_URL') or '') ~= ''
local xdg_config = os.getenv('XDG_CONFIG_HOME')
local copilot_dir = (xdg_config and xdg_config ~= '' and xdg_config or vim.fn.expand('~/.config')) .. '/github-copilot'
local has_copilot_auth = vim.uv.fs_stat(copilot_dir .. '/apps.json') ~= nil
    or vim.uv.fs_stat(copilot_dir .. '/hosts.json') ~= nil

local codecompanion = {
    'olimorris/codecompanion.nvim',
    dependencies = {
        'nvim-lua/plenary.nvim',
        'nvim-treesitter/nvim-treesitter',
    },
    cmd = { 'CodeCompanion', 'CodeCompanionChat', 'CodeCompanionActions' },
    version = '^19.0.0',
    keys = {
        {
            '<leader>cp',
            '<cmd>CodeCompanionActions<cr>',
            mode = { 'n', 'v' },
            desc = 'CodeCompanion: Open Action Palette',
        },
        {
            '<leader>cc',
            '<cmd>CodeCompanionChat Toggle<cr>',
            mode = { 'n', 'v' },
            desc = 'CodeCompanion: Toggle Chat',
        },
    },
    config = function()
        local adapter = has_gemini and 'gemini' or 'copilot'

        if adapter == 'copilot' and not has_copilot_auth then
            vim.notify('GitHub Copilot is not authenticated. Run :Copilot auth', vim.log.levels.WARN)
        end

        return require('codecompanion').setup {
            interactions = {
                chat = {
                    adapter = adapter,
                    tools = { opts = { default_tools = { 'agent' } } },
                },
                inline = { adapter = adapter },
                cmd = { adapter = adapter },
            },
            adapters = {
                http = {
                    gemini = function()
                        return require('codecompanion.adapters').extend('gemini', {
                            env = {
                                -- read pd-ai-key from envvar
                                api_key = 'LOCAL_GEMINI_API_KEY',
                                url = 'LOCAL_GEMINI_URL',
                            },
                            schema = {
                                model = { default = 'gemini-3-flash-preview' },
                            },
                        })
                    end,
                },
            },
            rules = {
                gemini = {
                    description = 'Common Gemini Markdown files',
                    files = {
                        '~/.gemini/GEMINI.md',
                        '~/.gemini/BEHAVIOR.md',
                        '~/.gemini/EXPERTISE.md',
                        '~/.gemini/WORKFLOW.md',
                    },
                },
                opts = { chat = { autoload = { 'default', 'gemini' } } },
            },
            display = {
                chat = {
                    window = {
                        position = 'right',
                    },
                    auto_scroll = true,
                    show_settings = true,
                },
            },
        }
    end,
}

-- Only include copilot.lua on machines that need Copilot fallback and lack auth.
if not has_gemini and not has_copilot_auth then
    return {
        codecompanion,
        {
            'zbirenbaum/copilot.lua',
            cmd = { 'Copilot' },
            opts = {
                suggestion = { auto_trigger = false },
            },
        },
    }
end

return codecompanion
