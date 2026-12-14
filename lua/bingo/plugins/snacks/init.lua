-- https://github.com/folke/snacks.nvim/blob/main/docs/debug.md#-debug
_G.dd = function (...) return Snacks.debug.inspect(...) end
_G.bt = function () return Snacks.debug.backtrace() end

local picker = require("bingo.plugins.snacks.picker")

---@type LazySpec
return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  init = function ()
    local group = vim.api.nvim_create_augroup("SnacksCustom")
    vim.api.nvim_create_autocmd("User", {
      group = group,
      pattern = "VeryLazy",
      callback = function ()
        ---@diagnostic disable-next-line: duplicate-set-field
        vim._print = function (_, ...)
          dd(...)
          return ...
        end
        require("bingo.plugins.snacks.toggle").setup()

        -- Allow for Gitsigns' 200 ms watcher delay and Snacks' 50 ms sign cache.
        local redraw_signs = Snacks.util.debounce(function ()
          vim.api.nvim__redraw({ statuscolumn = true })
        end, { ms = 250 })
        -- A staged commit can move HEAD without triggering GitSignsUpdate.
        vim.api.nvim_create_autocmd("User", {
          group = group,
          pattern = { "GitSignsUpdate", "BingoGitRefsChanged" },
          callback = redraw_signs,
        })
        vim.api.nvim_create_autocmd("TermLeave", { group = group, callback = redraw_signs })
      end,
    })
    local lazygit_bufs = {}
    vim.api.nvim_create_autocmd({ "TermOpen", "TermClose" }, {
      group = group,
      pattern = "lazygit",
      callback = function (ev)
        if ev.event == "TermOpen" then
          if not next(lazygit_bufs) then require("bingo.git-status").pause() end
          lazygit_bufs[ev.buf] = true
        elseif lazygit_bufs[ev.buf] then
          lazygit_bufs[ev.buf] = nil
          if not next(lazygit_bufs) then require("bingo.git-status").resume() end
        end
      end,
    })
  end,
  ---@type snacks.Config
  opts = {
    bigfile = {},
    image = {},
    notifier = {
      icons = {
        error = "",
        warn = "",
        info = "",
        debug = "",
        trace = "",
      },
      style = "fancy",
    },
    picker = picker.opts,
    quickfile = {},
    statuscolumn = { folds = { open = true, git_hl = true } },
  },
  keys = vim.list_extend({
    -- Bufdelete
    { "<leader>ba", function () Snacks.bufdelete.all() end, desc = "Delete All" },
    { "<leader>bA", function () Snacks.bufdelete.all({ force = true }) end, desc = "Force Delete All" },
    { "<leader>bd", function () Snacks.bufdelete.delete() end, desc = "Delete" },
    { "<leader>bD", function () Snacks.bufdelete.delete({ force = true }) end, desc = "Force Delete" },
    { "<leader>bo", function () Snacks.bufdelete.other() end, desc = "Delete Other" },
    { "<leader>bO", function () Snacks.bufdelete.other({ force = true }) end, desc = "Force Delete Other" },
    -- Git
    { "<leader>gB", function () Snacks.gitbrowse() end, desc = "Browse", mode = { "n", "x" } },
    -- Lazygit
    { "<leader>lg", function () Snacks.lazygit() end, desc = "Lazygit" },
    { "<leader>lG", function () Snacks.lazygit.log_file() end, desc = "Lazygit Current File" },
    -- Notifier
    { "<leader>nd", function () Snacks.notifier.hide() end, desc = "Dismiss" },
    { "<leader>nh", function () Snacks.notifier.show_history() end, desc = "History" },
    {
      "<leader>N",
      function ()
        Snacks.win({
          file = vim.api.nvim_get_runtime_file("doc/news.txt", false)[1],
          width = 0.6,
          height = 0.6,
          border = "rounded",
          wo = {
            spell = false,
            wrap = false,
            signcolumn = "yes",
            statuscolumn = " ",
            conceallevel = 3,
          },
        })
      end,
      desc = "Neovim News",
    },
    -- Scratch
    { "<leader>.", function () Snacks.scratch() end, desc = "Toggle Scratch Buffer" },
    -- Terminal
    {
      "<c-=>",
      function () Snacks.terminal(nil, { win = { position = "float", border = "rounded" }, count = 1 }) end,
      mode = { "n", "i", "t" },
      desc = "Float Terminal",
    },
    {
      "<c-->",
      function ()
        Snacks.terminal(nil, { win = { height = 0.3, position = "bottom", wo = { winbar = "" } }, count = 2 })
      end,
      mode = { "n", "i", "t" },
      desc = "Bottom Terminal",
    },
    {
      [[<c-\>]],
      function ()
        Snacks.terminal(nil, { win = { width = 0.3, position = "right", wo = { winbar = "" } }, count = 3 })
      end,
      mode = { "n", "i", "t" },
      desc = "Vertical Terminal",
    },
    { "<leader>tb", function () Snacks.terminal("btop") end, desc = "Btop" },
    { "<leader>td", function () Snacks.terminal("lazydocker") end, desc = "Lazydocker" },
  }, picker.keys),
}
