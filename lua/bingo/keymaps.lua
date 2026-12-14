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
-- Clear hlight search
map("n", "<Esc>", "<cmd>nohlsearch<Bar>diffupdate<Bar>normal! <C-l><CR>", "Clear Highlight")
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
  local opts = { expr = true, desc = down and "Move Line Down" or "Move Line Up" }
  local function at_edge()
    local edge = down and vim.fn.line("$") or 1
    return vim.fn.line(".") == edge or vim.fn.line("v") == edge
  end
  local function bind(mode, action)
    vim.keymap.set(mode, key, function ()
      return at_edge() and "<Ignore>" or action
    end, opts)
  end
  local target = down and ".+1" or ".-2"
  bind("n", "<cmd>m " .. target .. "<CR>==")
  bind("v", down and "<Esc><cmd>'<,'>m '>+1<CR>gv=gv" or "<Esc><cmd>'<,'>m '<-2<CR>gv=gv")
  map("i", key, function ()
    if at_edge() then return end
    -- Reindenting changes the prefix, so keep the byte distance from the end.
    local tail = #vim.api.nvim_get_current_line() - vim.pos.cursor().col
    vim.cmd.move(target)
    vim.cmd.normal({ "==", bang = true })
    local col = math.max(0, #vim.api.nvim_get_current_line() - tail)
    vim.api.nvim_win_set_cursor(0, { vim.fn.line("."), col })
  end, opts.desc)
end
map_move("<C-A-j>", true)
map_move("<C-A-k>", false)
-- Quit write and quit
map("n", "<leader>w", "<cmd>w<CR>", "Write")
map("n", "<leader>W", "<cmd>wall<CR>", "Write All")
map("n", "<leader>q", "<cmd>qall<CR>", "Quit all")
map("n", "<leader>Q", "<cmd>qall!<CR>", "Quit all force")
-- Tab
map("n", "]t", "<cmd>tabnext<CR>", "Next [T]ab")
map("n", "[t", "<cmd>tabprev<CR>", "Prev [T]ab")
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
