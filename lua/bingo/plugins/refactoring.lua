local block_types = { block = true, statement_block = true, compound_statement = true }

local function extract_block(to_file)
  local pos = vim.pos.cursor()
  local col = math.max(pos.col, vim.fn.match(vim.api.nvim_get_current_line(), [[\S]]))
  local node = vim.treesitter.get_node({ pos = { pos.row, col } })
  while node and not block_types[node:type()] do
    node = node:parent()
  end

  -- Use the statements inside the block, excluding braces and keywords.
  local first = node and node:named_child(0)
  local last = node and first and node:named_child(node:named_child_count() - 1)
  if not first or not last then
    vim.notify("No block to extract", vim.log.levels.INFO)
    return
  end
  local row1, col1 = first:start()
  local row2, col2 = last:end_()
  local top, start, bottom, stop = vim.range(0, row1, col1, row2, col2):to_mark()
  local inline = vim.fn.getline(top):sub(1, start):find("%S") or vim.fn.getline(bottom):sub(stop + 2):find("%S")
  vim.api.nvim_win_set_cursor(0, { top, start })
  vim.cmd.normal({ inline and "v" or "V", bang = true })
  vim.api.nvim_win_set_cursor(0, { bottom, stop })

  local refactor = require("refactoring")
  vim.cmd.normal({ to_file and refactor.extract_func_to_file() or refactor.extract_func(), bang = true })
end

local function operator(key, mode, desc, action)
  return { key, action, mode = mode, desc = desc, expr = true }
end

---@type LazySpec
return {
  "ThePrimeagen/refactoring.nvim",
  keys = {
    operator("<leader>xf", "x", "Function", function () return require("refactoring").extract_func() end),
    operator("<leader>xF", "x", "Function to file", function () return require("refactoring").extract_func_to_file() end),
    operator("<leader>xv", "x", "Variable", function () return require("refactoring").extract_var() end),
    operator("<leader>iv", { "n", "x" }, "Variable", function () return require("refactoring").inline_var() end),
    operator("<leader>if", "n", "Function", function () return require("refactoring").inline_func() end),
    { "<leader>xb", function () extract_block(false) end, desc = "Block" },
    { "<leader>xB", function () extract_block(true) end, desc = "Block to file" },
  },
}
