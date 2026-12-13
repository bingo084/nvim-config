---@type LazySpec
return {
  "catgoose/nvim-colorizer.lua",
  event = { "BufReadPre", "BufNewFile" },
  opts = {
    buftypes = { "" },
    filetypes = {
      "*",
      "!bigfile",
      css = {
        parsers = {
          names = { enable = true },
          hwb = { enable = true },
          lab = { enable = true },
          lch = { enable = true },
          css_color = { enable = true },
        },
      },
      qml = {
        -- QML uses #AARRGGBB and Qt color functions use different scales from CSS.
        parsers = {
          names = { enable = true },
          hex = { hash_aarrggbb = true },
          rgb = { enable = false },
          hsl = { enable = false },
        },
      },
    },
    options = {
      parsers = {
        css = true,
        names = { enable = false },
        hex = { aarrggbb = false },
      },
      display = {
        mode = "virtualtext",
        virtualtext = { position = "before" },
        disable_document_color = false,
      },
    },
  },
}
