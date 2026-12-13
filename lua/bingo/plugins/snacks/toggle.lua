local M = {}

---@param name "Loclist"|"Quickfix"
local function list_toggle(name)
  local loclist = name == "Loclist"
  return Snacks.toggle.new({
    name = name,
    get = function ()
      local opts = { winid = 0 }
      local list = loclist and vim.fn.getloclist(0, opts) or vim.fn.getqflist(opts)
      return list.winid ~= 0
    end,
    set = function ()
      require("quicker").toggle({ loclist = loclist, focus = true, open_cmd_mods = { split = "botright" } })
    end,
    notify = false,
  })
end

function M.setup()
  Snacks.toggle
    .new({
      name = "Blame",
      get = function () return require("gitsigns.config").config.current_line_blame end,
      set = function (state) require("gitsigns").toggle_current_line_blame(state) end,
    })
    :map("<leader>ob")
  Snacks.toggle
    .new({
      name = "Colorizer",
      get = function ()
        return package.loaded.colorizer ~= nil and require("colorizer").is_buffer_attached(0)
      end,
      set = function (state)
        if state then
          require("colorizer").attach_to_buffer(0)
        else
          require("colorizer").detach_from_buffer(0)
        end
      end,
    })
    :map("<leader>oc")
  Snacks.toggle
    .option("conceallevel", { off = 0, on = vim.o.conceallevel > 0 and vim.o.conceallevel or 2 })
    :map("<leader>oC")
  Snacks.toggle.dim():map("<leader>od")
  Snacks.toggle.diagnostics():map("<leader>oD")
  Snacks.toggle.zoom():map("<leader>of")
  Snacks.toggle.inlay_hints():map("<leader>oh")
  Snacks.toggle
    .new({
      name = "Illuminate",
      get = function () return not require("illuminate").is_paused() end,
      set = function () require("illuminate").toggle() end,
    })
    :map("<leader>oH")
  Snacks.toggle
    .new({
      name = "Indent Blankline",
      get = function () return require("ibl.config").get_config(-1).enabled end,
      set = function (state) require("ibl").update({ enabled = state }) end,
    })
    :map("<leader>oi")
  list_toggle("Loclist"):map("<leader>ol")
  Snacks.toggle.line_number():map("<leader>oL")
  list_toggle("Quickfix"):map("<leader>oq")
  Snacks.toggle.option("relativenumber"):map("<leader>or")
  Snacks.toggle
    .new({
      name = "Rainbow Delimiters",
      get = function ()
        return vim.g.loaded_rainbow_delimiters == true and require("rainbow-delimiters").is_enabled(0)
      end,
      set = function () require("rainbow-delimiters").toggle(0) end,
    })
    :map("<leader>oR")
  Snacks.toggle.option("spell"):map("<leader>os")
  Snacks.toggle.option("showtabline", { off = 0, on = 2 }):map("<leader>ot")
  Snacks.toggle.option("wrap"):map("<leader>ow")
  Snacks.toggle.zen():map("<leader>oz")
end

return M
