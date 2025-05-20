vim.opt.relativenumber = true

vim.opt.autoindent = true
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.smartindent = true

vim.opt.clipboard = 'unnamedplus'

vim.opt.hlsearch = false
vim.opt.incsearch = true

-- these 2 combined trigger smart case i.e. search with case sensitive term only if uppercase characters are present
vim.opt.ignorecase = true
vim.opt.smartcase = true

vim.opt.termguicolors = true
vim.opt.background = "dark" -- or "light" for light mode
vim.cmd([[colorscheme gruvbox]])

-- display a prompt if closing an unsaved buffer
vim.opt.confirm = true

-- gui options
vim.opt.guifont = "IosevkaTerm Nerd Font Mono:h10"

-- specific config for linux boxes running through an ssh client
if vim.env.SSH_CLIENT ~= nil then
    vim.opt.mouse = ""
    -- Using osc52 only for copying, for pasting, we're falling back to default neovim
    -- This is because Windows terminal (and other terminals like wezterm) don't implement
    -- osc52 for reading the clipboard, because it's apparently considered a security concern
    -- see: https://github.com/neovim/neovim/discussions/28010#discussioncomment-9529001
    vim.api.nvim_create_autocmd('TextYankPost', {
    callback = function()
        vim.highlight.on_yank()
        local copy_to_unnamedplus = require('vim.ui.clipboard.osc52').copy('+')
        copy_to_unnamedplus(vim.v.event.regcontents)
        local copy_to_unnamed = require('vim.ui.clipboard.osc52').copy('*')
        copy_to_unnamed(vim.v.event.regcontents)
    end
})
end
