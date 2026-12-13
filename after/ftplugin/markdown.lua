vim.cmd("silent TableModeEnable")
vim.b.undo_ftplugin = (vim.b.undo_ftplugin or "")
  .. "\nif tablemode#IsActive() | silent call tablemode#Disable() | endif"
