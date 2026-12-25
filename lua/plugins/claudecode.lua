return {
  "coder/claudecode.nvim",
  init = function()
    -- claudecode's diff view sets window options without scope = "local", which leaks
    -- nonumber into the global value; restore line numbers for normal file buffers
    vim.api.nvim_create_autocmd("BufWinEnter", {
      callback = function()
        if vim.bo.buftype == "" then
          vim.wo.number = true
        end
      end,
    })
  end,
  cmd = { "ClaudeCode", "ClaudeCodeFocus", "ClaudeCodeSend", "ClaudeCodeAdd", "ClaudeCodeDiffAccept" },
  opts = {
    terminal = {
      split_side = "right",
      split_width_percentage = 0.35,
      provider = "native",
    },
  },
  keys = {
    { "<leader>ac", "<cmd>ClaudeCode<cr>", desc = "Claude toggle" },
    { "<leader>af", "<cmd>ClaudeCodeFocus<cr>", desc = "Claude focus" },
    { "<leader>ar", "<cmd>ClaudeCode --resume<cr>", desc = "Claude resume session" },
    { "<leader>ab", "<cmd>ClaudeCodeAdd %<cr>", desc = "Claude add current buffer" },
    { "<leader>as", "<cmd>ClaudeCodeSend<cr>", mode = "v", desc = "Claude send selection" },
    { "<leader>aa", "<cmd>ClaudeCodeDiffAccept<cr>", desc = "Claude accept diff" },
    { "<leader>ad", "<cmd>ClaudeCodeDiffDeny<cr>", desc = "Claude deny diff" },
  },
}
