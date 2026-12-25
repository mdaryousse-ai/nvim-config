-- Autocmds are automatically loaded on the VeryLazy event
-- Default autocmds: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/autocmds.lua

-- match the terminal background to nvim's (OSC 11) so the padding around the grid
-- doesn't show as a band; OSC 111 restores the terminal default on exit.
-- terminal jobs (e.g. the Claude Code CLI) can reset the host background, so re-sync on terminal events too
local function sync_term_bg()
  local bg = vim.api.nvim_get_hl(0, { name = "Normal" }).bg
  if bg then
    io.write(string.format("\027]11;#%06x\027\\", bg))
  end
end

-- this file loads on VeryLazy, after UIEnter has already fired, so sync once now
sync_term_bg()

vim.api.nvim_create_autocmd({ "ColorScheme", "TermOpen", "TermLeave", "TermClose", "FocusGained" }, {
  callback = sync_term_bg,
})

vim.api.nvim_create_autocmd("UILeave", {
  callback = function()
    io.write("\027]111\027\\")
  end,
})
