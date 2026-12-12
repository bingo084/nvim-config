---@type vim.lsp.Config
return {
  init_options = {
    plugins = {
      {
        name = "@vue/typescript-plugin",
        location = vim.fn.expand("$MASON/packages/vue-language-server"),
        languages = { "javascript", "typescript", "vue" },
      },
    },
    preferences = {
      preferTypeOnlyAutoImports = true,
    },
  },
  filetypes = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
    "vue",
  },
}
