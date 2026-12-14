local function jump_reference(offset)
  if offset == 1 then return require("illuminate").goto_next_reference() end
  if offset == -1 then return require("illuminate").goto_prev_reference() end

  -- Illuminate adds a jump per call. Resolve counted jumps in its sorted reference list.
  local ref = require("illuminate.reference")
  local cursor = vim.pos.cursor()
  local refs = ref.buf_get_references(cursor.buf)
  if #refs == 0 then return end
  local index = ref.bisect_left(refs, { cursor.row, cursor.col }) + offset
  if vim.o.wrapscan then index = (index - 1) % #refs + 1 end
  if not refs[index] then
    vim.notify("No more references", vim.log.levels.WARN)
    return
  end
  local row, col = unpack(refs[index][1])
  vim.cmd.normal({ "m`", bang = true })
  vim.api.nvim_win_set_cursor(0, { row + 1, col })
end

---@type LazySpec
return {
  "RRethy/vim-illuminate",
  config = function ()
    local illuminate = require("illuminate")
    illuminate.configure({
      modes_denylist = { "v", "V", vim.keycode("<C-v>") },
      large_file_cutoff = 5000,
    })

    -- lazy.nvim sources Illuminate's default mappings before configure() runs.
    local function unmap(mode, key, action)
      local map = vim.fn.maparg(key, mode, false, true)
      if map.buffer == 0 and map.callback == action then vim.keymap.del(mode, key) end
    end
    unmap("n", "<A-n>", illuminate.goto_next_reference)
    unmap("n", "<A-p>", illuminate.goto_prev_reference)
    unmap("x", "<A-i>", illuminate.textobj_select)
    unmap("o", "<A-i>", illuminate.textobj_select)
  end,
  event = "VeryLazy",
  keys = {
    { "]w", function () jump_reference(vim.v.count1) end, desc = "Next Reference" },
    { "[w", function () jump_reference(-vim.v.count1) end, desc = "Prev Reference" },
  },
}
