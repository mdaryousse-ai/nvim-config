return {
  "zbirenbaum/copilot.lua",
  cmd = { "Copilot", "CopilotChat" },
  event = "InsertEnter",
  config = function()
    require("copilot").setup({
      suggestion = { enabled = true },
      panel = { enabled = false },  -- Disable panel if you don't need it
      filetypes = {
        markdown = true,
        help = true,
        yaml = false,  -- Adjust as needed for your filetypes
      },
    })
  end,
}
