local lazy = require "lazy"
return {
  {
    "benlubas/molten-nvim",
    version = "^1.0.0",
    lazy = false,
    build = ":UpdateRemotePlugins",
    init = function()
      vim.g.molten_image_provider = "image.nvim"
      vim.g.molten_output_win_max_height = 20
      vim.g.molten_auto_open_output = false
      vim.g.molten_virt_text_output = true
      vim.g.molten_virt_lines_off_by_1 = true
    end,
  },
  {
    "3rd/image.nvim",
    opts = {
      backend = "kitty",
      max_width = 100,
      max_height = 12,
      max_height_window_percentage = math.huge,
      max_width_window_percentage = math.huge,
      window_overlap_clear_enabled = true,
      window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "" },
    },
  },
  -- {
  --   "GCBallesteros/jupytext.nvim",
  --   lazy = false,
  --   opts = {
  --     style = "sphinx",
  --     output_extension = "py",
  --     force_ft = "python",
  --   },
  -- },
  {
    'goerz/jupytext.nvim',
    lazy = false,
    opts = {
      format='py:hydrogen'
    },  -- see Options
  },
}
