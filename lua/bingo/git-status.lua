local M = {}

---@type number, number
local ahead, behind = 0, 0
local count_id = 0

---@type { cwd: string, git_dir: string, common_dir: string }?
local directory
local pending_dir
local fetches = {}
local watchers = {}
local timer = vim.uv.new_timer()
local debounce_timer = vim.uv.new_timer()
local paused = false

local function schedule_current(callback)
  -- Compare by identity so leaving and returning to the same path invalidates old callbacks.
  local dir = directory
  return vim.schedule_wrap(function (...)
    if dir == directory then
      callback(...)
    end
  end)
end

local function git(args, callback)
  if directory then
    vim.system({ "git", unpack(args) }, { cwd = directory.cwd, text = true }, schedule_current(callback))
  end
end

local function set_status(left, right)
  ahead, behind = tonumber(left) or 0, tonumber(right) or 0
  if package.loaded.lualine then
    package.loaded.lualine.refresh({ place = { "statusline" } })
  end
end

local function update_counts(tracking)
  count_id = count_id + 1
  local id = count_id
  if not tracking then
    set_status(0, 0)
    return
  end

  git({ "rev-list", "--left-right", "--count", "HEAD...@{upstream}", "--" }, function (job)
    if id == count_id then
      local output = job.code == 0 and job.stdout or ""
      set_status(output:match("^(%d+)%s+(%d+)"))
    end
  end)
end

local function start_fetching()
  local dir = directory
  if not dir or pending_dir or paused or not timer or timer:is_closing() or timer:is_active() then
    return
  end
  local git_dir = dir.git_dir
  timer:start(0, 60000, function ()
    if not pending_dir and not fetches[git_dir] then
      local opts = { cwd = dir.cwd, stdout = false, stderr = false }
      -- Release the slot even if we change directories before the fetch finishes.
      fetches[git_dir] = vim.system({ "git", "fetch" }, opts, function () fetches[git_dir] = nil end)
    end
  end)
end

local function close(handle)
  if handle and not handle:is_closing() then
    handle:close()
  end
end

local function stop_watching()
  pending_dir = nil
  directory = nil
  if timer then
    timer:stop()
  end
  if debounce_timer then
    debounce_timer:stop()
  end
  for _, watcher in ipairs(watchers) do
    close(watcher)
  end
  watchers = {}
end

local function new_watcher()
  local watcher = vim.uv.new_fs_event()
  if watcher then
    table.insert(watchers, watcher)
  end
  return watcher
end

local function watch_ref(watcher, common_dir, ref, changed)
  if not watcher then
    return
  end
  watcher:stop()
  if not ref then
    return
  end

  -- Linux watches are not recursive. Packed refs may lack a directory.
  local path = common_dir .. "/" .. ref
  for parent in vim.fs.parents(path) do
    local target = vim.fs.basename(path)
    if watcher:start(parent, {}, function (_, name)
      if name == target then
        changed("refs")
      end
    end) then
      return
    end
    path = parent
  end
end

local function watch_git_files(dir, changed)
  -- Git replaces HEAD and config atomically. Worktrees share config.
  local paths = { [dir.git_dir] = true, [dir.common_dir] = true }
  for path in pairs(paths) do
    local watcher = new_watcher()
    if watcher then
      watcher:start(path, {}, function (_, name)
        if (path == dir.git_dir and name == "HEAD") or (path == dir.common_dir and name == "packed-refs") then
          changed("refs")
        elseif name == "config" or name == "config.worktree" then
          changed("config")
        end
      end)
    end
  end
end

local function watch_worktree(dir)
  local branch, upstream = new_watcher(), new_watcher()
  local branch_ref, upstream_ref, resolving
  local initialized = false
  local pending = {}
  local scheduled_update ---@type fun()

  local function changed(event)
    if dir == directory and debounce_timer then
      pending[event] = true
      debounce_timer:start(100, 0, scheduled_update)
    end
  end

  local function apply_upstream(changes, tracking)
    resolving = nil
    local moved = tracking ~= upstream_ref
    upstream_ref = tracking
    watch_ref(upstream, dir.common_dir, tracking, changed)
    if not initialized then
      initialized = true
      update_counts(tracking)
      start_fetching()
    elseif changes.refs or moved then
      update_counts(tracking)
      vim.api.nvim_exec_autocmds("User", { pattern = "BingoGitRefsChanged", modeline = false })
    end
  end

  local function refresh_refs()
    local changes = pending
    pending = {}
    local head = vim.npcall(vim.fn.readfile, dir.git_dir .. "/HEAD", "", 1) or {}
    local ref = (head[1] or ""):match("^ref: (refs/heads/.+)$")
    local switched = ref ~= branch_ref
    branch_ref = ref
    watch_ref(branch, dir.common_dir, ref, changed)
    if not ref or not (switched or changes.config or resolving) then
      apply_upstream(changes, ref and upstream_ref)
      return
    end

    local function on_upstream(result)
      if resolving ~= changes then
        return
      end
      -- An unborn branch has no row. Resolve it again after the first commit.
      if result.stdout == "" then
        branch_ref = nil
      end
      apply_upstream(changes, result.stdout:match("^(refs/[^\n]+)"))
    end

    -- Carry pending ref changes into the replacement lookup.
    changes.refs = changes.refs or (resolving and resolving.refs)
    resolving = changes
    git({ "for-each-ref", "--count=1", "--format=%(upstream)", ref }, on_upstream)
  end

  scheduled_update = schedule_current(refresh_refs)
  watch_git_files(dir, changed)
  refresh_refs()
end

local function resolve_directory()
  local dir = { cwd = vim.fn.getcwd() }
  local function on_exit(job)
    if pending_dir ~= dir then
      return
    end
    pending_dir = nil
    if job.code == 0 then
      dir.git_dir, dir.common_dir = job.stdout:match("^([^\n]+)\n([^\n]+)")
    end
    if directory and directory.git_dir == dir.git_dir then
      directory.cwd = dir.cwd
      start_fetching()
      return
    end
    if directory then
      stop_watching()
      set_status(0, 0)
    end
    if dir.git_dir then
      directory = dir
      watch_worktree(dir)
    end
  end

  pending_dir = dir
  local cmd = { "git", "rev-parse", "--absolute-git-dir", "--path-format=absolute", "--git-common-dir" }
  vim.system(cmd, { cwd = dir.cwd, text = true }, vim.schedule_wrap(on_exit))
end

resolve_directory()

function M.pause()
  paused = true
  if timer and not timer:is_closing() then
    timer:stop()
  end
end

function M.resume()
  paused = false
  start_fetching()
end

vim.api.nvim_create_autocmd("DirChanged", {
  group = vim.api.nvim_create_augroup("BingoGitStatus"),
  callback = resolve_directory,
})

vim.api.nvim_create_autocmd("VimLeave", {
  callback = function ()
    stop_watching()
    close(timer)
    close(debounce_timer)
  end,
})

function M.get_text()
  return (ahead > 0 and "↑" .. ahead or "") .. (behind > 0 and "↓" .. behind or "")
end

function M.get_level()
  local max = math.max(ahead, behind)
  return max > 15 and 3 or max > 10 and 2 or 1
end

return M
