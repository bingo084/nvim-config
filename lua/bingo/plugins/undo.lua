---@type LazySpec
return {
  {
    "kevinhwang91/nvim-fundo",
    dependencies = { "kevinhwang91/promise-async" },
    build = function () require("fundo").install() end,
    opts = {},
    event = "BufReadPre",
  },
  {
    "XXiaoA/atone.nvim",
    cmd = "Atone",
    opts = {},
    keys = {
      { "<leader>u", "<cmd>Atone toggle<cr>", desc = "Toggle Undo Tree" },
    },
  },
}
