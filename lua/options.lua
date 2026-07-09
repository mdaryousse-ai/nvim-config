require "nvchad.options"

-- Re-enable Python provider (disabled by NvChad) for molten-nvim
vim.g.loaded_python3_provider = nil
vim.g.python3_host_prog = vim.fn.expand "~/.virtualenvs/neovim/bin/python"
