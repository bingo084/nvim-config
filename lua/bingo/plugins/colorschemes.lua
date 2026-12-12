---@type LazySpec
return {
  { "morhetz/gruvbox", lazy = true, version = false },
  { "folke/tokyonight.nvim", lazy = true },
  { "Mofiqul/dracula.nvim", lazy = true },
  {
    "catppuccin/nvim",
    lazy = true,
    version = false,
    init = function () vim.cmd.colorscheme("catppuccin-nvim") end,
    name = "catppuccin",
    opts = {
      flavour = "auto",
      background = { light = "latte", dark = "frappe" },
      transparent_background = true,
      float = { transparent = true, solid = true },
      show_end_of_buffer = true,
      term_colors = true,
      auto_integrations = true,
    },
  },
  {
    "Mofiqul/vscode.nvim",
    lazy = true,
    init = function ()
      -- vim.cmd.colorscheme("vscode")
			-- Illuminate color
			-- vim.api.nvim_set_hl(0, "IlluminatedWordText", { bg = "#474747" })
			-- vim.api.nvim_set_hl(0, "IlluminatedWordRead", { bg = "#474747" })
			-- vim.api.nvim_set_hl(0, "IlluminatedWordWrite", { bg = "#474747" })

    end,
    config = function () vim.g.vscode_italic_comment = 1 end,
  },
  { "tomasiser/vim-code-dark", lazy = true },
  {
    "martinsione/darkplus.nvim",
    lazy = true,
    config = function ()
      -- Darkplus runs :highlight clear after setting g:colors_name.
      vim.api.nvim_create_autocmd("ColorScheme", {
        group = vim.api.nvim_create_augroup("DarkplusColorsName"),
        pattern = "darkplus",
        callback = function (ev) vim.g.colors_name = ev.match end,
      })
    end,
  },
  {
    "navarasu/onedark.nvim",
    lazy = true,
    opts = {
      style = "darker",
    },
  },
}
