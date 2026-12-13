vim.keymap.set("n", "q", "<cmd>quit<CR>", { buf = 0, silent = true, desc = "Close Fugitive" })
vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "") .. "\nsilent! nunmap <buffer> q"
