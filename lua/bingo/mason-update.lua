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
  local previous = count
  count = vim.iter(registry.get_installed_packages()):filter(function (pkg)
    return pkg:get_installed_version() ~= pkg:get_latest_version()
  end):count()
  if count ~= previous and package.loaded.lualine then
    package.loaded.lualine.refresh({ place = { "statusline" } })
  end
end

local function check()
  registry.refresh(function (success, updated)
    -- Cache hits and failed refreshes both skip update:success.
    if not success or #updated == 0 then
      vim.schedule(update_count)
    end
  end)
end

local timer = vim.uv.new_timer()
if timer then
  timer:start(0, 3600000, vim.schedule_wrap(check))
end

local on_package_change = Snacks.util.debounce(update_count, { ms = 100 })
registry:on("update:success", vim.schedule_wrap(update_count))
registry:on("package:install:success", on_package_change)
registry:on("package:uninstall:success", on_package_change)

vim.api.nvim_create_autocmd("VimLeave", {
  callback = function ()
    if timer and not timer:is_closing() then
      timer:stop()
      timer:close()
    end
  end,
})

return M
