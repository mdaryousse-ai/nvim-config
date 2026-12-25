-- Ports of NvChad-era lua/plugins/init.lua + configs/{lspconfig,conform}.lua
return {
  -- LSP: html/cssls/ts_ls (basedpyright comes from the lang.python extra, emmylua_ls via options.lua)
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        html = {},
        cssls = {},
        ts_ls = {},
      },
    },
  },

  -- treesitter: LazyVim extends this list rather than replacing it
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = { "vim", "lua", "vimdoc", "html", "css", "python", "typescript", "tsx" },
    },
  },

  -- conform: LazyVim already formats on save; stylua for lua, ruff for python (via the extra)
  {
    "stevearc/conform.nvim",
    opts = {
      formatters_by_ft = {
        lua = { "stylua" },
      },
    },
  },

  {
    "sindrets/diffview.nvim",
    cmd = { "DiffviewOpen", "DiffviewClose", "DiffviewFileHistory" },
    opts = {},
  },

  -- file tree: keep nvim-tree; turn off LazyVim's snacks explorer so <leader>e is ours
  {
    "folke/snacks.nvim",
    opts = { explorer = { enabled = false } },
    keys = {
      { "<leader>e", false },
      { "<leader>E", false },
    },
  },
  {
    "nvim-tree/nvim-tree.lua",
    cmd = { "NvimTreeToggle", "NvimTreeFocus", "NvimTreeFindFile" },
    keys = {
      { "<leader>e", "<cmd>NvimTreeFocus<cr>", desc = "NvimTree focus" },
    },
    opts = {
      sync_root_with_cwd = true,
      respect_buf_cwd = true,
      update_focused_file = { enable = true, update_root = true },
      git = { ignore = false },
      filters = { dotfiles = false },
    },
  },
}
