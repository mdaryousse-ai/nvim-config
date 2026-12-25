return {
  {
    "MeanderingProgrammer/render-markdown.nvim",
    dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
    ft = { "markdown" },
    opts = {
      -- show raw markdown on the line the cursor is on, so editing is predictable
      anti_conceal = { enabled = true },

      heading = {
        sign = false,
        icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
        width = "block",
        left_pad = 0,
        right_pad = 2,
      },

      code = {
        style = "full",
        width = "block",
        left_pad = 2,
        right_pad = 2,
        border = "thin",
        -- diagram.nvim draws an image over these fences; a background behind
        -- the image just fights with it
        disable_background = { "diff", "mermaid" },
      },

      pipe_table = {
        preset = "round",
        style = "full",
        cell = "padded",
      },

      checkbox = {
        unchecked = { icon = "󰄱 " },
        checked = { icon = "󰱒 " },
      },
    },
  },
}
