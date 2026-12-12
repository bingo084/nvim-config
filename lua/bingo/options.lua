vim.o.number = true
vim.o.relativenumber = true
vim.o.mouse = "a"
vim.o.showmode = false
-- Sync clipboard between OS and Neovim.
vim.o.clipboard = "unnamedplus"
vim.o.breakindent = true
vim.o.smartindent = true
vim.o.wrap = false
vim.o.undofile = true
vim.o.ignorecase = true
vim.o.smartcase = true
vim.o.updatetime = 250
vim.o.timeoutlen = 300
vim.o.splitright = true
vim.o.splitbelow = true
vim.opt.switchbuf:append("useopen")
-- Sets how neovim will display certain whitespace in the editor.
vim.o.list = true
vim.o.listchars = "tab:  ,trail:·,nbsp:␣"
-- Preview substitutions live, as you type!
vim.o.inccommand = "split"
vim.o.cursorline = true
-- Let the host terminal supply the terminal-mode cursor color.
vim.o.guicursor = vim.o.guicursor:gsub("%-TermCursor", "")
-- Default terminal input to a vertical bar; applications may override it.
vim.opt.guicursor:append("t:ver25")
vim.o.scrolloff = 10
vim.o.hlsearch = true
vim.o.showmatch = true
vim.o.tabstop = 2
vim.o.shiftwidth = 2
vim.o.expandtab = true
vim.o.colorcolumn = "120"
vim.o.sessionoptions = "blank,buffers,curdir,folds,help,tabpages,winsize,winpos,terminal,localoptions"
