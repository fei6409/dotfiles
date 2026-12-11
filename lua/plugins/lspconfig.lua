-- LSP configuration
-- https://github.com/neovim/nvim-lspconfig

---@class LspSpec
---@field bin? string Binary name if different from LSP server name.
---@field config? table Additional LSP settings passed to vim.lsp.config.

---@type table<string, LspSpec>
local servers = {
    bashls = {
        bin = 'bash-language-server',
        config = {
            filetypes = { 'sh', 'zsh', 'bash' },
            settings = {
                bashIde = {
                    -- Ignore SC2034: foo appears unused. Verify it or export it.
                    shellcheckArguments = '-e SC2034,',
                },
            },
        },
    },
    clangd = {
        bin = 'clangd',
        config = {
            cmd = {
                'clangd',
                '--clang-tidy',
                '--background-index',
                '--completion-style=detailed',
            },
        },
    },
    lua_ls = {
        bin = 'lua-language-server',
    },
    ruff = {
        bin = 'ruff',
    },
    rust_analyzer = {
        bin = 'rust-analyzer',
    },
    typos_lsp = {
        bin = 'typos-lsp',
        config = {
            root_markers = { 'typos.toml', '_typos.toml', '.typos.toml' },
            init_options = {
                diagnosticSeverity = 'Hint',
            },
        },
    },
    yamlls = {
        bin = 'yaml-language-server',
    },
}

-- Glob patterns that skip LSP attach.
-- e.g. '.zsh_history', '*.min.js', '~/.cache/**', '**/dir/file.sh'
local ignored_files = {
    '.zsh_history',
}

-- Collect servers available on host vs missing
local lsp_enabled = {}
local lsp_missing = {}

for name, spec in pairs(servers) do
    local bin = spec.bin or name
    if vim.fn.executable(bin) == 1 then
        table.insert(lsp_enabled, name)
    else
        table.insert(lsp_missing, name)
    end
end

return {
    {
        'mason-org/mason.nvim',
        cmd = { 'Mason', 'MasonInstall', 'MasonUpdate', 'MasonUninstall', 'MasonLog' },
        opts = {},
    },
    {
        'mason-org/mason-lspconfig.nvim',
        cond = #lsp_missing > 0,
        event = 'VeryLazy',
        dependencies = {
            'mason-org/mason.nvim',
            'neovim/nvim-lspconfig',
        },
        opts = {
            ensure_installed = lsp_missing,
            automatic_enable = true,
        },
    },
    {
        'neovim/nvim-lspconfig',
        dependencies = {
            'saghen/blink.cmp',
        },
        event = { 'BufReadPre', 'BufNewFile' },
        config = function()
            -- Skip starting/attaching LSP on ignored files without changing server root_dir semantics.
            local ignored_globs = vim.tbl_map(
                function(pat) return vim.glob.to_lpeg(vim.startswith(pat, '~/') and vim.fs.normalize(pat) or pat) end,
                ignored_files
            )
            local function is_lsp_ignored(bufnr)
                if not vim.api.nvim_buf_is_valid(bufnr) then return false end
                local path = vim.api.nvim_buf_get_name(bufnr)
                if path == '' then return false end
                local name = vim.fs.basename(path)
                return vim.iter(ignored_globs):any(function(g) return g:match(path) or g:match(name) end)
            end
            local orig_lsp_start = vim.lsp.start
            ---@diagnostic disable-next-line: duplicate-set-field
            vim.lsp.start = function(config, opts)
                if not (opts and opts.attach == false) and is_lsp_ignored(opts and opts.bufnr or 0) then return nil end
                return orig_lsp_start(config, opts)
            end

            -- Apply custom configs to servers.
            for name, spec in pairs(servers) do
                if spec.config then vim.lsp.config(name, spec.config) end
            end

            -- Enable only servers available on host.
            vim.lsp.enable(lsp_enabled)

            -- Render inline badges and current-line virtual lines only for WARN+ diagnostics.
            vim.diagnostic.config {
                severity_sort = true,
                virtual_text = {
                    current_line = false,
                    severity = { min = vim.diagnostic.severity.HINT },
                    format = function(d) return d.code and string.format('[%s]', d.code) or '' end,
                },
                virtual_lines = {
                    current_line = true,
                    severity = { min = vim.diagnostic.severity.WARN },
                    format = function(d) return d.code and string.format('[%s] %s', d.code, d.message) or d.message end,
                },
            }

            -- Use LspAttach autocommand to map keys after the language server attaches to the buffer.
            vim.api.nvim_create_autocmd('LspAttach', {
                group = vim.api.nvim_create_augroup('UserLspConfig', {}),
                callback = function(args)
                    -- Default keymaps:
                    -- "grn"  (Normal)         |vim.lsp.buf.rename()|
                    -- "gra"  (Normal/Visual)  |vim.lsp.buf.code_action()|
                    -- "grr"  (Normal)         |vim.lsp.buf.references()|
                    -- "gri"  (Normal)         |vim.lsp.buf.implementation()|
                    -- "gO"   (Normal)         |vim.lsp.buf.document_symbol()|
                    -- "[d"   (Normal)         |vim.diagnostic.jump({ count = -1 })|
                    -- "]d"   (Normal)         |vim.diagnostic.jump({ count = 1 })|
                    -- "gd"   (Normal)         Go to local definition
                    -- "gD"   (Normal)         Go to global definition
                    -- "K"    (Normal)         |vim.lsp.buf.hover()|
                    -- <C-s>  (Insert)         |vim.lsp.buf.signature_help()|

                    local client = vim.lsp.get_client_by_id(args.data.client_id)
                    local keyset = vim.keymap.set
                    local opts = function(desc) return { buffer = args.buf, silent = true, desc = desc } end

                    -- Custom keymaps:
                    keyset('n', 'gk', vim.diagnostic.open_float, opts('LSP: Show line diagnostics'))
                    keyset('n', 'grd', vim.lsp.buf.definition, opts('LSP: Go to definition'))
                    keyset('n', 'grt', vim.lsp.buf.type_definition, opts('LSP: Go to type definition'))

                    if client and client:supports_method('textDocument/inlayHint', args.buf) then
                        vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
                        keyset('n', 'grh', function()
                            local is_enabled = vim.lsp.inlay_hint.is_enabled { bufnr = args.buf }
                            vim.lsp.inlay_hint.enable(not is_enabled, { bufnr = args.buf })
                        end, opts('LSP: Toggle inlay hints'))
                    end

                    -- Opt out of 'formatexpr'
                    vim.bo[args.buf].formatexpr = nil
                end,
            })
        end,
    },
}
