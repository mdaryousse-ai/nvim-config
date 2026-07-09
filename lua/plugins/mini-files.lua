return {
  "nvim-mini/mini.files",
  version = false,
  lazy = false,
  config = function()
    require("mini.files").setup {
      windows = { preview = true },
    }
  end,
  keys = {
    { "<leader>mf", function() MiniFiles.open() end, desc = "Mini Files: Open" },
    { "<leader>mc", function() MiniFiles.open(vim.api.nvim_buf_get_name(0)) end, desc = "Mini Files: Open at current file" },
  },
}
