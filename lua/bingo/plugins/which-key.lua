---@param pattern string
---@param icon string
---@param color wk.Icon["color"]
---@return wk.IconRule
local function rule(pattern, icon, color)
  return { pattern = pattern, icon = icon, color = color }
end

---@type LazySpec
return {
  "folke/which-key.nvim",
  ---@type Partial<wk.Opts>
  opts = {
    preset = "modern",
    ---@type wk.Spec[]
    spec = {
      { "<leader>a", group = "AI" },
      { "<leader>b", group = "Buffer" },
      { "<leader>c", group = "Copilot" },
      { "<leader>d", group = "Debug" },
      { "<leader>f", group = "Find" },
      { "<leader>g", group = "Git" },
      { "<leader>i", group = "Inline" },
      { "<leader>l", group = "Lsp" },
      { "<leader>m", group = "Markdown" },
      { "<leader>n", group = "Notification" },
      { "<leader>o", group = "Options" },
      { "<leader>p", group = "Plugin" },
      { "<leader>r", group = "Reload" },
      { "<leader>s", group = "Session/Snip" },
      { "<leader>t", group = "Terminal" },
      { "<leader>T", group = "Treesitter" },
      { "<leader>x", group = "Extract" },
    },
    icons = {
      rules = {
        -- Buffer
        rule("delete", "󰆴", "red"),
        -- Copilot
        rule("panel", "", "blue"),
        rule("list", "", "cyan"),
        rule("copilot", "", "green"),
        rule("close", "󱎘", "red"),
        -- Debug
        rule("breakpoint", "", "red"),
        rule("continue", "", "green"),
        rule("run last", "", "green"),
        rule("step into", "", "green"),
        rule("step out", "", "green"),
        rule("step over", "", "green"),
        rule("repl$", "", "blue"),
        rule("ui$", "󰙵", "cyan"),
        -- Find
        rule("command", "", "purple"),
        rule("color", "", "orange"),
        rule("errors$", "", "red"),
        rule("grep", "󱎸", "azure"),
        rule("help", "󰋗", "blue"),
        rule("highlight", "", "orange"),
        rule("icon", "󰞅", "yellow"),
        rule("^jumps$", "", "cyan"),
        rule("keymap", "󰌌", "azure"),
        rule("config", "", "blue"),
        rule("^man ", "󱚊", "cyan"),
        rule("project", "", "blue"),
        rule("resume", "", "green"),
        rule("scratch", "", "yellow"),
        rule("^todo", "", "yellow"),
        rule("word", "", "azure"),
        rule("zoxide", "", "yellow"),
        rule("history", "", "cyan"),
        -- Git
        rule("git", "󰊢", "red"),
        rule("blame", "", "orange"),
        rule("preview", "", "azure"),
        rule("reset", "", "red"),
        rule("stage", "", "green"),
        rule("browse", "", "orange"),
        rule("diff", "", "yellow"),
        rule("status", "󱖫", "blue"),
        rule("log", "", "cyan"),
        -- Inline
        rule("inline", "󰊈", "purple"),
        rule("variable", "󰫧", "orange"),
        rule("function", "󰊕", "blue"),
        -- Lsp
        rule("lsp", "󰒋", "orange"),
        rule("diagnostic", "󰒡", "red"),
        rule("incoming calls", "", "green"),
        rule("outgoing calls", "", "blue"),
        rule("info", "", "blue"),
        rule("install", "󰏓", "green"),
        rule("rename", "󰑕", "orange"),
        -- Markdown
        rule("markdown", "󰍔", "cyan"),
        -- Notification
        rule("dismiss", "󱎘", "red"),
        -- Options
        rule("option", "", "yellow"),
        -- Plugin
        rule("plugin", "", "orange"),
        rule("check", "", "azure"),
        rule("home", "", "green"),
        rule("^profile$", "", "orange"),
        rule("update", "󰏕", "red"),
        -- Reload
        rule("load", "󰦛", "cyan"),
        rule("luafile", "󰢱", "blue"),
        -- Session
        rule("save", "", "green"),
        -- Terminal
        rule("btop", "󰨇", "cyan"),
        rule("docker", "󰡨", "blue"),
        -- Extract
        rule("extract", "", "yellow"),
        rule("^block", "󰆧", "blue"),
        -- Other
        rule("news", "", "blue"),
        rule("replace", "", "orange"),
        rule("treesitter", "", "green"),
        rule("write", "", "green"),
      },
    },
  },
  config = function (_, opts)
    local icons = require("which-key.icons")
    icons.rules = vim.iter(icons.rules):filter(function (item)
      return item.plugin ~= "snacks.nvim" and item.plugin ~= "noice.nvim"
    end):totable()
    require("which-key").setup(opts)
  end,
  event = "VeryLazy",
}
