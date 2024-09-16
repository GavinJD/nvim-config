vim.g.mapleader = " "

vim.keymap.set('n', '<leader>x', vim.cmd.bdelete, {desc = "Close current buffer"})
vim.keymap.set('n', '[b', vim.cmd.bprev, {desc = "Goto previous buffer"})
vim.keymap.set('n', ']b', vim.cmd.bnext, {desc = "Goto next buffer"})

-- plugin specific
-- neotree
vim.keymap.set('n', '<C-n>', '<cmd>Neotree toggle<cr>', {desc = "Open Neotree"})

-- telescope
local builtin = require('telescope.builtin')
vim.keymap.set('n', '<leader>ff', builtin.find_files, {desc = "Find files"})
vim.keymap.set('n', '<leader>fs', builtin.live_grep, {desc = "Live grep"})
vim.keymap.set('n', '<leader>fb', builtin.buffers, {desc = "Find opened bufferes"})
vim.keymap.set('n', '<leader>fh', builtin.help_tags, {desc = "Find nvim help tags"})

