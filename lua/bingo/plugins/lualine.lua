local color = require("catppuccin.palettes.frappe")
local mode = { "mode", icon = "" }
local diagnostics = {
  "diagnostics",
  symbols = { error = " ", warn = " ", info = " ", hint = "󱠂 " },
  padding = { left = 1, right = 0 },
}
local diff = {
  "diff",
  symbols = { added = " ", modified = " ", removed = " " },
  source = function ()
    local status = vim.b.gitsigns_status_dict
    if status then
      return { added = status.added, modified = status.changed, removed = status.removed }
    end
  end,
}
local lazy = { require("lazy.status").updates, cond = require("lazy.status").has_updates, color = { fg = color.peach } }
local mason = {
  function () return require("bingo.mason-update").get_text() end,
  icon = "󱁤",
  color = { fg = color.yellow },
}
local branch = { "branch", icon = { "", color = { fg = color.peach } } }
local git_status = {
  function () return require("bingo.git-status").get_text() end,
  color = function ()
    local level = require("bingo.git-status").get_level()
    return { fg = level == 3 and color.red or level == 2 and color.peach or color.yellow }
  end,
  padding = { left = 0, right = 1 },
}
local filetype = { "filetype", icon_only = true, padding = { left = 1, right = 0 } }
local filename = {
  "filename",
  file_status = false,
  color = function ()
    if vim.bo.modified then
      return { fg = color.peach }
    elseif vim.bo.readonly then
      return { fg = color.overlay1 }
    end
    local path = vim.api.nvim_buf_get_name(0)
    if vim.bo.buftype == "" and path ~= "" and vim.uv.fs_stat(path) == nil then
      return { fg = color.green }
    end
    return { fg = color.blue }
  end,
  padding = 0,
}
local modified_buffer = {
  function ()
    local current = vim.api.nvim_get_current_buf()
    local get = vim.api.nvim_get_option_value
    local opts = {}
    local count = 0
    -- getbufinfo({ bufmodified = 1 }) misses file format and encoding changes.
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
      opts.buf = buf
      if buf ~= current and get("modified", opts) and (get("buflisted", opts) or get("modifiable", opts)) then
        count = count + 1
      end
    end
    return count > 0 and count or ""
  end,
  icon = "󰙏",
  color = { fg = color.peach },
  padding = { left = 1, right = 0 },
}
local copilot = {
  "copilot",
  symbols = {
    status = {
      icons = { enabled = "", sleep = "", disabled = "", warning = "", unknown = "" },
      hl = {
        enabled = color.green,
        sleep = color.sky,
        disabled = color.subtext0,
        warning = color.peach,
        unknown = color.red,
      },
    },
    spinner_color = color.teal,
  },
  show_colors = true,
}

local group = vim.api.nvim_create_augroup("LualineRefresh")

-- Conform may read project files while resolving the available formatters.
local formatter_buf, formatter_names
local function invalidate_formatters()
  formatter_buf = nil
end

vim.api.nvim_create_autocmd(
  { "BufFilePost", "BufWritePost", "DirChanged", "FileChangedShellPost", "FileType", "FocusGained", "TermLeave" },
  { group = group, callback = invalidate_formatters }
)
vim.api.nvim_create_autocmd("User", {
  group = group,
  pattern = "VeryLazy",
  callback = function ()
    local registry = vim.npcall(require, "mason-registry")
    if registry then
      registry:on("package:install:success", invalidate_formatters)
      registry:on("package:uninstall:success", invalidate_formatters)
    end
  end,
})

local function get_formatter_names(buf)
  if formatter_buf ~= buf then
    local formatters = require("conform").list_formatters(buf)
    formatter_names = vim.tbl_map(function (formatter) return formatter.name end, formatters)
    formatter_buf = buf
  end
  return formatter_names
end

local language_server = {
  function ()
    local buf = vim.api.nvim_get_current_buf()
    local clients = vim.lsp.get_clients({ bufnr = buf })
    local client_names = {}
    for _, client in ipairs(clients) do
      if client.name ~= "copilot" then
        table.insert(client_names, client.name)
      end
    end
    vim.list_extend(client_names, get_formatter_names(buf))
    if #client_names == 0 then
      return ""
    end
    return "[" .. table.concat(vim.list.unique(client_names), ", ") .. "]"
  end,
}

local function ignore_focus()
  return vim.fn.win_gettype() == "popup" and vim.bo.buftype ~= "acwrite"
end

vim.api.nvim_create_autocmd("WinEnter", {
  group = group,
  callback = vim.schedule_wrap(function ()
    -- Lualine's tab-wide refresh skips floating windows.
    if package.loaded.lualine and ignore_focus() then
      package.loaded.lualine.refresh({ scope = "window", place = { "statusline" }, force = true })
    end
  end),
})
vim.api.nvim_create_autocmd({ "RecordingEnter", "RecordingLeave" }, {
  group = group,
  callback = function ()
    if package.loaded.lualine then
      package.loaded.lualine.refresh({ place = { "statusline" } })
    end
  end,
})
local recording = {
  function () return vim.fn.reg_recording() end,
  icon = "",
  color = { fg = color.maroon },
  padding = { left = 2, right = 0 },
}

return {
  "nvim-lualine/lualine.nvim",
  dependencies = {
    "nvim-tree/nvim-web-devicons",
    "AndreM222/copilot-lualine",
  },
  opts = {
    options = {
      component_separators = { left = "", right = "" },
      section_separators = { left = "", right = "" },
      globalstatus = true,
      ignore_focus = ignore_focus,
    },
    sections = {
      lualine_a = { mode },
      lualine_b = { branch, git_status },
      lualine_c = { filetype, filename, modified_buffer, diagnostics, recording },
      lualine_x = { diff, mason, lazy },
      lualine_y = { language_server, copilot, "encoding", "fileformat" },
      lualine_z = { { "progress", padding = { left = 1 } }, "location" },
    },
    extensions = { "lazy", "man", "mason", "nvim-dap-ui" },
  },
  event = "VeryLazy",
}
