local function flash()
  return require("flash") --[[@as Flash.Commands]]
end

---@type LazySpec
return {
  {
    "folke/flash.nvim",
    event = "VeryLazy",
    ---@type Partial<Flash.Config>
    opts = {
      jump = {
        autojump = true,
      },
    },
    keys = {
      { "s", mode = { "n", "x", "o" }, function () flash().jump() end, desc = "Flash" },
      { "S", mode = { "n", "x", "o" }, function () flash().treesitter() end, desc = "Flash Treesitter" },
      { "r", mode = "o", function () flash().remote() end, desc = "Remote Flash" },
      {
        "R",
        mode = { "o", "x" },
        function () flash().treesitter_search() end,
        desc = "Treesitter Search",
      },
      { "<c-s>", mode = { "c" }, function () flash().toggle() end, desc = "Toggle Flash Search" },
    },
  },
}
