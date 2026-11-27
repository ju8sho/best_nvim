-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds that are always set: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua
--
-- Add any additional autocmds here
-- with `vim.api.nvim_create_autocmd`
--
-- Or remove existing autocmds by their group name (which is prefixed with `lazyvim_` for the defaults)
-- e.g. vim.api.nvim_del_augroup_by_name("lazyvim_wrap_spell")

local group = vim.api.nvim_create_augroup("CodingMargin", { clear = true })

-- IntelliJ da o'ng chegara tilga qarab belgilanadi. Hamma joyga 100 qo'yish
-- markdown/JSON kabi fayllarda keraksiz chiziq chizardi.
vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = { "rust", "lua" },
  callback = function()
    vim.opt_local.colorcolumn = "100"
  end,
})

vim.api.nvim_create_autocmd("FileType", {
  group = group,
  pattern = {
    "markdown",
    "text",
    "gitcommit",
    "json",
    "jsonc",
    "yaml",
    "toml",
    "help",
    "http",
  },
  callback = function()
    vim.opt_local.colorcolumn = ""
  end,
})
