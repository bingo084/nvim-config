local M = {}

---@type { ahead: number, behind: number }
local status = { ahead = 0, behind = 0 }

---@type { cwd: string, git_dir: string }?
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

local function set_status(ahead, behind)
  status = { ahead = ahead, behind = behind }
  if package.loaded.lualine then
    package.loaded.lualine.refresh({ place = { "statusline" } })
  end
end

local count_id = 0
local function update(tracking)
  count_id = count_id + 1
  local id = count_id
  if not tracking then
    set_status(0, 0)
    return
  end

  git({ "rev-list", "--left-right", "--count", "HEAD...@{upstream}", "--" }, function (job)
    if id ~= count_id then
      return
    end
    if job.code ~= 0 then
      set_status(0, 0)
      return
    end

    local ahead, behind = job.stdout:match("^(%d+)%s+(%d+)")
    set_status(tonumber(ahead) or 0, tonumber(behind) or 0)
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
    if not watcher:is_closing() then
      watcher:close()
    end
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

local function resolve_directory(on_change)
  local dir = { cwd = vim.fn.getcwd() }
  local function on_exit(job)
    if pending_dir ~= dir then
      return
    end
    pending_dir = nil
    local git_dir, common_dir = job.stdout:match("^([^\n]+)\n([^\n]+)")
    if directory then
      if job.code == 0 and directory.git_dir == git_dir then
        directory.cwd = dir.cwd
        start_fetching()
        return
      end
      stop_watching()
      set_status(0, 0)
    end
    if job.code == 0 then
      dir.git_dir = git_dir
      directory = dir
      on_change(dir, git_dir, common_dir)
    end
  end

  pending_dir = dir
  local cmd = { "git", "rev-parse", "--absolute-git-dir", "--path-format=absolute", "--git-common-dir" }
  vim.system(cmd, { cwd = dir.cwd, text = true }, vim.schedule_wrap(on_exit))
end

local function watch_git_dir()
  resolve_directory(function (dir, git_dir, common_dir)
    local branch, upstream = new_watcher(), new_watcher()
    local branch_ref, upstream_ref
    local resolving
    local initialized = false
    local pending = {}
    local scheduled_update ---@type fun()
    local function debounced_update(event)
      if dir == directory and debounce_timer then
        pending[event] = true
        debounce_timer:start(100, 0, scheduled_update)
      end
    end

    local function watch_ref(watcher, ref)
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
            debounced_update("refs")
          end
        end) then
          break
        end
        path = parent
      end
    end

    local function watch_refs()
      local changes = pending
      pending = {}
      local head = vim.npcall(vim.fn.readfile, git_dir .. "/HEAD", "", 1) or {}
      local ref = (head[1] or ""):match("^ref: (refs/heads/.+)$")
      local switched = ref ~= branch_ref
      branch_ref = ref
      watch_ref(branch, ref)

      local function watch_upstream(tracking)
        resolving = nil
        local moved = tracking ~= upstream_ref
        upstream_ref = tracking
        watch_ref(upstream, tracking)
        if not initialized then
          initialized = true
          update(tracking)
          start_fetching()
        elseif changes.refs or moved then
          update(tracking)
          vim.api.nvim_exec_autocmds("User", { pattern = "BingoGitRefsChanged", modeline = false })
        end
      end

      if ref and (switched or changes.config or resolving) then
        local function on_upstream(result)
          if resolving ~= changes then
            return
          end
          -- An unborn branch has no row. Resolve it again after the first commit.
          if result.stdout == "" then
            branch_ref = nil
          end
          watch_upstream(result.stdout:match("^(refs/[^\n]+)"))
        end

        -- Carry pending ref changes into the replacement lookup.
        changes.refs = changes.refs or (resolving and resolving.refs)
        resolving = changes
        git({ "for-each-ref", "--count=1", "--format=%(upstream)", ref }, on_upstream)
      else
        watch_upstream(ref and upstream_ref)
      end
    end

    scheduled_update = schedule_current(watch_refs)
    local function watch_dir(path)
      local watcher = new_watcher()
      if watcher then
        -- Git replaces HEAD and config atomically. Worktrees share config.
        watcher:start(path, {}, function (_, name)
          if (path == git_dir and name == "HEAD") or (path == common_dir and name == "packed-refs") then
            debounced_update("refs")
          elseif name == "config" or name == "config.worktree" then
            debounced_update("config")
          end
        end)
      end
    end
    watch_dir(git_dir)
    if common_dir ~= git_dir then
      watch_dir(common_dir)
    end
    watch_refs()
  end)
end

watch_git_dir()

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
  callback = watch_git_dir,
})

vim.api.nvim_create_autocmd("VimLeave", {
  callback = function ()
    stop_watching()
    if timer and not timer:is_closing() then
      timer:close()
    end
    if debounce_timer and not debounce_timer:is_closing() then
      debounce_timer:close()
    end
  end,
})

function M.get_text()
  local ahead = status.ahead
  local behind = status.behind
  local ahead_str = ahead > 0 and ("↑" .. ahead) or ""
  local behind_str = behind > 0 and ("↓" .. behind) or ""
  return ahead_str .. behind_str
end

function M.get_level()
  local max = math.max(status.ahead, status.behind)
  return max > 15 and 3 or max > 10 and 2 or 1
end

return M
