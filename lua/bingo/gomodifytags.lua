local M = {}

---@alias GomodifytagsTransform "snakecase" | "camelcase" | "lispcase" | "pascalcase" | "titlecase" | "keep"

---@class GomodifytagsConfig
---@field default_tag        string
---@field skip_unexported    boolean
---@field sort               boolean
---@field fallback_transform GomodifytagsTransform
---@field tag_transforms     table<string, GomodifytagsTransform>
---@field tag_templates      table<string, string>                {field} is replaced by the transformed field name
local defaults = {
  default_tag = "json",
  skip_unexported = true,
  sort = true,
  fallback_transform = "camelcase",
  tag_transforms = {
    json = "camelcase",
    yaml = "camelcase",
    gorm = "snakecase",
    db = "snakecase",
    xml = "pascalcase",
    mapstructure = "snakecase",
    toml = "snakecase",
    form = "snakecase",
    binding = "snakecase",
  },
  tag_templates = {},
}

M.config = vim.deepcopy(defaults)

local MASON_PKG = "gomodifytags"

local function is_available()
  return vim.fn.executable(MASON_PKG) == 1
end

local function try_mason_install()
  local registry = vim.npcall(require, "mason-registry")
  if not registry then
    vim.notify(
      "gomodifytags: not found. Install via Mason or 'go install github.com/fatih/gomodifytags@latest'",
      vim.log.levels.WARN
    )
    return
  end

  registry.refresh(vim.schedule_wrap(function ()
      local pkg = vim.npcall(registry.get_package, MASON_PKG)
      if not pkg then
        vim.notify("gomodifytags: not available in Mason registry", vim.log.levels.ERROR)
        return
      end
      if pkg:is_installed() or pkg:is_installing() then
        return
      end
      vim.notify("gomodifytags: installing via Mason...")
      pkg:install():once(
        "closed",
        vim.schedule_wrap(function ()
          if pkg:is_installed() then
            vim.notify("gomodifytags: installed successfully")
          else
            vim.notify("gomodifytags: installation failed, check :MasonLog", vim.log.levels.ERROR)
          end
        end)
      )
    end))
end

if not is_available() then
  try_mason_install()
end

local function get_struct_name()
  local node = vim.treesitter.get_node()
  while node do
    if node:type() == "type_spec" then
      local type_node = node:field("type")[1]
      local name_node = node:field("name")[1]
      if type_node and type_node:type() == "struct_type" and name_node then
        return vim.treesitter.get_node_text(name_node, 0)
      end
    end
    node = node:parent()
  end
  return nil
end

local function get_transform(tag)
  return M.config.tag_transforms[tag] or M.config.fallback_transform
end

local function build_cmd(file, action, tag, scope, override)
  local cmd = { "gomodifytags", "-file", file, "-modified", "-format", "json" }

  if scope.line1 and scope.line2 then
    vim.list_extend(cmd, { "-line", scope.line1 .. "," .. scope.line2 })
  elseif scope.struct_name then
    vim.list_extend(cmd, { "-struct", scope.struct_name })
  else
    return nil
  end

  if action == "add" then
    vim.list_extend(cmd, { "-add-tags", tag })
    vim.list_extend(cmd, { "-transform", get_transform(tag) })
    local template = M.config.tag_templates[tag]
    if template then
      vim.list_extend(cmd, { "-template", template })
    end
  elseif action == "remove" then
    vim.list_extend(cmd, { "-remove-tags", tag })
  elseif action == "clear" then
    table.insert(cmd, "-clear-tags")
  end

  if M.config.skip_unexported then
    table.insert(cmd, "-skip-unexported")
  end
  if override then
    table.insert(cmd, "-override")
  end
  if M.config.sort then
    table.insert(cmd, "-sort")
  end

  return cmd
end

---@async
---@return { start?: integer, lines?: string[] }?
local function execute(cmd, stdin)
  local job = vim.async.await(3, vim.system, cmd, { text = true, stdin = stdin })
  vim.async.await(vim.schedule)
  if job.code ~= 0 then
    vim.notify("gomodifytags: " .. (job.stderr or "unknown error"), vim.log.levels.ERROR)
    return
  end

  local result = vim.npcall(vim.json.decode, job.stdout)
  if not result then
    vim.notify("gomodifytags: failed to parse output", vim.log.levels.ERROR)
    return
  end
  if result.errors then
    vim.notify("gomodifytags: " .. vim.inspect(result.errors), vim.log.levels.ERROR)
    return
  end
  return result
end

local function resolve_scope(cmd_opts)
  if cmd_opts.range > 0 then
    return { line1 = cmd_opts.line1, line2 = cmd_opts.line2 }
  end

  local struct_name = get_struct_name()
  if struct_name then
    return { struct_name = struct_name }
  end

  local line = vim.fn.line(".")
  return { line1 = line, line2 = line }
end

local function parse_tags(fargs)
  local tags = {}
  for _, arg in ipairs(fargs) do
    for tag in arg:gmatch("[^,]+") do
      table.insert(tags, tag)
    end
  end
  return tags
end

local function run(cmd_opts, action, tags)
  if not is_available() then
    vim.notify("gomodifytags: not installed. Run :MasonInstall gomodifytags", vim.log.levels.ERROR)
    return
  end
  local buf = vim.api.nvim_get_current_buf()
  local file = vim.api.nvim_buf_get_name(buf)
  if file == "" then
    vim.notify("gomodifytags: buffer has no file", vim.log.levels.ERROR)
    return
  end

  local scope = resolve_scope(cmd_opts)
  local tick = vim.api.nvim_buf_get_changedtick(buf)
  local lines = vim.api.nvim_buf_get_lines(buf, 0, -1, false)
  vim.async.run(function ()
    -- Apply each tag to the same snapshot, then write one undoable edit.
    local first, last = #lines + 1, 0
    for _, tag in ipairs(tags) do
      local cmd = build_cmd(file, action, tag, scope, cmd_opts.bang)
      if not cmd then
        return
      end

      -- -modified expects the file name, byte count and contents, separated by newlines.
      local content = table.concat(lines, "\n")
      local stdin = ("%s\n%d\n%s"):format(file, #content, content)
      local result = execute(cmd, stdin)
      if not result or not result.lines or not result.start or not vim.api.nvim_buf_is_loaded(buf) then
        return
      end
      if vim.api.nvim_buf_get_name(buf) ~= file or vim.api.nvim_buf_get_changedtick(buf) ~= tick then
        vim.notify("gomodifytags: buffer changed, discarding result", vim.log.levels.WARN)
        return
      end

      for i, line in ipairs(result.lines) do
        local lnum = result.start + i - 1
        local text = line:gsub("%s+$", "")
        if lines[lnum] ~= text then
          lines[lnum] = text
          first, last = math.min(first, lnum), math.max(last, lnum)
        end
      end
    end
    if first <= last then
      vim.api.nvim_buf_set_lines(buf, first - 1, last, false, vim.list_slice(lines, first, last))
    end
  end):raise_on_error()
end

function M.add_tags(cmd_opts)
  local tags = parse_tags(cmd_opts.fargs)
  if #tags == 0 then
    tags = { M.config.default_tag }
  end
  run(cmd_opts, "add", tags)
end

function M.remove_tags(cmd_opts)
  local action = #cmd_opts.fargs > 0 and "remove" or "clear"
  run(cmd_opts, action, { table.concat(cmd_opts.fargs, ",") })
end

return M
