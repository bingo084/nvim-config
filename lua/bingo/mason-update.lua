local M = {}
local count = 0

function M.get_text()
  return count > 0 and tostring(count) or ""
end

local registry = vim.npcall(require, "mason-registry")
if not registry then
  return M
end

local function update_count()
  count = vim.iter(registry.get_installed_packages()):filter(function (pkg)
    return pkg:get_installed_version() ~= pkg:get_latest_version()
  end):count()
  if package.loaded.lualine then
    package.loaded.lualine.refresh({ place = { "statusline" } })
  end
end

local function check()
  registry.refresh(function (success, updated)
    -- A cache hit skips the update:success event.
    if success and #updated == 0 then
      update_count()
    end
  end)
end

local scheduled_check = vim.schedule_wrap(check)
local timer = vim.uv.new_timer()
if timer then
  timer:start(0, 3600000, scheduled_check)
end

registry:on("update:success", vim.schedule_wrap(update_count))
registry:on("package:install:success", scheduled_check)
registry:on("package:uninstall:success", scheduled_check)

vim.api.nvim_create_autocmd("VimLeave", {
  callback = function ()
    if timer and not timer:is_closing() then
      timer:stop()
      timer:close()
    end
  end,
})

return M
