return {
  -- DAP core
  {
    "mfussenegger/nvim-dap",
    lazy = true, -- Keep lazy-loading
    build = ":LazyRocksInstall nvim-dap", -- Explicitly trigger rock install
    config = function()
      local dap = require("dap")
      vim.keymap.set("n", "<C-S-c>", dap.continue, { desc = "DAP: Continue" })
      vim.keymap.set("n", "<C-S-b>", dap.toggle_breakpoint, { desc = "DAP: Toggle Breakpoint" })
      vim.keymap.set("n", "<C-S-s>", dap.step_over, { desc = "DAP: Step Over" })
      vim.keymap.set("n", "<C-S-i>", dap.step_into, { desc = "DAP: Step Into" })
      vim.keymap.set("n", "<C-S-o>", dap.step_out, { desc = "DAP: Step Out" })
    end,
  },
  -- DAP UI
  {
    "rcarriga/nvim-dap-ui",
    dependencies = { "mfussenegger/nvim-dap", "nvim-neotest/nvim-nio" },
    lazy = false, -- Keep non-lazy for immediate UI setup
    config = function()
      local dap, dapui = require("dap"), require("dapui")
      dapui.setup()
      dap.listeners.before.attach.dapui_config = function()
        dapui.open()
      end
      dap.listeners.before.launch.dapui_config = function()
        dapui.open()
      end
      dap.listeners.before.event_terminated.dapui_config = function()
        dapui.close()
      end
      dap.listeners.before.event_exited.dapui_config = function()
        dapui.close()
      end
      vim.keymap.set("n", "<C-S-t>", dapui.toggle, { desc = "DAP: Toggle DAP UI" })
    end,
  },
  -- Virtual text
  {
    "theHamsta/nvim-dap-virtual-text",
    dependencies = { "mfussenegger/nvim-dap" },
    lazy = true,
    config = function()
      require("nvim-dap-virtual-text").setup({})
    end,
  },
  -- Python DAP
  {
    "mfussenegger/nvim-dap-python",
    ft = "python", -- Lazy-load on Python files
    dependencies = { "mfussenegger/nvim-dap" },
    build = ":LazyRocksInstall nvim-dap-python", -- Explicit rock install
    config = function()
      require("dap-python").setup("uv") -- Ensure 'uv' is correct (see below)
    end,
  },
}
