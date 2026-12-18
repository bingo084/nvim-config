local function picker_key(action)
  return { action, mode = { "i", "n" } }
end

-- Snacks uses :sbuffer for splits and tabs, which would reuse an open window.
local function open_new(action)
  return function (picker)
    picker:norm(function ()
      local switchbuf = vim.o.switchbuf
      vim.opt.switchbuf:remove("useopen")
      local ok, err = pcall(picker.action, picker, action)
      vim.o.switchbuf = switchbuf
      if not ok then error(err) end
    end)
  end
end

local picker_common_keys = {
  ["<Space>"] = "select_and_next",
  ["<C-j>"] = picker_key("history_forward"),
  ["<C-k>"] = picker_key("history_back"),
  ["<C-/>"] = picker_key("toggle_help_input"),
  ["<A-u>"] = picker_key("preview_scroll_up"),
  ["<A-d>"] = picker_key("preview_scroll_down"),
  ["<A-H>"] = picker_key("layout_left"),
  ["<A-J>"] = picker_key("layout_bottom"),
  ["<A-K>"] = picker_key("layout_top"),
  ["<A-L>"] = picker_key("layout_right"),
}

return {
  ---@type snacks.picker.Config
  opts = {
    prompt = " 󰍉 ",
    actions = {
      edit_split = open_new("split"),
      edit_vsplit = open_new("vsplit"),
      tab = open_new("edit_tab"),
    },
    win = {
      input = {
        keys = vim.tbl_extend("force", {
          ["jk"] = { "<Esc>", expr = true, mode = "i" },
          ["<C-b>"] = { "<Left>", expr = true, mode = "i" },
          ["<C-f>"] = { "<Right>", expr = true, mode = "i" },
        }, picker_common_keys
        ),
      },
      list = { keys = picker_common_keys },
      preview = { keys = picker_common_keys },
    },
  },
  ---@type LazyKeysSpec[]
  keys = {
    {
      "<leader><space>",
      function () Snacks.picker.smart({ filter = { cwd = true } }) end,
      desc = "Smart Find Files",
    },
    { "<leader>/", function () Snacks.picker.grep() end, desc = "Grep" },
    { "<leader>;", function () Snacks.picker.command_history() end, desc = "Command History" },

    { "<leader>fa", function () Snacks.picker.autocmds() end, desc = "Autocommands" },
    { "<leader>fb", function () Snacks.picker.buffers() end, desc = "Buffers" },
    { "<leader>fB", function () Snacks.picker.buffers({ modified = true }) end, desc = "Modified Buffers" },
    { "<leader>fc", function () Snacks.picker.commands() end, desc = "Commands" },
    { "<leader>fC", function () Snacks.picker.colorschemes() end, desc = "Colorschemes" },
    { "<leader>fd", function () Snacks.picker.diagnostics() end, desc = "Diagnostics" },
    { "<leader>fD", function () Snacks.picker.diagnostics_buffer() end, desc = "Buffer Diagnostics" },
    { "<leader>fe", function () Snacks.picker.diagnostics({ severity = "ERROR" }) end, desc = "Errors" },
    {
      "<leader>fE",
      function () Snacks.picker.diagnostics_buffer({ severity = "ERROR" }) end,
      desc = "Buffer Errors",
    },
    { "<leader>ff", function () Snacks.picker.files() end, desc = "Files" },
    { "<leader>fg", function () Snacks.picker.git_status() end, desc = "Git Changes" },
    { "<leader>fh", function () Snacks.picker.help() end, desc = "Help Pages" },
    { "<leader>fH", function () Snacks.picker.highlights() end, desc = "Highlights" },
    { "<leader>fi", function () Snacks.picker.icons() end, desc = "Icons" },
    { "<leader>fj", function () Snacks.picker.jumps() end, desc = "Jumps" },
    { "<leader>fk", function () Snacks.picker.keymaps({ confirm = "jump" }) end, desc = "Keymaps" },
    { "<leader>fl", function () Snacks.picker.lsp_config() end, desc = "LSP Config" },
    { "<leader>fm", function () Snacks.picker.man() end, desc = "Man Pages" },
    { "<leader>fn", function () Snacks.picker.notifications() end, desc = "Notifications" },
    { "<leader>fp", function () Snacks.picker.projects() end, desc = "Projects" },
    { "<leader>fr", function () Snacks.picker.resume() end, desc = "Resume" },
    {
      "<leader>fs",
      function ()
        Snacks.picker.scratch({
          win = {
            input = {
              keys = {
                ["<c-n>"] = picker_key("list_down"),
                ["<a-n>"] = picker_key("scratch_new"),
              },
            },
          },
        })
      end,
      desc = "Scratch",
    },
    { "<leader>fw", function () Snacks.picker.grep_word() end, desc = "Words" },
    {
      "<leader>fw",
      function ()
        local lines = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."), { type = vim.fn.mode() })
        -- Escape literal text, including Snacks' " --" separator for ripgrep arguments.
        local search = vim.fn.escape(table.concat(lines, "\n"), [[\^$.*+?()[]{}|-]])
        Snacks.picker.grep({ search = search, live = false, args = { "--multiline" } })
      end,
      mode = "x",
      desc = "Search Selection",
    },
    { "<leader>fz", function () Snacks.picker.zoxide() end, desc = "Zoxide" },
    { "<leader>f/", function () Snacks.picker.search_history() end, desc = "Search History" },
  },
}
