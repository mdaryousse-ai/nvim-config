return {
  {
    "stevearc/conform.nvim",
    -- event = 'BufWritePre', -- uncomment for format on save
    opts = require "configs.conform",
  },

  -- These are some examples, uncomment them if you want to see them work!
  {
    "neovim/nvim-lspconfig",
    config = function()
      require "configs.lspconfig"
    end,
  },
  {
  	"nvim-treesitter/nvim-treesitter",
  	opts = {
  		ensure_installed = {
  			"vim", "lua", "vimdoc",
       "html", "css", "python",
       "typescript", "tsx"
  		},
  	},
  },
  {
    "sindrets/diffview.nvim",
    event = "VeryLazy", -- Optional: Load lazily for better startup performance
    config = function()
      require("diffview").setup({})
    end,
  },
  {
    "nvim-tree/nvim-tree.lua",
    opts = {
      sync_root_with_cwd = true,
      respect_buf_cwd = true,
      update_focused_file = {
        enable = true,
        update_root = true
      },
      git = {
       ignore = false, -- Show files even if they're in .gitignore
     },
     filters = {
       dotfiles = false, -- Show dotfiles
     },
    },
  },
}
