---@type LazySpec
return {
  "smart-splits-nvim/smart-splits.nvim",
  lazy = false,
  dependencies = {
    "pogyomo/submode.nvim",
    {
      "smart-splits-nvim/backend-kitty",
      main = "smart-splits-backend-kitty",
      build = "./kitten/install_relative_resize.lua",
      opts = {
        split = { left = false, right = false, up = false, down = false },
      },
    },
  },
  config = function ()
    local ss = require("smart-splits")
    -- setup merges these overrides with the plugin defaults.
    ---@diagnostic disable: missing-fields
    ss.setup({
      resize = { amount = 2 },
      move = { at_edge = "split" },
      swap = { move_cursor = true },
      mux = { backend = "smart-splits-backend-kitty" },
    })
    ---@diagnostic enable: missing-fields

    local function create_resize_submode(modes)
      local function notify(msg)
        return function ()
          vim.notify(msg, vim.log.levels.INFO, { id = "resize_mode", title = "Window Resize mode" })
        end
      end
      for _, mode in ipairs(modes) do
        require("submode").create("WinResize_" .. mode, {
          mode = mode,
          enter = "<A-r>",
          leave = { "<Esc>" },
          hook = {
            on_enter = notify("Use { h, j, k, l } to resize, = to reset, <ESC> to exit."),
            on_leave = notify("Exit window resize mode."),
          },
          default = function (register)
            register("h", ss.resize_left, { desc = "Resize left" })
            register("j", ss.resize_down, { desc = "Resize down" })
            register("k", ss.resize_up, { desc = "Resize up" })
            register("l", ss.resize_right, { desc = "Resize right" })
            register("=", "<cmd>wincmd =<CR>", { desc = "Reset size" })
          end,
        })
      end
    end
    local modes = { "n", "i", "t" }
    create_resize_submode(modes)
    vim.keymap.set(modes, "<A-h>", ss.move_cursor_left, { desc = "Move to left window" })
    vim.keymap.set(modes, "<A-j>", ss.move_cursor_down, { desc = "Move to down window" })
    vim.keymap.set(modes, "<A-k>", ss.move_cursor_up, { desc = "Move to up window" })
    vim.keymap.set(modes, "<A-l>", ss.move_cursor_right, { desc = "Move to right window" })
    vim.keymap.set(modes, "<A-S-h>", ss.swap_buf_left, { desc = "Swap window left" })
    vim.keymap.set(modes, "<A-S-j>", ss.swap_buf_down, { desc = "Swap window down" })
    vim.keymap.set(modes, "<A-S-k>", ss.swap_buf_up, { desc = "Swap window up" })
    vim.keymap.set(modes, "<A-S-l>", ss.swap_buf_right, { desc = "Swap window right" })
    vim.keymap.set(modes, "<A-w>", "<cmd>close<cr>", { desc = "Close window" })
  end,
}
