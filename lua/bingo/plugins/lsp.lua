local is_nixos = require("bingo.utils").is_nixos

local servers = {
  "bashls",
  "cssls",
  "emmylua_ls",
  "fish_lsp",
  "gopls",
  "html",
  "hyprls",
  "jsonls",
  "postgres_lsp",
  "qmlls",
  "rust_analyzer",
  "tailwindcss",
  "tombi",
  "ts_ls",
  "vue_ls",
  "yamlls",
}

---@type vim.lsp.ListOpts
local list_opts = {
  on_list = function (list)
    vim.list.unique(list.items, function (item)
      return table.concat({ item.filename, item.lnum, item.col, item.end_lnum, item.end_col }, "\0")
    end)
    vim.fn.setqflist({}, " ", list)
    vim.cmd(#list.items == 1 and "cfirst" or "botright copen")
  end,
}

---@type LazySpec
return {
  {
    "neovim/nvim-lspconfig",
    config = function ()
      vim.lsp.codelens.enable(true)
      vim.lsp.inlay_hint.enable(true)

      vim.diagnostic.config({
        update_in_insert = true,
        float = { border = "rounded" },
        jump = {
          on_jump = function (_, bufnr)
            vim.diagnostic.open_float({ bufnr = bufnr, scope = "cursor", focus = false })
          end,
        },
        signs = {
          text = {
            [vim.diagnostic.severity.ERROR] = "",
            [vim.diagnostic.severity.WARN] = "",
            [vim.diagnostic.severity.HINT] = "󱠂",
            [vim.diagnostic.severity.INFO] = "",
          },
        },
      })

      vim.keymap.del("n", { "gra", "gri", "grn", "grr", "grt", "grx" })

      local group = vim.api.nvim_create_augroup("UserLspConfig")
      vim.api.nvim_create_autocmd("LspAttach", {
        group = group,
        callback = function (ev)
          local function map(mode, key, action, desc)
            vim.keymap.set(mode, key, action, { buf = ev.buf, desc = desc })
          end
          map("n", "gd", vim.lsp.buf.definition, "Goto [D]efinition")
          map("n", "gD", vim.lsp.buf.declaration, "Goto [D]eclaration")
          map("n", "gI", function () vim.lsp.buf.implementation(list_opts) end, "Goto [I]mplementation")
          map("n", "gr", function ()
            vim.lsp.buf.references({ includeDeclaration = false }, list_opts)
          end, "Goto [R]eferences"
          )
          map("n", "gy", vim.lsp.buf.type_definition, "Goto Type Definition")
          map("n", "<leader>lc", vim.lsp.codelens.run, "Run Code Lens")
          map("n", "<leader>lk", vim.lsp.buf.incoming_calls, "Incoming Calls")
          map("n", "<leader>lj", vim.lsp.buf.outgoing_calls, "Outgoing Calls")
          map(
            { "n", "x", "i" }, "<A-Enter>", function () require("tiny-code-action").code_action({}) end, "Code Action"
          )
          map("n", "K", function ()
            local winid = require("ufo").peekFoldedLinesUnderCursor()
            if not winid then
              vim.lsp.buf.hover()
            end
          end, "Show Hover"
          )
          map("n", "<C-s>", vim.lsp.buf.signature_help, "Signature Help")
          local function scroll_map(key, row, desc)
            vim.keymap.set({ "n", "i", "s" }, key, function ()
              if require("noice.lsp").scroll(row) then
                return
              end
              local cmp = package.loaded["blink.cmp"]
              if not cmp then return key end
              local scroll = row > 0 and cmp.scroll_documentation_down or cmp.scroll_documentation_up
              if not scroll(math.abs(row)) then
                return key
              end
            end, { silent = true, expr = true, buf = ev.buf, desc = desc }
            )
          end
          scroll_map("<A-d>", 4, "Documentation Scroll Down")
          scroll_map("<A-u>", -4, "Documentation Scroll Up")
        end,
      })
      if is_nixos then
        vim.lsp.enable(servers)
        vim.lsp.enable("nixd")
      end
    end,
    event = { "BufReadPre", "BufNewFile" },
    keys = { { "<leader>li", "<cmd>checkhealth vim.lsp<CR>", desc = "Info" } },
  },
  {
    "jmbuhr/otter.nvim",
    lazy = true,
    opts = {},
    init = function ()
      vim.api.nvim_create_autocmd("FileType", {
        pattern = { "nix", "markdown" },
        callback = function (ev)
          if vim.bo[ev.buf].buflisted and vim.bo[ev.buf].buftype == "" then
            require("otter").activate(nil, true, ev.match == "nix")
          end
        end,
      })
    end,
  },
  {
    "mason-org/mason.nvim",
    enabled = not is_nixos,
    opts = {},
    keys = { { "<leader>lI", "<cmd>Mason<cr>", desc = "Installer" } },
  },
  {
    "mason-org/mason-lspconfig.nvim",
    enabled = not is_nixos,
    opts = {
      ensure_installed = servers,
    },
    event = { "BufReadPre", "BufNewFile" },
  },
  { "b0o/SchemaStore.nvim", lazy = true },
}
