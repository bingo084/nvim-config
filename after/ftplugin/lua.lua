vim.keymap.set("n", "<leader>rr", "<cmd>luafile %<cr>", { buf = 0, desc = "Current Luafile" })
vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "") .. "\nsilent! nunmap <buffer> <leader>rr"
