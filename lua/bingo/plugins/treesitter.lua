---@type LazySpec
return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    init = function ()
      vim.api.nvim_create_autocmd("FileType", {
        callback = function (args)
          if args.match ~= "" and vim.treesitter.get_parser(args.buf) then
            vim.treesitter.start(args.buf)
          else
            vim.treesitter.stop(args.buf)
          end
        end,
      })
    end,
  },
  { "nvim-treesitter/nvim-treesitter-context", opts = { multiwindow = true } },
  {
    "jmbuhr/otter.nvim",
    lazy = true,
    opts = {},
    init = function ()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "nix", "markdown" },
        callback = function (ev)
          if vim.bo[ev.buf].buflisted and vim.bo[ev.buf].buftype == "" then
            require("otter").activate(nil, true, ev.match == "nix")
          end
        end,
      })
    end,
  },
  {
    "nvim-treesitter/nvim-treesitter-textobjects",
    branch = "main",
    init = function () vim.g.no_plugin_maps = true end,
    ---@type TSTextObjects.UserConfig
    opts = {
      select = {
        lookahead = true,
        selection_modes = {
          ["@function.outer"] = "V",
          ["@class.outer"] = "V",
        },
      },
    },
    config = function (_, opts)
      require("nvim-treesitter-textobjects").setup(opts)

      local move = require("nvim-treesitter-textobjects.move")
      local select = require("nvim-treesitter-textobjects.select").select_textobject
      local swap = require("nvim-treesitter-textobjects.swap")
      local function map(mode, key, action, query, group)
        vim.keymap.set(mode, key, function () action(query, group) end, { desc = query })
      end
      -- select
      local select_mode = { "x", "o" }
      local function in_code()
        if vim.bo.filetype ~= "markdown" then return true end
        local parser = vim.treesitter.get_parser()
        if not parser then return false end
        local pos = vim.pos.cursor()
        parser:parse({ pos.row, pos.row + 1 })
        local node = vim.treesitter.get_node()
        if not node or node:type() ~= "code_fence_content" then return false end
        local lang = parser:language_for_range({ pos.row, pos.col, pos.row, pos.col + 1 }):lang()
        return lang ~= "markdown" and lang ~= "markdown_inline"
      end

      local function map_text(key, query, group)
        local native = vim.list_contains({ "ap", "ip", "as", "is" }, key)
        local plug = "<Plug>(treesitter-select)" .. key
        map(select_mode, plug, select, query, group)
        vim.keymap.set(select_mode, key, function ()
          if in_code() then return plug end
          if native then return key end
          -- Cancel pending operators without dropping an existing Visual selection.
          return vim.fn.mode(1):sub(1, 2) == "no" and "<Esc>" or "<Ignore>"
        end, { expr = true, desc = query })
      end
      map(select_mode, "ac", select, "@class.outer")
      map(select_mode, "ic", select, "@class.inner")
      map_text("af", "@function.outer")
      map_text("if", "@function.inner")
      map_text("ai", "@conditional.outer")
      map_text("ii", "@conditional.inner")
      map_text("ap", "@parameter.outer")
      map_text("ip", "@parameter.inner")
      map_text("aL", "@loop.outer")
      map_text("iL", "@loop.inner")
      map_text("ar", "@return.outer")
      map_text("ir", "@return.inner")
      map_text("as", "@local.scope", "locals")
      map_text("is", "@local.scope", "locals")
      -- swap
      map("n", "gp", swap.swap_next, "@parameter.inner")
      map("n", "gP", swap.swap_previous, "@parameter.inner")
      -- move
      local move_mode = { "n", "x", "o" }
      map(move_mode, "]f", move.goto_next_start, "@function.outer")
      map(move_mode, "[f", move.goto_previous_start, "@function.outer")
      map(move_mode, "]F", move.goto_next_end, "@function.outer")
      map(move_mode, "[F", move.goto_previous_end, "@function.outer")
      map(move_mode, "]]", move.goto_next_start, "@class.outer")
      map(move_mode, "[[", move.goto_previous_start, "@class.outer")
      map(move_mode, "][", move.goto_next_end, "@class.outer")
      map(move_mode, "[]", move.goto_previous_end, "@class.outer")

      local function map_scope(key, action)
        local scope = "<Plug>(treesitter-scope)" .. key
        map(move_mode, scope, action, "@local.scope", "locals")
        vim.keymap.set(move_mode, key, function () return vim.wo.spell and key or scope end, {
          expr = true,
          desc = "Scope or spelling error",
        })
      end
      map_scope("]s", move.goto_next_start)
      map_scope("[s", move.goto_previous_start)
      map_scope("]S", move.goto_next_end)
      map_scope("[S", move.goto_previous_end)
    end,
  },
}
