---@type LazySpec
return {
  {
    "mfussenegger/nvim-lint",
    config = function ()
      local lint = require("lint")
      lint.linters_by_ft = { markdown = { "markdownlint" } }
      vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile", "TextChanged" }, {
        group = vim.api.nvim_create_augroup("nvim-lint"),
        callback = function (args)
          if vim.bo[args.buf].buftype ~= "" then
            return
          end
          -- markdownlint reports MD012 for an empty new buffer.
          if args.event == "BufNewFile" and vim.fn.wordcount().bytes == 0 then
            return
          end
          lint.try_lint()
        end,
        desc = "Lint on file open, creation, and text changes",
      })
    end,
    event = { "BufReadPost", "BufNewFile" },
    keys = {
      { "<leader>ld", vim.diagnostic.open_float, desc = "Diagnostic" },
      { "<leader>ll", vim.diagnostic.setloclist, desc = "Loclist" },
      { "<leader>lq", vim.diagnostic.setqflist, desc = "Qflist" },
    },
  },
  {
    "rshkarin/mason-nvim-lint",
    config = true,
    event = "VeryLazy",
  },
}
