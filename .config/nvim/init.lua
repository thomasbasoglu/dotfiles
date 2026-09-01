-- Line numbers and tab widths
vim.opt.number = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 4
vim.opt.softtabstop = 4
vim.opt.expandtab = true

-- Use system clipboard 
vim.opt.clipboard = "unnamedplus"

-- Use block cursor
vim.opt.guicursor = "a:block"

-- Syntax highlighting
vim.cmd("syntax enable")

-- Colorscheme 
vim.opt.termguicolors = true
vim.cmd.colorscheme("vim")
