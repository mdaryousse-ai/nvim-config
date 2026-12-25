-- Pick the graphics protocol from the terminal nvim was started in.
-- Ghostty is checked FIRST: a Ghostty window launched from a Windows Terminal
-- shell inherits WT_SESSION (it is forwarded into WSL via WSLENV), so testing
-- WT_SESSION first would wrongly pick sixel inside Ghostty.
local function graphics_backend()
  local term = vim.env.TERM or ""
  if vim.env.TERM_PROGRAM == "ghostty" or term:find("ghostty", 1, true) or term:find("kitty", 1, true) then
    return "kitty"
  end
  if vim.env.WT_SESSION then
    return "sixel"
  end
  return "kitty"
end

-- Never fetch remote images: opening an untrusted file would otherwise make
-- curl requests (tracking, or probing internal hosts). image.nvim defaults this
-- to true per integration, so turn it off in each one, including those that are
-- currently disabled.
local function local_images_only()
  local integrations = {}
  for _, name in ipairs({ "markdown", "asciidoc", "typst", "neorg", "syslang", "html", "css", "org" }) do
    integrations[name] = { download_remote_images = false }
  end
  integrations.markdown.enabled = true
  integrations.markdown.clear_in_insert_mode = true
  return integrations
end

-- Render mermaid only. diagram.nvim also auto-runs gnuplot/plantuml/d2 blocks
-- when a file opens, and gnuplot scripts can execute shell commands.
local function mermaid_only()
  local md = require("diagram/integrations/markdown")
  md.renderers = { require("diagram/renderers/mermaid") }
  local query = md.query_buffer_diagrams
  md.query_buffer_diagrams = function(bufnr)
    return vim.tbl_filter(function(d) return d.renderer_id == "mermaid" end, query(bufnr))
  end
  return { md }
end

return {
  -- terminal graphics provider: draws diagram.nvim's PNGs into the buffer.
  -- No explicit `config` function -- lazy.nvim calls require("image").setup(opts).
  -- Windows Terminal does not pass pixel dimensions through ConPTY, so under
  -- WT image.nvim falls back to an assumed 8x16 px cell; diagram SIZE may be
  -- slightly off there, placement is still per-cell correct.
  {
    "3rd/image.nvim",
    config = function(_, opts)
      -- Windows Terminal maps sixel pixels onto a fixed 10x20 VIRTUAL cell,
      -- whatever the font size, and ConPTY reports 0 pixel dims to WSL, so
      -- image.nvim falls back to 8x16. Encoding at 8x16 makes every image 20%
      -- too small, then WT upscales it: blurry text. Force WT's real virtual
      -- cell so the sixel is encoded pixel-for-pixel at the size WT draws.
      if opts.backend == "sixel" and vim.env.WT_SESSION then
        local term = require("image/utils/term")
        local get_size = term.get_size
        term.get_size = function()
          local s = get_size()
          if not s then return s end
          return vim.tbl_extend("force", s, {
            cell_width = 10,
            cell_height = 20,
            screen_x = s.screen_cols * 10,
            screen_y = s.screen_rows * 20,
          })
        end
      end
      require("image").setup(opts)
    end,
    opts = {
      -- Terminal graphics protocol -- must match the OUTER terminal, and the
      -- two supported ones are mutually exclusive:
      --   Ghostty         -> kitty graphics protocol, NO sixel at all
      --   Windows Terminal-> sixel (>= 1.22), NO kitty protocol
      -- Getting this wrong fails SILENTLY in the worst way: the backend
      -- initialises, ImageMagick encodes, image.nvim logs "Sent sixel to
      -- position (6, 6)" / "frame: rendered ..." with no error -- and the
      -- terminal discards the escape sequence, because unsupported escapes
      -- are never acknowledged. Symptom is "diagrams just don't appear".
      -- Evidence for Ghostty: zero "sixel" strings in /usr/bin/ghostty, and
      -- no sixel capability in the xterm-ghostty terminfo entry.
      backend = graphics_backend(),
      processor = "magick_cli",
      -- Caps for inline diagrams.
      -- They were 100x12, which squeezed a 1568x722 diagram into 12 rows.
      -- 186 leaves a 2-col margin in a 188-col terminal. Width is the binding
      -- constraint for wide diagrams: at 186 cols a 2.35:1 diagram comes out
      -- 38 rows tall, so max_height only needs headroom above that.
      max_width = 186,
      max_height = 40,
      max_width_window_percentage = math.huge,
      max_height_window_percentage = math.huge,
      window_overlap_clear_enabled = true,
      -- smear-cursor.nvim spawns a 1x1 floating window that follows the
      -- cursor. image.nvim treats ANY overlapping higher-zindex float as an
      -- occlusion mask and skips rendering entirely, so without ignoring it
      -- here no image ever draws in a buffer the cursor is in.
      window_overlap_clear_ft_ignore = { "cmp_menu", "cmp_docs", "", "smear-cursor" },
      integrations = local_images_only(),
    },
  },

  -- renders mermaid blocks through image.nvim (other renderers are disabled)
  {
    "3rd/diagram.nvim",
    dependencies = { "3rd/image.nvim" },
    -- lazy.lua sets defaults.lazy = true, so this needs an explicit trigger
    -- or it would never load. FileType fires before BufWinEnter, so the
    -- render autocmds are registered in time for the first buffer.
    ft = { "markdown" },
    -- explicit config: also start the mermaid source concealment that hides a
    -- block's body once its diagram image is on screen
    config = function(_, opts)
      local mc = require("mermaid-conceal")
      -- background follows the colorscheme: read from Normal at render time,
      -- not fixed here. Left nil, mermaid-cli defaults to WHITE, a slab
      -- behind dark-theme nodes. See mermaid-conceal.follow_theme().
      -- Must run before setup(): setup() does the first render.
      mc.follow_theme()
      mc.support_colon_blocks() -- ::: mermaid (Azure DevOps wiki) blocks too
      opts.integrations = mermaid_only() -- also drops the neorg integration
      require("diagram").setup(opts)
      mc.setup()

      -- setup() attaches render/clear autocmds to the buffer that triggered
      -- loading, then lazy.nvim re-fires that buffer's FileType, and
      -- diagram.nvim's FileType handler attaches them AGAIN: every edit started
      -- two mmdc jobs writing one PNG. The re-fire happens after this function
      -- returns, so dedupe on the next tick. Keeps one autocmd per event.
      local buf = vim.api.nvim_get_current_buf()
      vim.schedule(function()
        if not vim.api.nvim_buf_is_valid(buf) then return end
        local kept = {}
        for _, au in ipairs(vim.api.nvim_get_autocmds({ buffer = buf })) do
          local info = type(au.callback) == "function" and debug.getinfo(au.callback, "S")
          if info and info.source:find("diagram/init.lua", 1, true) then
            local key = au.event .. ":" .. info.linedefined
            if kept[key] then
              vim.api.nvim_del_autocmd(au.id)
            else
              kept[key] = true
            end
          end
        end
      end)
    end,
    opts = {
      renderer_options = {
        mermaid = {
          theme = "dark",
          -- Render at 3x and let ImageMagick downscale. Supersampling is what
          -- makes small text legible: more source pixels per output pixel means
          -- better antialiasing after the resize to the cell grid.
          scale = 3,
        },
      },
    },
  },
}
