require "nvchad.mappings"

-- add yours here

local map = vim.keymap.set

map("n", ";", ":", { desc = "CMD enter command mode" })
map("i", "jk", "<ESC>")

--Diffview
map("n", "<leader>do", "<cmd> DiffviewOpen <cr>", {desc = "Diffview Open"})
map("n", "<leader>dc", "<cmd> DiffviewClose <cr>", {desc = "Diffview Close"})
map("n", "<leader>dh", "<cmd> DiffviewFileHistory <cr>", {desc = "Diffview File History"})
map("n", "<leader>di", "<cmd> DiffviewFileHistory % <cr>", {desc = "Diffview Current File History"})
--
-- Splitting the screen
map("n", "<leader>sh", "<cmd> split <cr>", {desc = "Split Horizontally"})
map("n", "<leader>sv", "<cmd> vsplit <cr>", {desc = "Split Vertically"})
-- map({ "n", "i", "v"v}, "<C-s>", "<cmd> w <cr>")

-- Molten (Jupyter)
map("n", "<leader>mi", ":MoltenInit<CR>", { desc = "Molten: Init kernel", silent = true })
map("n", "<leader>me", ":MoltenEvaluateOperator<CR>", { desc = "Molten: Evaluate operator", silent = true })
map("n", "<leader>ml", ":MoltenEvaluateLine<CR>", { desc = "Molten: Evaluate line", silent = true })
map("v", "<leader>me", ":<C-u>MoltenEvaluateVisual<CR>gv", { desc = "Molten: Evaluate visual", silent = true })
map("n", "<leader>mr", ":MoltenReevaluateCell<CR>", { desc = "Molten: Re-evaluate cell", silent = true })
map("n", "<leader>mo", ":MoltenShowOutput<CR>", { desc = "Molten: Show output", silent = true })
map("n", "<leader>mh", ":MoltenHideOutput<CR>", { desc = "Molten: Hide output", silent = true })
map("n", "<leader>md", ":MoltenDelete<CR>", { desc = "Molten: Delete cell", silent = true })

-- Python Debugging
-- map("n", "<Leader>b", function() require("dap").toggle_breakpoint() end, { desc = "DAP: Toggle Breakpoint" })
-- map("n", "<F5>", function() require("dap").continue() end, { desc = "DAP: Start/Continue debugging" })
-- map("n", "so", function() require("dap").step_over() end, { desc = "DAP: Step over" })
-- map("n", "si", function() require("dap").step_into() end, { desc = "DAP: Step into" })
-- map("n", "st", function() require("dap").step_out() end, { desc = "DAP: Step out" })

