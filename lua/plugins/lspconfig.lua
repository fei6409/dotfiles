-- LSP configuration
-- https://github.com/neovim/nvim-lspconfig

--------------------------------------------------------------------------------
-- Server definitions & ignore patterns
--------------------------------------------------------------------------------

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

--------------------------------------------------------------------------------
-- Host & Mason binary discovery
--------------------------------------------------------------------------------

local mason_bin = vim.fn.stdpath('data') .. '/mason/bin'
local needs_mason_path = false
local lsp_enabled = {}
local lsp_missing = {}

for name, spec in pairs(servers) do
    local bin = spec.bin or name
    if vim.fn.executable(bin) == 1 then
        table.insert(lsp_enabled, name)
    elseif vim.fn.executable(mason_bin .. '/' .. bin) == 1 then
        needs_mason_path = true
        table.insert(lsp_enabled, name)
    else
        table.insert(lsp_missing, name)
    end
end

if needs_mason_path then vim.env.PATH = vim.env.PATH .. ':' .. mason_bin end

--------------------------------------------------------------------------------
-- LSP setup helpers
--------------------------------------------------------------------------------

-- Skip starting/attaching LSP on ignored files without changing server root_dir semantics.
local function setup_ignore_filter()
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
end

-- Render inline diagnostic badges and current-line virtual lines.
local function setup_diagnostics()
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
end

-- Map buffer-local LSP keys and enable inlay hints on attach.
local function setup_lsp_attach()
    vim.api.nvim_create_autocmd('LspAttach', {
        group = vim.api.nvim_create_augroup('UserLspConfig', {}),
        callback = function(args)
            -- Default keymaps (Neovim 0.13):
            -- [vim.lsp.buf]
            --   "K"          (n)    |vim.lsp.buf.hover()|
            --   "gO"         (n)    |vim.lsp.buf.document_symbol()|
            --   "gra"        (n,x)  |vim.lsp.buf.code_action()|
            --   "gri"        (n)    |vim.lsp.buf.implementation()|
            --   "grn"        (n)    |vim.lsp.buf.rename()|
            --   "grr"        (n)    |vim.lsp.buf.references()|
            --   "grt"        (n)    |vim.lsp.buf.type_definition()|
            --   "<C-s>"      (i,s)  |vim.lsp.buf.signature_help()|
            --   "an" / "in"  (x,o)  treesitter / |vim.lsp.buf.selection_range()|
            --   "<C-]>"      (n)    LSP definition via 'tagfunc'
            -- [vim.diagnostic]
            --   "[d" / "]d"  (n)    |vim.diagnostic.jump()| prev/next (supports count)
            --   "[D" / "]D"  (n)    |vim.diagnostic.jump()| first/last
            --   "<C-w>d"     (n)    |vim.diagnostic.open_float()| (also <C-w><C-d>)

            local client = vim.lsp.get_client_by_id(args.data.client_id)
            local keyset = vim.keymap.set
            local opts = function(desc) return { buffer = args.buf, silent = true, desc = desc } end

            -- Custom keymaps:
            keyset('n', 'grd', vim.lsp.buf.definition, opts('LSP: Go to definition'))
            keyset('n', 'grD', vim.lsp.buf.declaration, opts('LSP: Go to declaration'))
            keyset('n', 'grci', vim.lsp.buf.incoming_calls, opts('LSP: Incoming calls'))
            keyset('n', 'grco', vim.lsp.buf.outgoing_calls, opts('LSP: Outgoing calls'))

            if client and client:supports_method('textDocument/inlayHint', args.buf) then
                vim.lsp.inlay_hint.enable(true, { bufnr = args.buf })
                keyset('n', 'grh', function()
                    local is_enabled = vim.lsp.inlay_hint.is_enabled { bufnr = args.buf }
                    vim.lsp.inlay_hint.enable(not is_enabled, { bufnr = args.buf })
                end, opts('LSP: Toggle inlay hints'))
            end
        end,
    })
end

--------------------------------------------------------------------------------
-- Plugin specs
--------------------------------------------------------------------------------

return {
    {
        'mason-org/mason.nvim',
        cmd = { 'Mason', 'MasonInstall', 'MasonUpdate', 'MasonUninstall', 'MasonLog' },
        opts = { PATH = 'append' },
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
            setup_ignore_filter()

            -- Apply custom configs to servers.
            for name, spec in pairs(servers) do
                if spec.config then vim.lsp.config(name, spec.config) end
            end

            -- Enable servers available on host or Mason.
            vim.lsp.enable(lsp_enabled)

            setup_diagnostics()
            setup_lsp_attach()
        end,
    },
}
