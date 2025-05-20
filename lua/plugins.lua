require("lazy").setup({
    {
        "nvim-treesitter/nvim-treesitter",
        build = ":TSUpdate",
        config = function()
            -- TODO: fix the env vars for msvc. Adding new languages without it breaks everything
            local configs = require("nvim-treesitter.configs")

            configs.setup({
                ensure_installed = { "c", "lua", "vim", "vimdoc", "rust", "toml" },
                sync_install = false,
                highlight = { enable = true },
                indent = { enable = true },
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
        branch = '0.1.x',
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
    { "lukas-reineke/indent-blankline.nvim", main = "ibl",        opts = {} },
    -- colorschemes
    { "ellisonleao/gruvbox.nvim",            priority = 1000,     config = true },
    { "catppuccin/nvim",                     name = "catppuccin", priority = 1000 },
    { 'echasnovski/mini.pairs',              version = '*',       config = true },
    {
        'echasnovski/mini.tabline',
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
            vim.o.timeout = true
            vim.o.timeoutlen = 300
        end,
        opts = {
            -- your configuration comes here
            -- or leave it empty to use the default settings
            -- refer to the configuration section below
        }
    },

    -- status line
    {
        'nvim-lualine/lualine.nvim',
        dependencies = {
            'arkav/lualine-lsp-progress',
            'nvim-tree/nvim-web-devicons'
        },
        config = function()
            require('lualine').setup {
                sections = {
                    lualine_a = { 'mode' },
                    lualine_b = { 'branch', 'diff', 'diagnostics' },
                    lualine_c = { 'filename', 'lsp_progress' },
                    lualine_x = { 'encoding', 'fileformat', 'filetype' },
                    lualine_y = { 'progress' },
                    lualine_z = { 'location' }
                }
            }
        end
    },

    -- LSP stuff
    {
        'VonHeikemen/lsp-zero.nvim',
        branch = 'v3.x',
    },
    { 'williamboman/mason.nvim',      config = true },
    {
        'williamboman/mason-lspconfig.nvim',
    },
    { 'neovim/nvim-lspconfig' },
    { 'hrsh7th/cmp-nvim-lsp' },
    { 'hrsh7th/nvim-cmp' },
    { 'hrsh7th/cmp-nvim-lsp-signature-help' },
    { 'L3MON4D3/LuaSnip' },
    {
        "mrcjkb/rustaceanvim",
        version = '^4', -- Recommended
        lazy = false,   -- This plugin is already lazy
        config = function()
            -- see: https://lsp-zero.netlify.app/v3.x/guide/quick-recipes.html#setup-with-rustaceanvim
            vim.g.rustaceanvim = {
                server = {
                    capabilities = require('lsp-zero').get_capabilities(),
                    on_attach = function(client, bufnr)
                        vim.lsp.inlay_hint.enable(true)
                        vim.keymap.set('n', '<F9>', function()
                            vim.cmd.RustLsp('runnables')
                        end, opts)
                    end,
                }
            }
        end
    },
    -- Latex stuff, used for commands to compile the file while editing
    {
        "lervag/vimtex",
        lazy = false,     -- we don't want to lazy load VimTeX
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

local lsp_zero = require('lsp-zero')
lsp_zero.extend_lspconfig()

-- see: https://lsp-zero.netlify.app/docs/reference/lua-api.html#format-on-save-opts
lsp_zero.format_on_save({
  format_opts = {
    async = false,
    timeout_ms = 10000,
  },
  servers = {
    ['lua_ls'] = {'lua'},
    ['zls'] = {'zig'},
  }
})

lsp_zero.on_attach(function(client, bufnr)
    -- on zig I dont see inlay hints, maybe its disabled?
    vim.lsp.inlay_hint.enable()

    -- see :help lsp-zero-keybindings
    -- to learn the available actions
    lsp_zero.default_keymaps({ buffer = bufnr, preserve_mappings = false })
end)


--- if you want to know more about lsp-zero and mason.nvim
--- read this: https://github.com/VonHeikemen/lsp-zero.nvim/blob/v3.x/doc/md/guide/integrate-with-mason-nvim.md
require('mason').setup({})
require('mason-lspconfig').setup({
    handlers = {
        function(server_name)
            require('lspconfig')[server_name].setup({})
        end,
        rust_analyzer = lsp_zero.noop,
    },
})

local cmp = require('cmp')
local cmp_action = lsp_zero.cmp_action()
local cmp_format = lsp_zero.cmp_format()
local luasnip = require('luasnip')

cmp.setup({
    sources = {
        { name = 'nvim_lsp' },
        { name = 'nvim_lsp_signature_help' },
    },
    -- show the completion source in menu, because we have multiple completion sources
    formatting = cmp_format,
    mapping = cmp.mapping.preset.insert({
        -- `Enter` key to confirm completion
        ['<CR>'] = cmp.mapping.confirm({ select = false }),

        -- Ctrl+Space to trigger completion menu, note this requires disabling autocomplete
        ['<C-Space>'] = cmp.mapping.complete(),

        -- Scroll up and down in the completion documentation
        ['<C-u>'] = cmp.mapping.scroll_docs(-4),
        ['<C-d>'] = cmp.mapping.scroll_docs(4),

        -- Super tab
        ['<Tab>'] = cmp_action.luasnip_supertab(),
        ['<S-Tab>'] = cmp_action.luasnip_shift_supertab(),
    }),
    snippet = {
        expand = function(args)
            luasnip.lsp_expand(args.body)
        end,
    },
})

require('lspconfig')['hls'].setup{
  filetypes = { 'haskell', 'lhaskell', 'cabal' },
}
