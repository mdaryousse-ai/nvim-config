-- Conceal mermaid source once diagram.nvim has drawn an image for that block.
--
-- Neither diagram.nvim nor render-markdown.nvim can hide a fenced block's body:
-- diagram.nvim uses `with_virtual_padding` to make ROOM for the image and leaves
-- the source visible by design, and render-markdown's `border = "hide"` only
-- hides the ``` delimiter lines. This fills that gap with `conceal_lines`
-- extmarks (Neovim 0.11+).
--
-- Mirrors render-markdown's `anti_conceal` philosophy: the raw text comes back
-- when the cursor is inside the block, so editing stays predictable.

local M = {}

local ns = vim.api.nvim_create_namespace("mermaid_conceal")

M.enabled = true

--- The colorscheme's Normal background as "#rrggbb", or "transparent" when
--- the theme leaves it unset.
---@return string
function M.theme_bg()
  local bg = vim.api.nvim_get_hl(0, { name = "Normal", link = false }).bg
  return bg and string.format("#%06x", bg) or "transparent"
end

--- diagram.nvim caches a render under sha256("mermaid:" .. source) only, so the
--- background is not part of the key and a theme switch would keep serving
--- PNGs with the old colour. Appending a mermaid comment (ignored by mmdc)
--- folds the background into the source, giving each theme its own cache entry.
---@param source string
---@return string
function M.themed_source(source)
  return source .. "\n%% bg " .. M.theme_bg()
end

--- `::: mermaid` ... `:::` blocks (Azure DevOps wiki syntax; on-prem ADO
--- only draws diagrams written this way) in diagram.nvim's Diagram shape.
--- Lines inside ``` fences are skipped, so a doc that SHOWS the syntax in a
--- code example doesn't get it rendered.
---@param bufnr integer
---@return table[]
function M.colon_blocks(bufnr)
  local lines = vim.api.nvim_buf_get_lines(bufnr, 0, -1, false)
  local out, in_fence, i = {}, false, 1
  while i <= #lines do
    local line = lines[i]
    if line:match("^%s*```") then
      in_fence = not in_fence
    elseif not in_fence and line:match("^%s*:::%s*mermaid%s*$") then
      for j = i + 1, #lines do
        if lines[j]:match("^%s*:::%s*$") then
          out[#out + 1] = {
            bufnr = bufnr,
            renderer_id = "mermaid",
            source = table.concat(lines, "\n", i + 1, j - 1) .. "\n",
            -- same shape as a fence's info_string range: the opening line
            range = { start_row = i - 1, start_col = 0, end_row = i - 1, end_col = #line },
          }
          i = j
          break
        end
      end
    end
    i = i + 1
  end
  return out
end

--- Teach diagram.nvim's markdown integration about ::: blocks. Patches the
--- shared module table, which render_buffer() and hover both call through.
function M.support_colon_blocks()
  local integ = require("diagram/integrations/markdown")
  local query = integ.query_buffer_diagrams
  integ.query_buffer_diagrams = function(bufnr)
    bufnr = bufnr or vim.api.nvim_get_current_buf()
    local diagrams = query(bufnr)
    vim.list_extend(diagrams, M.colon_blocks(bufnr))
    return diagrams
  end
end

--- Make diagram.nvim's mermaid renderer use the current theme background.
--- Patches the shared module table, so every integration and hover render
--- that holds a reference to it picks this up.
function M.follow_theme()
  local renderer = require("diagram/renderers/mermaid")
  local render = renderer.render
  renderer.render = function(source, options)
    -- quoted: diagram.nvim hands the mmdc command to a shell as one string,
    -- where an unquoted leading '#' would start a comment and drop every flag after it
    options = vim.tbl_extend("force", options or {}, { background = "'" .. M.theme_bg() .. "'" })
    return render(M.themed_source(source), options)
  end

  -- redraw open markdown windows in the new colour; TextChanged is one of
  -- diagram.nvim's render events and needs no window argument
  vim.api.nvim_create_autocmd("ColorScheme", {
    group = vim.api.nvim_create_augroup("MermaidFollowTheme", { clear = true }),
    callback = function()
      -- once per buffer: a buffer shown in two windows must not start two
      -- mmdc jobs writing the same PNG
      local seen = {}
      for _, win in ipairs(vim.api.nvim_list_wins()) do
        local buf = vim.api.nvim_win_get_buf(win)
        if not seen[buf] and vim.bo[buf].filetype == "markdown" then
          seen[buf] = true
          vim.api.nvim_exec_autocmds("TextChanged", { buffer = buf })
        end
      end
    end,
  })
end

--- Reveal policy -- this is the behaviour knob.
--- Return true to SHOW the raw source for this block.
---@param block { open_row: integer, close_row: integer }  0-indexed fence rows
---@param cursor_row integer  0-indexed
---@return boolean
---@diagnostic disable-next-line: unused-local
function M.should_reveal(block, cursor_row)
  -- Never reveal on cursor position. Scrolling drags the cursor through
  -- blocks, and revealing on entry swapped the diagram for its source
  -- mid-scroll. To edit a diagram, toggle concealing off (<leader>um /
  -- :MermaidConcealToggle), edit, toggle back on.
  return false
end

-- Block lookup, cached per buffer revision. Reuses diagram.nvim's own
-- treesitter query so this can never disagree with what it decided to render.
local cache = {}

--- Mermaid blocks in a buffer as 0-indexed fence rows. Public for debugging.
---@param bufnr integer
---@return { open_row: integer, close_row: integer }[]
function M.blocks(bufnr)
  local tick = vim.api.nvim_buf_get_changedtick(bufnr)
  local hit = cache[bufnr]
  if hit and hit.tick == tick then return hit.blocks end

  local blocks = {}
  -- slash path, NOT "diagram.integrations.markdown": Lua caches modules by the
  -- exact string, so the dotted name loads a second, unpatched copy that
  -- doesn't know about ::: blocks
  local ok, integ = pcall(require, "diagram/integrations/markdown")
  if not ok then return blocks end
  local ok2, diagrams = pcall(integ.query_buffer_diagrams, bufnr)
  if not ok2 or type(diagrams) ~= "table" then return blocks end

  local last = vim.api.nvim_buf_line_count(bufnr) - 1
  for _, d in ipairs(diagrams) do
    if d.renderer_id == "mermaid" and d.range then
      -- range is the opening line: ```mermaid or ::: mermaid; close with the same kind
      local open_row = d.range.start_row
      local open = vim.api.nvim_buf_get_lines(bufnr, open_row, open_row + 1, false)[1] or ""
      local close_pat = open:match("^%s*:::") and "^%s*:::%s*$" or "^%s*```"
      for row = open_row + 1, last do
        local line = vim.api.nvim_buf_get_lines(bufnr, row, row + 1, false)[1] or ""
        if line:match(close_pat) then
          blocks[#blocks + 1] = { open_row = open_row, close_row = row }
          break
        end
      end
    end
  end

  cache[bufnr] = { tick = tick, blocks = blocks }
  return blocks
end

-- Only hide the source when an image actually exists to show in its place.
-- Without this, a failed render (bad syntax, missing mmdc) would leave the
-- content invisible instead of merely un-rendered.
local function has_image_at(bufnr, row)
  local ok, image = pcall(require, "image")
  if not ok then return false end
  local ok2, images = pcall(image.get_images, { buffer = bufnr })
  if not ok2 or type(images) ~= "table" then return false end
  for _, im in ipairs(images) do
    if im.geometry and im.geometry.y == row then return true end
  end
  return false
end

---@param bufnr? integer
function M.update(bufnr)
  bufnr = bufnr or vim.api.nvim_get_current_buf()
  if not vim.api.nvim_buf_is_valid(bufnr) then return end
  if vim.bo[bufnr].filetype ~= "markdown" then return end

  vim.api.nvim_buf_clear_namespace(bufnr, ns, 0, -1)
  if not M.enabled then return end

  local win = vim.api.nvim_get_current_win()
  if vim.api.nvim_win_get_buf(win) ~= bufnr then return end
  local cursor_row = vim.api.nvim_win_get_cursor(win)[1] - 1

  for _, block in ipairs(M.blocks(bufnr)) do
    if not M.should_reveal(block, cursor_row) and has_image_at(bufnr, block.open_row) then
      -- Conceal the BODY only. The fence lines stay: the opening fence holds
      -- the image's anchor extmark, and render-markdown draws its border there.
      for row = block.open_row + 1, block.close_row - 1 do
        vim.api.nvim_buf_set_extmark(bufnr, ns, row, 0, { conceal_lines = "" })
      end
    end
  end
end

--- Open the full-resolution PNG for the diagram at/above the cursor in the
--- Windows image viewer. Inline sixel is capped by the terminal grid (~1860px);
--- the cached PNG is 2352px, which is what makes a dense diagram actually
--- readable.
function M.open_external()
  local bufnr = vim.api.nvim_get_current_buf()
  local ok, integ = pcall(require, "diagram/integrations/markdown")
  if not ok then return vim.notify("diagram.nvim not loaded", vim.log.levels.ERROR) end
  local ok2, diagrams = pcall(integ.query_buffer_diagrams, bufnr)
  if not ok2 or type(diagrams) ~= "table" or #diagrams == 0 then
    return vim.notify("no diagrams in this buffer", vim.log.levels.WARN)
  end

  -- the block at the cursor, else the nearest one starting above it
  local row = vim.api.nvim_win_get_cursor(0)[1] - 1
  local pick
  for _, d in ipairs(diagrams) do
    if d.renderer_id == "mermaid" and d.range and d.range.start_row <= row then
      if not pick or d.range.start_row > pick.range.start_row then pick = d end
    end
  end
  pick = pick or diagrams[1]

  -- same key diagram.nvim caches under: sha256("mermaid:" .. source), where
  -- source carries the theme comment added by follow_theme()
  local hash = vim.fn.sha256("mermaid:" .. M.themed_source(pick.source))
  local path = vim.fn.stdpath("cache") .. "/diagram-cache/mermaid/" .. hash .. ".png"
  if vim.fn.filereadable(path) == 0 then
    return vim.notify("no cached render for this block yet", vim.log.levels.WARN)
  end

  local win_path = vim.fn.trim(vim.fn.system({ "wslpath", "-w", path }))
  if vim.v.shell_error ~= 0 then
    return vim.notify("wslpath failed for " .. path, vim.log.levels.ERROR)
  end
  -- explorer.exe returns exit code 1 even on success; ignore its status
  vim.fn.jobstart({ "explorer.exe", win_path }, { detach = true })
  vim.notify("opened " .. vim.fn.fnamemodify(path, ":t"):sub(1, 12) .. "... in Windows viewer")
end

function M.toggle()
  M.enabled = not M.enabled
  M.update()
  vim.notify("mermaid source: " .. (M.enabled and "concealed" or "visible"), vim.log.levels.INFO)
end

function M.setup()
  local group = vim.api.nvim_create_augroup("MermaidConceal", { clear = true })

  vim.api.nvim_create_autocmd(
    { "CursorMoved", "CursorMovedI", "BufEnter", "TextChanged", "InsertLeave" },
    { group = group, callback = function(args) M.update(args.buf) end }
  )

  -- diagram.nvim renders asynchronously (mmdc job + 100ms poll timer), so on
  -- first open no image exists yet and has_image_at() is correctly false.
  -- Re-check a couple of times to pick the images up without waiting for the
  -- next cursor movement.
  vim.api.nvim_create_autocmd("BufWinEnter", {
    group = group,
    callback = function(args)
      for _, delay in ipairs({ 400, 1200, 2500 }) do
        vim.defer_fn(function() M.update(args.buf) end, delay)
      end
    end,
  })

  vim.api.nvim_create_autocmd("BufDelete", {
    group = group,
    callback = function(args) cache[args.buf] = nil end,
  })

  vim.api.nvim_create_user_command("DiagramOpen", M.open_external, {
    desc = "Open the diagram at the cursor full-size in the Windows image viewer",
  })

  vim.api.nvim_create_user_command("MermaidConcealToggle", M.toggle, {
    desc = "Toggle concealing of mermaid source under rendered diagrams",
  })
  vim.keymap.set("n", "<leader>um", M.toggle, { desc = "Toggle mermaid source" })
end

return M
