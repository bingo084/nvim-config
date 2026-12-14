---@type LazySpec
return {
  {
    "mfussenegger/nvim-lint",
    config = function ()
      local lint = require("lint")
      lint.linters_by_ft = { markdown = { "markdownlint" } }

      local function lint_after_edit(buf)
        local tick = vim.api.nvim_buf_get_changedtick(buf)
        vim.defer_fn(function ()
          if not vim.api.nvim_buf_is_loaded(buf) or vim.api.nvim_buf_get_changedtick(buf) ~= tick then
            return
          end
          if vim.bo[buf].buftype == "" then
            vim.api.nvim_buf_call(buf, lint.try_lint)
          end
        end, 250)
      end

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
          if args.event == "TextChanged" and lint.linters_by_ft[vim.bo[args.buf].filetype] then
            lint_after_edit(args.buf)
          else
            lint.try_lint()
          end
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
