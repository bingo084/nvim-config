local M = {}
---@type table<string, string>?
local colors
local transparency_active = false

local function kitty_colors()
  if not vim.env.KITTY_WINDOW_ID or vim.fn.executable("kitten") ~= 1 then
    return
  end
  local result = vim.system({
    "kitten",
    "@",
    "get-colors",
    "--match",
    "id:" .. vim.env.KITTY_WINDOW_ID,
  }, { text = true }):wait(1000)
  if result.code ~= 0 or not result.stdout then
    return
  end
  local parsed_colors = {}
  for name, color in result.stdout:gmatch("([%w_]+)%s+#(%x%x%x%x%x%x)") do
    parsed_colors[name] = color
  end
  return parsed_colors
end

-- Sidekick calls this before starting Codex, outside its short query deadline.
function M.prepare()
  colors = kitty_colors()
end

local function setup_transparency()
  if not vim.env.KITTY_WINDOW_ID then
    return
  end

  local group = vim.api.nvim_create_augroup("sidekick_codex_transparency")
  local function set_transparency(visible)
    if transparency_active == visible then
      return
    end
    transparency_active = visible
    -- Match the Codex composer and submitted prompt backgrounds.
    local settings = visible and "transparent_background_color1=#393947@0.84;transparent_background_color2=#42424f@0.84"
      or "transparent_background_color1;transparent_background_color2"
    vim.api.nvim_ui_send("\27]21;" .. settings .. "\7")
  end

  vim.api.nvim_create_autocmd({ "BufWinEnter", "BufWinLeave", "WinClosed", "TabEnter", "VimResume" }, {
    group = group,
    desc = "Set Kitty transparency while Sidekick Codex is visible",
    callback = vim.schedule_wrap(function ()
      local visible = vim.iter(vim.api.nvim_tabpage_list_wins(0)):any(function (win)
        local tool = vim.b[vim.api.nvim_win_get_buf(win)].sidekick_cli
        return tool and tool.name == "codex"
      end)
      set_transparency(visible)
    end),
  })
  vim.api.nvim_create_autocmd({ "VimLeavePre", "VimSuspend" }, {
    group = group,
    desc = "Restore Kitty transparency when leaving Neovim",
    callback = function () set_transparency(false) end,
  })
end

function M.setup()
  setup_transparency()

  -- Nvim's default handler reports black and white based on 'background'.
  -- Replace only that handler, retaining its behavior for other terminals.
  for _, autocmd in ipairs(vim.api.nvim_get_autocmds({ event = "TermRequest" })) do
    local fallback = autocmd.callback
    if autocmd.group_name == "nvim.terminal" and autocmd.desc == "Handles OSC foreground/background color requests"
      and autocmd.id and type(fallback) == "function" then
      vim.api.nvim_del_autocmd(autocmd.id)
      vim.api.nvim_create_autocmd("TermRequest", {
        group = autocmd.group,
        desc = "Report Kitty colors to Sidekick Codex",
        callback = function (ev)
          local tool = vim.b[ev.buf].sidekick_cli
          local command = ev.data.sequence:match("^\27%](1[01]);%?$")
          if tool and tool.name == "codex" and command then
            local color = colors and colors[command == "10" and "foreground" or "background"]
            local channel = vim.bo[ev.buf].channel
            if color and channel ~= 0 then
              local r, g, b = color:match("(%x%x)(%x%x)(%x%x)")
              vim.api.nvim_chan_send(
                channel, string.format("\27]%s;rgb:%s%s/%s%s/%s%s%s", command, r, r, g, g, b, b, ev.data.terminator)
              )
              return
            end
          end
          return fallback(ev)
        end,
      })
    end
  end
end

return M
