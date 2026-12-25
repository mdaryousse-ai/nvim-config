-- Keymaps are automatically loaded on the VeryLazy event
-- Default keymaps: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/keymaps.lua

local map = vim.keymap.set

-- carried over from NvChad
map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")
map("n", "<C-n>", "<cmd>NvimTreeToggle<cr>", { desc = "NvimTree toggle" })

-- Diffview
map("n", "<leader>do", "<cmd>DiffviewOpen<cr>", { desc = "Diffview Open" })
map("n", "<leader>dc", "<cmd>DiffviewClose<cr>", { desc = "Diffview Close" })
map("n", "<leader>dh", "<cmd>DiffviewFileHistory<cr>", { desc = "Diffview File History" })
map("n", "<leader>di", "<cmd>DiffviewFileHistory %<cr>", { desc = "Diffview Current File History" })

-- Splits (overrides LazyVim's <leader>sh "search help"; <leader>- and <leader>| also split)
map("n", "<leader>sh", "<cmd>split<cr>", { desc = "Split Horizontally" })
map("n", "<leader>sv", "<cmd>vsplit<cr>", { desc = "Split Vertically" })
