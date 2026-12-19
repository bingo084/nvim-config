---@type LazySpec
return {
  {
    "stevearc/conform.nvim",
    ---@type conform.setupOpts
    opts = {
      formatters_by_ft = {
        fish = { "fish_indent" },
        go = { "goimports", lsp_format = "last" },
        yaml = { "yamlfmt" },
        sh = { "shfmt" },
        markdown = { "markdownlint" },
        nix = { "alejandra" },
        javascript = { "prettierd" },
        javascriptreact = { "prettierd" },
        typescript = { "prettierd" },
        typescriptreact = { "prettierd" },
        sql = { "sql_formatter" },
      },
      formatters = {
        alejandra = {
          cwd = function (_, ctx) return vim.fs.root(ctx.dirname, "alejandra.toml") end,
        },
        sql_formatter = {
          prepend_args = function (_, ctx)
            local first_line = vim.api.nvim_buf_get_lines(ctx.buf, 0, 1, false)[1] or ""
            local language = first_line:lower():match("^%s*%-%-%s*dialect%s*:%s*(%w+)")
            return language and { "--language", language } or {}
          end,
        },
      },
      default_format_opts = {
        lsp_format = "fallback",
      },
    },
    keys = {
      {
        "<leader>lf",
        function () require("conform").format({ async = true }) end,
        mode = { "n", "x" },
        desc = "Format",
      },
    },
  },
  {
    "zapling/mason-conform.nvim",
    enabled = not require("bingo.utils").is_nixos,
    config = true,
    event = "VeryLazy",
  },
}
