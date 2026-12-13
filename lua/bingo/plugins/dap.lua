---@type LazySpec
return {
  "rcarriga/nvim-dap-ui",
  dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
  opts = {
    icons = { expanded = "▾", collapsed = "▸" },
    layouts = {
      {
        elements = {
          -- Elements can be strings or table with id and size keys.
          { id = "scopes", size = 0.25 },
          "repl",
          "breakpoints",
          "stacks",
          "watches",
        },
        size = 40, -- 40 columns
        position = "right",
      },
      {
        elements = {
          "console",
        },
        size = 0.35, -- 25% of total lines
        position = "bottom",
      },
    },
  },
  config = function (_, opts)
    local dap = require("dap")
    local dapui = require("dapui")

    dapui.setup(opts)
    local sign = vim.fn.sign_define
    sign("DapBreakpoint", { text = "●", texthl = "DapBreakpoint", linehl = "", numhl = "" })
    sign("DapBreakpointCondition", { text = "●", texthl = "DapBreakpointCondition", linehl = "", numhl = "" })
    sign("DapLogPoint", { text = "◆", texthl = "DapLogPoint", linehl = "", numhl = "" })

    dap.listeners.after.event_initialized["dapui_config"] = function () dapui.open({}) end
    dap.listeners.before.event_terminated["dapui_config"] = function () dapui.close({}) end
    dap.listeners.before.event_exited["dapui_config"] = function () dapui.close({}) end
  end,
  keys = {
    { "<leader>db", function () require("dap").toggle_breakpoint() end, desc = "Toggle Breakpoint" },
    { "<leader>dc", function () require("dap").continue() end, desc = "Continue" },
    { "<leader>di", function () require("dap").step_into() end, desc = "Step Into" },
    { "<leader>dl", function () require("dap").run_last() end, desc = "Run Last" },
    { "<leader>do", function () require("dap").step_over() end, desc = "Step Over" },
    { "<leader>dO", function () require("dap").step_out() end, desc = "Step Out" },
    { "<leader>dr", function () require("dap").repl.toggle() end, desc = "Toggle Repl" },
    { "<leader>du", function () require("dapui").toggle() end, desc = "Toggle UI" },
    { "<leader>dx", function () require("dap").terminate() end, desc = "Exit" },
  },
}
