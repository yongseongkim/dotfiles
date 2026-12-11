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

-- macOS에 SSH로 접속하면 Neovim이 osc52보다 pbcopy를 먼저 골라 원격 Mac 클립보드에 쓴다.
-- 접속한 기기 클립보드로 복사되도록 SSH에서는 OSC 52를 쓴다.
-- tmux는 OSC 52 읽기 응답을 넘겨주지 않아 기본 paste가 10초 동안 멈추므로,
-- 마지막으로 복사한 내용만 바로 돌려준다.
if vim.env.SSH_CONNECTION then
  local osc52 = require("vim.ui.clipboard.osc52")
  local copy_plus = osc52.copy("+")
  local copy_star = osc52.copy("*")
  local last_lines, last_regtype = {}, "v"

  local function paste()
    return { last_lines, last_regtype }
  end

  vim.g.clipboard = {
    name = "OSC 52",
    copy = {
      ["+"] = function(lines, regtype)
        last_lines, last_regtype = lines, regtype
        copy_plus(lines)
      end,
      ["*"] = function(lines, regtype)
        last_lines, last_regtype = lines, regtype
        copy_star(lines)
      end,
    },
    paste = {
      ["+"] = paste,
      ["*"] = paste,
    },
  }
end

-- LazyVim은 SSH_CONNECTION이 있으면 clipboard를 비운다.
-- options.lua를 읽은 직후의 clipboard 값을 저장해 두었다가 VeryLazy 때 다시 덮어쓰므로,
-- init.lua가 아니라 options.lua에서 지정한다.
vim.opt.clipboard = "unnamedplus"
