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
  ---@type Partial<SmartSplitsSetupOpts>
  opts = {
    ---@type Partial<SmartSplitsResizeConfig>
    resize = { amount = 2 },
    ---@type Partial<SmartSplitsMoveConfig>
    move = {
      at_edge = "split",
      ignored_buftypes = { "terminal", inherit = true },
    },
    swap = { move_cursor = true },
    ---@type Partial<SmartSplitsMuxConfig>
    mux = { backend = "smart-splits-backend-kitty" },
  },
  config = function (_, opts)
    local ss = require("smart-splits")
    ss.setup(opts)

    local modes = { "n", "i", "t" }
    local directions = { h = "left", j = "down", k = "up", l = "right" }

    for key, direction in pairs(directions) do
      vim.keymap.set(modes, "<A-" .. key .. ">", function ()
        if vim.fn.win_gettype() ~= "popup" then
          ss["move_cursor_" .. direction]()
        end
      end, { desc = "Move to " .. direction .. " window" })
      vim.keymap.set(modes, "<A-S-" .. key .. ">", ss["swap_buf_" .. direction], { desc = "Swap window " .. direction })
    end
    vim.keymap.set(modes, "<A-w>", "<cmd>close<cr>", { desc = "Close window" })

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
          for key, direction in pairs(directions) do
            register(key, ss["resize_" .. direction], { desc = "Resize " .. direction })
          end
          register("=", "<cmd>wincmd =<CR>", { desc = "Reset size" })
        end,
      })
    end
  end,
}
