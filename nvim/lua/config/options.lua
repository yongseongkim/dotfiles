-- Options are automatically loaded before lazy.nvim startup
-- Default options that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua
-- Add any additional options here

vim.opt.wrap = false
vim.opt.sidescroll = 1
vim.opt.sidescrolloff = 8
vim.opt.linebreak = true
vim.opt.breakindent = true
vim.opt.number = true
vim.opt.relativenumber = false

-- LazyVim은 SSH_CONNECTION이 있으면 clipboard를 비운다.
-- options.lua를 읽은 직후의 clipboard 값을 저장해 두었다가 VeryLazy 때 다시 덮어쓰므로,
-- init.lua가 아니라 options.lua에서 지정한다.
vim.opt.clipboard = "unnamedplus"
