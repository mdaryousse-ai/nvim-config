-- Options are automatically loaded before lazy.nvim startup
-- Default options: https://github.com/LazyVim/LazyVim/blob/main/lua/lazyvim/config/options.lua

-- lang.python extra: pick basedpyright (was the NvChad lspconfig server) + ruff
vim.g.lazyvim_python_lsp = "basedpyright"
vim.g.lazyvim_python_ruff = "ruff"

-- Lua LSP: EmmyLua Analyzer instead of LazyVim's default lua_ls (remove to switch back)
vim.g.lazyvim_lua_lsp = "emmylua_ls"
