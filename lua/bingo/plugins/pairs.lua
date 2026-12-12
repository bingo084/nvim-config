---@type LazySpec
return {
  {
    "saghen/blink.pairs",
    dependencies = "saghen/blink.lib",
    build = function ()
      require("blink.pairs").download():pwait(60000)
    end,
    init = function () vim.keymap.set({ "i", "c" }, "<C-h>", "<BS>", { remap = true }) end,
    ---@type Partial<blink.pairs.Config>
    opts = {
      ---@type Partial<blink.pairs.HighlightsConfig>
      highlights = {
        enabled = false,
      },
    },
    event = { "InsertEnter", "CmdlineEnter" },
  },
  {
    "windwp/nvim-ts-autotag",
    opts = {},
    event = "InsertEnter",
  },
}
