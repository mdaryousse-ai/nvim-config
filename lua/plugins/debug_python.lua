-- DAP, configured by hand instead of LazyVim's dap.core extra:
-- dap.core claims <leader>d* (e.g. <leader>dc = continue), which would collide
-- with the Diffview <leader>do/dc/dh/di maps. These keep the NvChad-era <C-S-*> keys.
return {
  {
    "mfussenegger/nvim-dap",
    keys = {
      { "<C-S-c>", function() require("dap").continue() end, desc = "DAP: Continue" },
      { "<C-S-b>", function() require("dap").toggle_breakpoint() end, desc = "DAP: Toggle Breakpoint" },
      { "<C-S-s>", function() require("dap").step_over() end, desc = "DAP: Step Over" },
      { "<C-S-i>", function() require("dap").step_into() end, desc = "DAP: Step Into" },
      { "<C-S-o>", function() require("dap").step_out() end, desc = "DAP: Step Out" },
    },
  },
  {
    "rcarriga/nvim-dap-ui",
    dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
    keys = {
      { "<C-S-t>", function() require("dapui").toggle() end, desc = "DAP: Toggle DAP UI" },
    },
    config = function()
      local dap, dapui = require("dap"), require("dapui")
      dapui.setup()
      dap.listeners.before.attach.dapui_config = dapui.open
      dap.listeners.before.launch.dapui_config = dapui.open
      dap.listeners.before.event_terminated.dapui_config = dapui.close
      dap.listeners.before.event_exited.dapui_config = dapui.close
    end,
  },
  {
    "theHamsta/nvim-dap-virtual-text",
    dependencies = { "mfussenegger/nvim-dap" },
    opts = {},
  },
  {
    "mfussenegger/nvim-dap-python",
    ft = "python",
    dependencies = { "mfussenegger/nvim-dap", "rcarriga/nvim-dap-ui", "theHamsta/nvim-dap-virtual-text" },
    config = function()
      require("dap-python").setup("uv")
    end,
  },
}
