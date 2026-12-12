-- https://github.com/kevinhwang91/nvim-ufo/issues/4#issuecomment-1514537245
local handler = function (virtText, lnum, endLnum, width, truncate, ctx)
  local newVirtText = {}
  local suffix = (" 󰁂 %d "):format(endLnum - lnum)
  local suffixWidth = vim.fn.strdisplaywidth(suffix)
  if width <= suffixWidth then
    return { { truncate(suffix, width), "MoreMsg" } }
  end

  local targetWidth = width - suffixWidth
  local curWidth = 0
  for _, chunk in ipairs(virtText) do
    local chunkWidth = vim.fn.strdisplaywidth(chunk[1], curWidth)
    if curWidth + chunkWidth > targetWidth then
      local text = truncate(chunk[1], targetWidth - curWidth)
      table.insert(newVirtText, { text, chunk[2] })
      curWidth = curWidth + vim.fn.strdisplaywidth(text, curWidth)
      break
    end
    table.insert(newVirtText, chunk)
    curWidth = curWidth + chunkWidth
  end

  local column = tonumber(vim.wo[ctx.winid].colorcolumn:match("^%d+")) or width
  local padding = math.min(column, width - 1) - curWidth - suffixWidth
  if padding > 0 then
    suffix = (" "):rep(math.floor(padding)) .. suffix
  end
  table.insert(newVirtText, { suffix, "MoreMsg" })
  return newVirtText
end
---@type LazySpec
return {
  "kevinhwang91/nvim-ufo",
  dependencies = { "kevinhwang91/promise-async" },
  version = false,
  init = function ()
    vim.o.foldcolumn = "1"
    vim.o.foldlevel = 99
    vim.o.foldlevelstart = 99
    vim.o.foldenable = true
    vim.o.fillchars = [[eob: ,fold: ,foldopen:,foldsep: ,foldclose:]]
  end,
  ---@type UfoConfig
  opts = {
    open_fold_hl_timeout = 200,
    close_fold_kinds_for_ft = {
      default = { "imports" },
    },
    preview = {
      win_config = { winblend = 0 },
      mappings = {
        scrollU = "<A-u>",
        scrollD = "<A-d>",
        jumpTop = "[",
        jumpBot = "]",
        switch = "K",
      },
    },
    fold_virt_text_handler = handler,
  },
  event = "VeryLazy",
  keys = {
    { "zr", function () require("ufo").openFoldsExceptKinds() end, desc = "Open folds" },
    { "zm", function () require("ufo").closeFoldsWith() end, desc = "Close folds" },
    { "zR", function () require("ufo").openAllFolds() end, desc = "Open all folds" },
    { "zM", function () require("ufo").closeAllFolds() end, desc = "Close all folds" },
    { "h", function () require("bingo.utils").h() end, desc = "Close Fold or move left" },
    { "l", function () require("bingo.utils").l() end, desc = "Open Fold or move right" },
  },
}
