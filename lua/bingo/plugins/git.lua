local function nav_hunk(lhs, direction)
  return function ()
    if vim.wo.diff then
      vim.cmd.normal({ vim.v.count1 .. lhs, bang = true })
      return
    end
    if vim.b.gitsigns_status_dict == nil then
      return
    end
    require("gitsigns").nav_hunk(direction)
  end
end

-- Gitsigns may still report a previous change just after its lines were deleted.
---@param hunk Gitsigns.Hunk.Hunk_Public
local function hunk_matches_buffer(hunk)
  local first = hunk.added.start
  local lines = vim.fn.getline(first, first + hunk.added.count - 1)
  if #lines ~= hunk.added.count then return false end
  if first == 1 and vim.bo.bomb then lines[1] = vim.fn.nr2char(0xFEFF) .. lines[1] end
  for i, text in ipairs(lines) do
    if hunk.lines[hunk.removed.count + i] ~= "+" .. text then return false end
  end
  return true
end

---@type LazySpec
return {
  {
    "tpope/vim-fugitive",
    version = false,
    cmd = {
      "G",
      "Git",
      "Ggrep",
      "Glgrep",
      "Gclog",
      "Gllog",
      "Gcd",
      "Glcd",
      "Gedit",
      "Gsplit",
      "Gvsplit",
      "Gtabedit",
      "Gpedit",
      "Gdrop",
      "Gread",
      "Gw",
      "Gwrite",
      "Gwq",
      "Gdiffsplit",
      "Gvdiffsplit",
      "Ghdiffsplit",
      "GMove",
      "GRename",
      "GDelete",
      "GRemove",
      "GUnlink",
      "GBrowse",
    },
    keys = {
      { "<leader>gg", "<cmd>Git<CR>", desc = "Status" },
    },
  },
  {
    "esmuellert/codediff.nvim",
    cmd = "CodeDiff",
    opts = {
      diff = { compute_moves = true },
      explorer = { initial_focus = "modified" },
      history = { initial_focus = "modified" },
      keymaps = {
        explorer = { select = "o" },
        history = { select = "o" },
      },
    },
    keys = {
      { "<leader>gd", "<cmd>CodeDiff<CR>", desc = "Diff View" },
      { "<leader>gl", "<cmd>CodeDiff history<CR>", desc = "Log" },
      { "<leader>gl", "<Esc><cmd>'<,'>CodeDiff history<CR>", mode = "x", desc = "Log Selection" },
      { "<leader>gL", "<cmd>CodeDiff history %<CR>", desc = "Log Current File" },
    },
  },
  {
    "lewis6991/gitsigns.nvim",
    opts = {
      preview_config = { border = "rounded" },
      on_attach = function (bufnr)
        local gitsigns = require("gitsigns")
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buf = bufnr, desc = desc })
        end
        map("n", "<leader>gb", function () gitsigns.blame_line({ full = true }) end, "Blame")
        map("n", "<leader>gp", gitsigns.preview_hunk, "Preview Hunk")
        map("n", "<leader>gr", gitsigns.reset_hunk, "Reset Hunk")
        map("n", "<leader>gs", gitsigns.stage_hunk, "Toggle Stage Hunk")
        local function range()
          return { vim.fn.line("."), vim.fn.line("v") }
        end
        map("x", "<leader>gr", function () gitsigns.reset_hunk(range()) end, "Reset Hunk")
        map("x", "<leader>gs", function () gitsigns.stage_hunk(range()) end, "Toggle Stage Hunk")
        map("n", "<leader>gR", gitsigns.reset_buffer, "Reset Buffer")
        map("n", "<leader>gS", function ()
          -- Refresh this buffer before deciding which way to toggle after a recent edit.
          require("gitsigns.async").run(function ()
            require("gitsigns.manager").update(bufnr)
            local cache = require("gitsigns.cache").cache[bufnr]
            if vim.api.nvim_get_current_buf() ~= bufnr or not cache or not cache.hunks then return end
            if #cache.hunks > 0 then
              gitsigns.stage_buffer()
            elseif cache.hunks_staged and #cache.hunks_staged > 0 then
              gitsigns.reset_buffer_index()
            end
          end):raise_on_error()
        end, "Toggle Stage Buffer")

        map({ "o", "x" }, "ih", function ()
          if vim.fn.mode() ~= "n" then vim.cmd.normal({ vim.keycode("<Esc>"), bang = true }) end
          local line = vim.fn.line(".")
          for _, hunk in ipairs(gitsigns.get_hunks(bufnr) or {}) do
            -- Pure deletions have a sign but no buffer lines to select.
            local first = hunk.added.start
            if first <= line and line < first + hunk.added.count and hunk_matches_buffer(hunk) then
              return gitsigns.select_hunk()
            end
          end
          -- An error aborts even a forced linewise operator such as dVih.
          vim.api.nvim_echo({ { "No hunk to select" } }, false, { err = true })
        end, "Inner Hunk")
      end,
    },
    keys = {
      { "]c", nav_hunk("]c", "next"), desc = "Next Change(hunk)" },
      { "[c", nav_hunk("[c", "prev"), desc = "Prev Change(hunk)" },
    },
    event = "VeryLazy",
  },
}
