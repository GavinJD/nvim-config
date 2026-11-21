-- The tree-sitter CLI can't find MSVC on this machine (it tries a bare `cl.exe`), so parsers are
-- compiled with zig instead. CC/CFLAGS are only set while the install/update runs and then
-- restored, so they never leak into cargo / rust-analyzer build scripts started from nvim.
local function ts_with_compiler(fn)
    if vim.fn.has("win32") == 0 or vim.fn.executable("zig") == 0 then
        return fn()
    end
    local saved_cc, saved_cflags = vim.env.CC, vim.env.CFLAGS
    vim.env.CC, vim.env.CFLAGS = "zig cc", "-target x86_64-windows-gnu"
    local ok, err = pcall(fn)
    vim.env.CC, vim.env.CFLAGS = saved_cc, saved_cflags
    if not ok then error(err) end
end

local ts_parsers = { "c", "lua", "vim", "vimdoc", "query", "rust", "toml" }

require("lazy").setup({
    {
        -- `main` is the maintained branch; `master` is frozen and breaks on 0.12.
        -- Needs the tree-sitter CLI (scoop install tree-sitter) and zig or a C compiler.
        -- To add a language, add it to `ts_parsers` above (not :TSInstall, which skips the zig setup).
        "nvim-treesitter/nvim-treesitter",
        branch = "main",
        lazy = false,
        build = function()
            ts_with_compiler(function() require("nvim-treesitter").update():wait(300000) end)
        end,
        config = function()
            -- no-op when everything is already installed
            ts_with_compiler(function() require("nvim-treesitter").install(ts_parsers):wait(300000) end)

            -- highlighting + indent are no longer modules; start them per buffer
            vim.api.nvim_create_autocmd("FileType", {
                callback = function(args)
                    if pcall(vim.treesitter.start, args.buf) then
                        vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
                    end
                end,
            })
        end
    },
    {
        "nvim-neo-tree/neo-tree.nvim",
        branch = "v3.x",
        dependencies = {
            "nvim-lua/plenary.nvim",
            "nvim-tree/nvim-web-devicons",
            "MunifTanjim/nui.nvim",
        }
    },
    {
        'nvim-telescope/telescope.nvim',
        dependencies = {
            'nvim-lua/plenary.nvim',
            'nvim-telescope/telescope-fzy-native.nvim'
        },
        config = function()
            local telescope = require('telescope')
            telescope.setup({})
            telescope.load_extension('fzy_native')
        end
    },
    { "lukas-reineke/indent-blankline.nvim", main = "ibl",    opts = {} },
    -- colorscheme
    { "ellisonleao/gruvbox.nvim",            priority = 1000, config = true },
    { 'nvim-mini/mini.pairs',                version = '*',   config = true },
    {
        'nvim-mini/mini.tabline',
        version = '*',
        config = true,
        dependencies = {
            'nvim-tree/nvim-web-devicons',
        }
    },
    -- workspaces
    { 'natecraddock/workspaces.nvim', config = true },
    -- key hints
    {
        "folke/which-key.nvim",
        event = "VeryLazy",
        init = function()
            vim.o.timeoutlen = 300
        end,
        opts = {}
    },

    -- status line
    {
        'nvim-lualine/lualine.nvim',
        dependencies = {
            'nvim-tree/nvim-web-devicons'
        },
        opts = {
            sections = {
                lualine_a = { 'mode' },
                lualine_b = { 'branch', 'diff', 'diagnostics' },
                lualine_c = { 'filename', 'lsp_status' },
                lualine_x = { 'encoding', 'fileformat', 'filetype' },
                lualine_y = { 'progress' },
                lualine_z = { 'location' }
            }
        }
    },

    -- LSP stuff (server config lives in lua/lsp.lua)
    { 'neovim/nvim-lspconfig' }, -- only provides default server configs for vim.lsp.config
    { 'mason-org/mason.nvim',    opts = {} },
    {
        'mason-org/mason-lspconfig.nvim',
        dependencies = { 'mason-org/mason.nvim', 'neovim/nvim-lspconfig' },
        opts = {
            -- calls vim.lsp.enable() for every server installed through mason
            automatic_enable = {
                exclude = { 'rust_analyzer' }, -- rustaceanvim manages rust-analyzer
            },
        },
    },
    {
        'saghen/blink.cmp',
        version = '1.*', -- release tags ship a prebuilt fuzzy matcher binary
        opts = {
            keymap = {
                -- <CR> accepts, <C-Space> opens the menu, <C-e> closes it
                preset = 'enter',
                -- "super tab": cycle the menu, otherwise jump through snippet placeholders
                ['<Tab>'] = { 'select_next', 'snippet_forward', 'fallback' },
                ['<S-Tab>'] = { 'select_prev', 'snippet_backward', 'fallback' },
                ['<C-u>'] = { 'scroll_documentation_up', 'fallback' },
                ['<C-d>'] = { 'scroll_documentation_down', 'fallback' },
            },
            completion = {
                -- nothing selected until you pick something, so <CR> never accepts by accident
                list = { selection = { preselect = false, auto_insert = true } },
                documentation = { auto_show = true },
            },
            signature = { enabled = true },
            sources = {
                default = { 'lsp', 'path', 'snippets', 'buffer' },
            },
        },
    },
    {
        "mrcjkb/rustaceanvim",
        version = '^9',
        lazy = false, -- This plugin is already lazy
        init = function()
            -- a function, so it is evaluated when the first rust buffer opens (after blink has loaded)
            vim.g.rustaceanvim = function()
                return {
                    server = {
                        capabilities = require('blink.cmp').get_lsp_capabilities(),
                        on_attach = function(_, bufnr)
                            vim.keymap.set('n', '<F9>', function()
                                vim.cmd.RustLsp('runnables')
                            end, { buffer = bufnr, desc = "Rust runnables" })
                        end,
                    }
                }
            end
        end
    },
    -- Latex stuff, used for commands to compile the file while editing
    {
        "lervag/vimtex",
        lazy = false, -- we don't want to lazy load VimTeX
        -- tag = "v2.15", -- uncomment to pin to a specific release
        init = function()
            -- VimTeX configuration goes here, e.g.
            -- vim.g.vimtex_compiler_latexmk = {
            --     aux_dir = 'latex_build',
            --     out_dir = 'latex_build',
            --     verbose = 1
            -- }
        end
    },
})
