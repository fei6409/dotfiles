-- Neovim tree-sitter interface and highlighting
-- https://github.com/nvim-treesitter/nvim-treesitter
return {
    'nvim-treesitter/nvim-treesitter',
    build = ':TSUpdate',
    branch = 'main',
    lazy = false,
    config = function()
        -- filetype -> parser name
        local languages = {
            bash = 'bash',
            bp = 'bp',
            c = 'c',
            cpp = 'cpp',
            dts = 'devicetree',
            gitcommit = 'gitcommit',
            gitconfig = 'git_config',
            gitrebase = 'git_rebase',
            go = 'go',
            help = 'vimdoc',
            kconfig = 'kconfig',
            lua = 'lua',
            make = 'make',
            markdown = 'markdown',
            python = 'python',
            rust = 'rust',
            sshconfig = 'ssh_config',
            starlark = 'starlark',
            toml = 'toml',
            vim = 'vim',
            yaml = 'yaml',
            zsh = 'zsh',
        }

        require('nvim-treesitter').install(vim.tbl_values(languages))
        vim.api.nvim_create_autocmd('FileType', {
            pattern = vim.tbl_keys(languages),
            callback = function(args)
                local max_filesize = 100 * 1024 -- 100 KB
                local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(args.buf))
                if ok and stats and stats.size > max_filesize then return end
                if pcall(vim.treesitter.start, args.buf) then
                    vim.wo[0][0].foldmethod = 'expr'
                    vim.wo[0][0].foldexpr = 'v:lua.vim.treesitter.foldexpr()'
                end
            end,
        })
    end,
}
