vim.bo.indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "") .. "\nsetlocal indentexpr<"
