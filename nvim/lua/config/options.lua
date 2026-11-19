-- lua/config/options.lua
-- Leader must be set before lazy.nvim and before any <leader> mapping.
vim.g.mapleader = " "

local opt = vim.opt

opt.number = true
opt.relativenumber = true
opt.backup = false
opt.fileencoding = "utf-8"
opt.confirm = true

opt.shiftwidth = 4
opt.tabstop = 4
opt.expandtab = true

opt.wrap = false

opt.ignorecase = true
opt.smartcase = true
opt.incsearch = true
opt.hlsearch = true

opt.autoindent = true

opt.textwidth = 80
opt.colorcolumn = "80"

opt.backspace = { "indent", "eol", "start" }

-- Light background in GUI clients, dark in the terminal.
opt.background = vim.fn.has("gui_running") == 1 and "light" or "dark"

opt.termguicolors = true
opt.winblend = 0
opt.wildoptions = "pum"
opt.pumblend = 5

opt.foldmethod = "expr"
opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
opt.foldenable = false
opt.foldlevel = 99
