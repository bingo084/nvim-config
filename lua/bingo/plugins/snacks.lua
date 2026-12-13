-- https://github.com/folke/snacks.nvim/blob/main/docs/debug.md#-debug
_G.dd = function (...) return Snacks.debug.inspect(...) end
_G.bt = function () return Snacks.debug.backtrace() end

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

local function picker_key(action)
  return { action, mode = { "i", "n" } }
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

---@type LazySpec
return {
  "folke/snacks.nvim",
  priority = 1000,
  lazy = false,
  init = function ()
    local group = vim.api.nvim_create_augroup("SnacksCustom")
    vim.api.nvim_create_autocmd("User", {
      group = group,
      pattern = "VeryLazy",
      callback = function ()
        ---@diagnostic disable-next-line: duplicate-set-field
        vim._print = function (_, ...)
          dd(...)
          return ...
        end
        -- Create some toggle mappings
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
        -- -- Create some custom layouts
        -- require("snacks.picker.config.layouts").default = {
        -- 	hidden = { "preview" },
        -- 	layout = {
        -- 		backdrop = false,
        -- 		row = 0.65,
        -- 		width = 0.3,
        -- 		min_width = 40,
        -- 		anchor = "SW",
        -- 		box = "vertical",
        -- 		{ win = "preview", title = "{preview}", height = 0.35, border = true },
        -- 		{
        -- 			box = "vertical",
        -- 			height = 0.3,
        -- 			border = true,
        -- 			title = "{title} {live} {flags}",
        -- 			title_pos = "center",
        -- 			{ win = "input", height = 1, border = "bottom" },
        -- 			{ win = "list", border = "none" },
        -- 		},
        -- 	},
        -- }
      end,
    })
    local lazygit_bufs = {}
    vim.api.nvim_create_autocmd({ "TermOpen", "TermClose" }, {
      group = group,
      pattern = "lazygit",
      callback = function (ev)
        if ev.event == "TermOpen" then
          if not next(lazygit_bufs) then require("bingo.git-status").pause() end
          lazygit_bufs[ev.buf] = true
        elseif lazygit_bufs[ev.buf] then
          lazygit_bufs[ev.buf] = nil
          if not next(lazygit_bufs) then require("bingo.git-status").resume() end
        end
      end,
    })
  end,
  ---@type snacks.Config
  opts = {
    bigfile = {},
    image = {},
    notifier = {
      icons = {
        error = "",
        warn = "",
        info = "",
        debug = "",
        trace = "",
      },
      style = "fancy",
    },
    ---@type snacks.picker.Config
    picker = {
      prompt = " 󰍉 ",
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
    quickfile = {},
    statuscolumn = { folds = { open = true, git_hl = true } },
  },
  keys = {
    -- Bufdelete
    { "<leader>ba", function () Snacks.bufdelete.all() end, desc = "Delete All" },
    { "<leader>bA", function () Snacks.bufdelete.all({ force = true }) end, desc = "Force Delete All" },
    { "<leader>bd", function () Snacks.bufdelete.delete() end, desc = "Delete" },
    { "<leader>bD", function () Snacks.bufdelete.delete({ force = true }) end, desc = "Force Delete" },
    { "<leader>bo", function () Snacks.bufdelete.other() end, desc = "Delete Other" },
    { "<leader>bO", function () Snacks.bufdelete.other({ force = true }) end, desc = "Force Delete Other" },
    -- Git
    { "<leader>gB", function () Snacks.gitbrowse() end, desc = "Browse", mode = { "n", "x" } },
    -- Lazygit
    { "<leader>lg", function () Snacks.lazygit() end, desc = "Lazygit" },
    { "<leader>lG", function () Snacks.lazygit.log_file() end, desc = "Lazygit Current File" },
    -- Notifier
    { "<leader>nd", function () Snacks.notifier.hide() end, desc = "Dismiss" },
    { "<leader>nh", function () Snacks.notifier.show_history() end, desc = "History" },
    -- Picker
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
    {
      "<leader>N",
      function ()
        Snacks.win({
          file = vim.api.nvim_get_runtime_file("doc/news.txt", false)[1],
          width = 0.6,
          height = 0.6,
          border = "rounded",
          wo = {
            spell = false,
            wrap = false,
            signcolumn = "yes",
            statuscolumn = " ",
            conceallevel = 3,
          },
        })
      end,
      desc = "Neovim News",
    },
    -- Scratch
    { "<leader>.", function () Snacks.scratch() end, desc = "Toggle Scratch Buffer" },
    -- Terminal
    {
      "<c-=>",
      function () Snacks.terminal(nil, { win = { position = "float", border = "rounded" }, count = 1 }) end,
      mode = { "n", "i", "t" },
      desc = "Float Terminal",
    },
    {
      "<c-->",
      function ()
        Snacks.terminal(nil, { win = { height = 0.3, position = "bottom", wo = { winbar = "" } }, count = 2 })
      end,
      mode = { "n", "i", "t" },
      desc = "Bottom Terminal",
    },
    {
      [[<c-\>]],
      function ()
        Snacks.terminal(nil, { win = { width = 0.3, position = "right", wo = { winbar = "" } }, count = 3 })
      end,
      mode = { "n", "i", "t" },
      desc = "Vertical Terminal",
    },
    { "<leader>tb", function () Snacks.terminal("btop") end, desc = "Btop" },
    { "<leader>td", function () Snacks.terminal("lazydocker") end, desc = "Lazydocker" },
  },
}
