local function map(mode, key, action, desc)
  local opts = { desc = desc }
  vim.keymap.set(mode, key, action, opts)
end
-- Remap space as leader key
vim.g.mapleader = " "
map({ "n", "x", "o" }, "<Space>", "<Nop>", "Leader Key")
-- Distinguish <C-m> from <CR>, <C-i> from <Tab>
map("n", "<CR>", "<CR>", "Enter")
map("n", "<C-i>", "<C-i>", "Tab")
-- Keep the native mapping when Harpoon owns <C-l> on reload.
local clear = vim.fn.maparg("<C-l>", "n", false, true).rhs
if clear then map("n", "<Esc>", clear, "Clear Highlight") end
map("i", "<S-CR>", "<Esc>o", "New Line")
-- Press jk fast to enter
map("i", "jk", "<ESC>", "Esc")
-- Easier move header and tail
map({ "n", "x" }, "<S-h>", "^", "Goto Line Head")
map({ "n", "x" }, "<S-l>", "$", "Goto Line End")
-- Easier indent
map("x", ">", ">gv", "Increase indent")
map("x", "<", "<gv", "Decrease indent")
-- Move text up and down
local function map_move(key, down)
  local desc = down and "Move Line Down" or "Move Line Up"
  local function at_edge()
    local edge = down and vim.fn.line("$") or 1
    return vim.fn.line(".") == edge or vim.fn.line("v") == edge
  end
  map({ "n", "i" }, key, function ()
    if at_edge() then return end
    -- Reindenting changes the prefix, so keep the byte distance from the end.
    local tail = #vim.api.nvim_get_current_line() - vim.pos.cursor().col
    vim.cmd.move(down and ".+1" or ".-2")
    vim.cmd.normal({ "==", bang = true })
    local col = math.max(0, #vim.api.nvim_get_current_line() - tail)
    vim.api.nvim_win_set_cursor(0, { vim.fn.line("."), col })
  end, desc)
  vim.keymap.set("v", key, function ()
    if at_edge() then return "<Ignore>" end
    return down and "<Esc><cmd>'<,'>m '>+1<CR>gv=gv" or "<Esc><cmd>'<,'>m '<-2<CR>gv=gv"
  end, { expr = true, desc = desc })
end
map_move("<C-A-j>", true)
map_move("<C-A-k>", false)
-- Quit write and quit
map("n", "<leader>w", "<cmd>w<CR>", "Write")
map("n", "<leader>W", "<cmd>wall<CR>", "Write All")
map("n", "<leader>q", "<cmd>qall<CR>", "Quit all")
map("n", "<leader>Q", "<cmd>qall!<CR>", "Quit all force")
-- Tab
local function cycle_tab(offset)
  local current, total = vim.fn.tabpagenr(), vim.fn.tabpagenr("$")
  vim.cmd.tabnext((current - 1 + offset) % total + 1)
end
map("n", "]t", function () cycle_tab(vim.v.count1) end, "Next [T]ab")
map("n", "[t", function () cycle_tab(-vim.v.count1) end, "Prev [T]ab")
-- Readline-style command-line keybindings
map("c", "<C-a>", "<Home>", "Beginning of line")
map("c", "<C-f>", "<Right>", "Forward char")
map("c", "<C-b>", "<Left>", "Backward char")
map("c", "<C-d>", "<Del>", "Delete char forward")
map("c", "<C-k>", function ()
  local line = vim.fn.getcmdline()
  local pos = vim.fn.getcmdpos()
  vim.fn.setcmdline(line:sub(1, pos - 1))
end, "Delete to end of line"
)
map("c", "<A-f>", "<S-Right>", "Forward word")
map("c", "<A-b>", "<S-Left>", "Backward word")
