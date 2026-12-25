return {
  -- extra themes: lazy = true means each loads only when you pick it
  { "ellisonleao/gruvbox.nvim", lazy = true },
  { "rebelot/kanagawa.nvim", lazy = true },
  { "rose-pine/neovim", name = "rose-pine", lazy = true },
  { "EdenEast/nightfox.nvim", lazy = true },

  -- default theme
  { "LazyVim/LazyVim", opts = { colorscheme = "tokyonight-night" } },
}
