---@type LazySpec
return {
  {
    "mfussenegger/nvim-lint",
    config = function ()
      local lint = require("lint")
      lint.linters_by_ft = { markdown = { "markdownlint" } }

      local function is_empty()
        return vim.api.nvim_buf_line_count(0) == 1 and vim.api.nvim_get_current_line() == ""
      end

      -- A running check may finish after the buffer was cleared.
      lint.linters.markdownlint = require("lint.util").wrap(lint.linters.markdownlint, function (diagnostic)
        if not is_empty() then return diagnostic end
      end)

      ---@param buf integer
      local function can_lint(buf)
        local bo = vim.bo[buf]
        if bo.buftype ~= "" then return false end
        local ft = bo.filetype
        local names = lint.linters_by_ft[ft] ---@type string[]?
        if names then return #names > 0 end
        if not ft:find(".", 1, true) then return false end
        -- nvim-lint also matches individual parts of compound filetypes.
        for part in ft:gmatch("[^.]+") do
          local linters = lint.linters_by_ft[part]
          if linters and #linters > 0 then return true end
        end
        return false
      end

      local function lint_after_edit(buf)
        local tick = vim.api.nvim_buf_get_changedtick(buf)
        vim.defer_fn(function ()
          if not vim.api.nvim_buf_is_loaded(buf) or vim.api.nvim_buf_get_changedtick(buf) ~= tick then
            return
          end
          if can_lint(buf) then
            vim.api.nvim_buf_call(buf, lint.try_lint)
          end
        end, 250)
      end

      vim.api.nvim_create_autocmd({ "BufReadPost", "BufNewFile", "TextChanged" }, {
        group = vim.api.nvim_create_augroup("nvim-lint"),
        callback = function (args)
          if not can_lint(args.buf) then
            return
          end
          -- markdownlint reports MD012 for an empty buffer.
          if is_empty() then
            vim.diagnostic.reset(lint.get_namespace("markdownlint"), args.buf)
            return
          end
          if args.event == "TextChanged" then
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
    enabled = not require("bingo.utils").is_nixos,
    config = true,
    event = "VeryLazy",
  },
}
