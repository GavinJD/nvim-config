-- leader must be set before lazy.nvim loads plugins, so plugin keymaps pick it up
vim.g.mapleader = " "

-- bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
    vim.fn.system({
        "git",
        "clone",
        "--filter=blob:none",
        "https://github.com/folke/lazy.nvim.git",
        "--branch=stable", -- latest stable release
        lazypath,
    })
end
vim.opt.rtp:prepend(lazypath)

require("plugins")
require("lsp")
require("mapping")
require("opts")
require("machine").setup() -- machine-specific layers, see lua/machine/init.lua
