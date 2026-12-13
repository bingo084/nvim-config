local stat = vim.fn.argc() == 1 and vim.uv.fs_stat(tostring(vim.fn.argv(0)))

---@type LazySpec
return {
  "mikavilpas/yazi.nvim",
  lazy = not (stat and stat.type == "directory"),
  event = "BufNew */",
  ---@type YaziConfig
  opts = {
    open_for_directories = true,
    open_multiple_tabs = true,
    floating_window_scaling_factor = 0.8,
    keymaps = {
      show_help = "~",
      open_file_in_horizontal_split = "<c-s>",
      grep_in_directory = "<c-x>",
    },
  },
  keys = {
    { "<leader>e", "<cmd>Yazi<cr>", desc = "Open yazi at the current file" },
    { "<leader>E", "<cmd>Yazi cwd<cr>", desc = "Open the file manager in nvim's working directory" },
  },
}
