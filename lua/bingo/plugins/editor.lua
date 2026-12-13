---@type LazySpec
return {
  {
    "norcalli/nvim-colorizer.lua",
    config = function () require("colorizer").setup({ "*" }, { css = true }) end,
    ft = { "css" },
  },
  {
    "numToStr/Comment.nvim",
    dependencies = {
      { "JoosepAlviste/nvim-ts-context-commentstring", opts = { enable_autocmd = false } },
    },
    init = function ()
      -- Delete built-in gcc mapping to fix lazy loading
      vim.keymap.del("n", "gcc")
    end,
    version = false,
    opts = function ()
      ---@type Partial<CommentConfig>
      return {
        pre_hook = require("ts_context_commentstring.integrations.comment_nvim").create_pre_hook(),
      }
    end,
    keys = {
      { "gc", mode = { "n", "x" } },
      { "gb", mode = { "n", "x" } },
    },
  },
  {
    "RRethy/vim-illuminate",
    config = function ()
      require("illuminate").configure({
        modes_denylist = { "v" },
        large_file_cutoff = 5000,
        disable_keymaps = true,
      })
    end,
    event = "VeryLazy",
    keys = {
      { "]w", function () require("illuminate").goto_next_reference(false) end, desc = "Next Reference" },
      { "[w", function () require("illuminate").goto_prev_reference() end, desc = "Prev Reference" },
    },
  },
  {
    "kylechui/nvim-surround",
    event = "VeryLazy",
    config = true,
  },
  {
    "lukas-reineke/indent-blankline.nvim",
    config = function ()
      require("ibl").setup({
        indent = { char = "▏", tab_char = "▏" },
        scope = {
          highlight = {
            "RainbowDelimiterRed",
            "RainbowDelimiterYellow",
            "RainbowDelimiterBlue",
            "RainbowDelimiterOrange",
            "RainbowDelimiterGreen",
            "RainbowDelimiterViolet",
            "RainbowDelimiterCyan",
          },
        },
      })
      local hooks = require("ibl.hooks")
      hooks.register(hooks.type.SCOPE_HIGHLIGHT, hooks.builtin.scope_highlight_from_extmark)
      hooks.register(hooks.type.WHITESPACE, hooks.builtin.hide_first_space_indent_level)
      hooks.register(hooks.type.WHITESPACE, hooks.builtin.hide_first_tab_indent_level)
    end,
    event = "VeryLazy",
  },
  {
    "HiPhish/rainbow-delimiters.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter" },
    main = "rainbow-delimiters.setup",
    opts = {
      query = {
        lua = "rainbow-blocks",
      },
    },
    event = "BufReadPost",
  },
  {
    "iamcco/markdown-preview.nvim",
    build = function () vim.fn["mkdp#util#install"]() end,
    version = false,
    ft = { "markdown" },
    keys = {
      { "<leader>mp", "<cmd>MarkdownPreviewToggle<CR>", desc = "Toggle Preview" },
    },
  },
  {
    "dhruvasagar/vim-table-mode",
    init = function ()
      vim.g.table_mode_update_time = vim.o.updatetime
      -- Toggling the plugin clears its auto-align hooks in all buffers.
      vim.g.table_mode_auto_align = 0
    end,
    cmd = "TableModeEnable",
    config = function ()
      vim.api.nvim_create_autocmd("CursorHold", {
        group = vim.api.nvim_create_augroup("TableModeAlign"),
        nested = true,
        callback = function ()
          if vim.b.table_mode_active == 1 and vim.bo.modified then vim.cmd("silent! TableModeRealign") end
        end,
        desc = "Realign tables in modified buffers",
      })
    end,
  },
  {
    "JuanZoran/Trans.nvim",
    dependencies = { { "kkharji/sqlite.lua", version = false } },
    build = function () require("Trans").install() end,
    opts = {
      frontend = {
        default = {
          title = {
            { "", "TransTitleRound" },
            { "󰊿 Trans", "TransTitle" },
            { "", "TransTitleRound" },
          },
          auto_play = false,
        },
        hover = { keymaps = { pin = "<A-p>", close = "q" }, icon = { notfound = "󰠗" } },
      },
    },
    keys = {
      { "mm", vim.cmd.Translate, mode = { "n", "x" }, desc = "󰗊 Translate" },
      { "mk", vim.cmd.TransPlay, mode = { "n", "x" }, desc = " Auto Play" },
      { "mi", vim.cmd.TranslateInput, desc = "󰊿 Translate From Input" },
    },
  },
  {
    "Jay-Madden/auto-fix-return.nvim",
    opts = {},
    ft = "go",
  },
  { "wakatime/vim-wakatime", lazy = false },
}
