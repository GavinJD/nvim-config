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
