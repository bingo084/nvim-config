local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local lazyrepo = "https://github.com/folke/lazy.nvim.git"
  local cmd = { "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath }
  local ok, result = pcall(function () return vim.system(cmd, { text = true }):wait() end)
  if not ok or result.code ~= 0 or result.signal ~= 0 then
    local out = ok and (result.stderr or "") .. (result.stdout or "") or tostring(result)
    vim.api.nvim_echo({
      { "Failed to clone lazy.nvim:\n", "ErrorMsg" },
      { out, "WarningMsg" },
      { "\nPress any key to exit..." },
    }, true, {})
    vim.fn.getchar()
    os.exit(1)
  end
end
vim.opt.rtp:prepend(lazypath)

local lazy = require("lazy")
---@type Partial<LazyConfig>
local config = {
  concurrency = 4,
  defaults = {
    version = "*",
  },
  install = {
    colorscheme = { "catppuccin" },
  },
  ui = {
    border = "rounded",
  },
  checker = {
    enabled = true,
  },
}
lazy.setup("bingo.plugins", config --[[@as LazyConfig]])

local function nmap(key, action, desc)
  local opts = { desc = desc }
  vim.keymap.set("n", key, action, opts)
end
nmap("<leader>pc", function () lazy.check() end, "Check")
nmap("<leader>pd", function () lazy.debug() end, "Debug")
nmap("<leader>ph", function () lazy.home() end, "Home")
nmap("<leader>pl", function () lazy.log() end, "Log")
nmap("<leader>pp", function () lazy.profile() end, "Profile")
nmap("<leader>pu", function () lazy.update() end, "Update")
