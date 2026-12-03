-- Linux boxes accessed over ssh (e.g. the rpi)
local M = {}

function M.setup()
    vim.opt.mouse = ""

    -- Using osc52 only for copying, for pasting, we're falling back to default neovim
    -- This is because Windows terminal (and other terminals like wezterm) don't implement
    -- osc52 for reading the clipboard, because it's apparently considered a security concern
    -- see: https://github.com/neovim/neovim/discussions/28010#discussioncomment-9529001
    local osc52 = require('vim.ui.clipboard.osc52')
    local copy_to_unnamedplus = osc52.copy('+')
    local copy_to_unnamed = osc52.copy('*')

    vim.api.nvim_create_autocmd('TextYankPost', {
        group = vim.api.nvim_create_augroup('user_ssh_osc52', { clear = true }),
        callback = function()
            vim.hl.on_yank()
            copy_to_unnamedplus(vim.v.event.regcontents)
            copy_to_unnamed(vim.v.event.regcontents)
        end,
    })
end

return M
