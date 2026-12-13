---@type LazySpec
return {
  "chrishrb/gx.nvim",
  dependencies = { "nvim-lua/plenary.nvim" },
  cmd = "Browse",
  submodules = false,
  opts = {},
  keys = { { "gx", "<cmd>Browse<cr>", mode = { "n", "x" } } },
}
