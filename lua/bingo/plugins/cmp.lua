---@param ctx blink.cmp.DrawItemContext
local function kind_highlight(ctx)
  if ctx.source_name == "Path" then
    local _, hl = require("nvim-web-devicons").get_icon(ctx.label)
    return hl or ctx.kind_hl
  end
  return ctx.kind_hl
end

---@type LazySpec
return {
  "saghen/blink.cmp",
  dependencies = {
    "rafamadriz/friendly-snippets",
    "onsails/lspkind.nvim",
    "moyiz/blink-emoji.nvim",
    "MahanRahmati/blink-nerdfont.nvim",
  },
  ---@type blink.cmp.Config
  opts = {
    keymap = {
      ["<C-d>"] = { function (cmp) return cmp.select_next({ count = 5 }) end, "fallback" },
      ["<C-u>"] = { function (cmp) return cmp.select_prev({ count = 5 }) end, "fallback" },
      ["<C-j>"] = { "snippet_forward", "fallback" },
      ["<C-k>"] = { "snippet_backward", "fallback" },
      ["<C-b>"] = false,
      ["<C-f>"] = false,
    },
    completion = {
      ---@type Partial<blink.cmp.CompletionListConfig>
      list = {
        ---@type Partial<blink.cmp.CompletionListSelectionConfig>
        selection = { auto_insert = false },
      },
      ---@type Partial<blink.cmp.CompletionMenuConfig>
      menu = {
        border = "rounded",
        draw = {
          columns = {
            { "label", "label_description", gap = 1 },
            { "kind_icon" },
            { "kind" },
            { "source_name" },
          },
          components = {
            kind_icon = {
              text = function (ctx)
                local icon = require("lspkind").symbol_map[ctx.kind] or ""
                if ctx.source_name == "Path" then
                  icon = require("nvim-web-devicons").get_icon(ctx.label) or icon
                end
                return icon .. ctx.icon_gap
              end,
              highlight = kind_highlight,
            },
            kind = { highlight = kind_highlight },
            source_name = {
              text = function (ctx) return "[" .. ctx.source_name .. "]" end,
            },
          },
        },
      },
      ---@type Partial<blink.cmp.CompletionDocumentationConfig>
      documentation = {
        auto_show = true,
        ---@type Partial<blink.cmp.CompletionDocumentationWindowConfig>
        window = { border = "rounded" },
      },
    },
    ---@type Partial<blink.cmp.SourceConfig>
    sources = {
      default = { "lsp", "path", "snippets", "buffer", "emoji", "nerdfont" },
      per_filetype = {
        sql = { inherit_defaults = true, "dadbod" },
      },
      providers = {
        emoji = {
          name = "Emoji",
          module = "blink-emoji",
          score_offset = -3,
        },
        nerdfont = {
          name = "Nerd Fonts",
          module = "blink-nerdfont",
          score_offset = -3,
        },
        dadbod = {
          name = "Dadbod",
          module = "vim_dadbod_completion.blink",
          score_offset = 100,
        },
      },
    },
    ---@type Partial<blink.cmp.CmdlineConfig>
    cmdline = {
      keymap = {
        ["<C-d>"] = { function (cmp) return cmp.select_next({ count = 5 }) end, "fallback" },
        ["<C-u>"] = { function (cmp) return cmp.select_prev({ count = 5 }) end, "fallback" },
        ["<C-f>"] = { "select_and_accept", "fallback" },
      },
    },
  },
  opts_extend = { "sources.default" },
  event = { "InsertEnter", "CmdlineEnter" },
}
