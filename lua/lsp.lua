-- Native LSP setup (replaces lsp-zero).
-- Server definitions come from nvim-lspconfig; mason-lspconfig enables mason-installed
-- servers automatically. rust-analyzer is handled by rustaceanvim (see plugins.lua).
--
-- Neovim 0.11+ also has built-in LSP keymaps: grn (rename), gra (code action),
-- grr (references), gri (implementation), gO (document symbols), K (hover),
-- <C-s> in insert mode (signature help), [d / ]d (diagnostics).

-- completion capabilities for every server
vim.lsp.config('*', {
    capabilities = require('blink.cmp').get_lsp_capabilities(),
})

-- servers installed outside mason
vim.lsp.config('hls', {
    filetypes = { 'haskell', 'lhaskell', 'cabal' },
})
for _, server in ipairs({ 'hls', 'zls', 'lua_ls' }) do
    local cmd = vim.lsp.config[server] and vim.lsp.config[server].cmd
    if type(cmd) == 'table' and vim.fn.executable(cmd[1]) == 1 then
        vim.lsp.enable(server)
    end
end

-- virtual text is off by default since 0.11
vim.diagnostic.config({ virtual_text = true })

vim.lsp.inlay_hint.enable(true)

-- servers that format the buffer on save
local format_on_save = { lua_ls = true, zls = true }

vim.api.nvim_create_autocmd('LspAttach', {
    group = vim.api.nvim_create_augroup('user_lsp', { clear = true }),
    callback = function(args)
        local bufnr = args.buf
        local client = assert(vim.lsp.get_client_by_id(args.data.client_id))

        -- the keymaps lsp-zero used to set, kept for muscle memory
        local function map(mode, lhs, rhs, desc)
            vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, desc = desc })
        end
        map('n', 'gd', vim.lsp.buf.definition, 'Goto definition')
        map('n', 'gD', vim.lsp.buf.declaration, 'Goto declaration')
        map('n', 'gi', vim.lsp.buf.implementation, 'Goto implementation')
        map('n', 'go', vim.lsp.buf.type_definition, 'Goto type definition')
        map('n', 'gr', vim.lsp.buf.references, 'List references')
        map('n', 'gs', vim.lsp.buf.signature_help, 'Signature help')
        map('n', 'gl', vim.diagnostic.open_float, 'Show line diagnostics')
        map('n', '<F2>', vim.lsp.buf.rename, 'Rename symbol')
        map({ 'n', 'x' }, '<F3>', function() vim.lsp.buf.format({ async = true }) end, 'Format')
        map('n', '<F4>', vim.lsp.buf.code_action, 'Code action')

        if format_on_save[client.name] and client:supports_method('textDocument/formatting') then
            vim.api.nvim_create_autocmd('BufWritePre', {
                group = vim.api.nvim_create_augroup('user_lsp_format_' .. bufnr, { clear = true }),
                buffer = bufnr,
                callback = function()
                    vim.lsp.buf.format({ bufnr = bufnr, id = client.id, timeout_ms = 10000 })
                end,
            })
        end
    end,
})
