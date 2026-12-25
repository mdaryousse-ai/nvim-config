# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Personal Neovim configuration built on **LazyVim** (migrated from NvChad v2.5 on 2026-11-10), using **lazy.nvim**. Focus: Python development, Claude Code integration, git workflows, markdown with rendered mermaid diagrams.

## Architecture

- `init.lua` → `lua/config/lazy.lua`: bootstraps lazy.nvim, imports `lazyvim.plugins`, the enabled extras, then `lua/plugins/`.
- Enabled extras (in `lazy.lua`): `editor.telescope`, `lang.python`, `ui.indent-blankline`.
- `lua/config/options.lua` — runs before plugins; selects basedpyright + ruff for the python extra.
- `lua/config/keymaps.lua`, `autocmds.lua` — load on `VeryLazy` (never fires in `--headless`; trigger with `doautocmd User VeryLazy` when testing).
- `lua/plugins/core.lua` — lspconfig servers (html, cssls, ts_ls), treesitter parsers, conform, diffview, nvim-tree (snacks explorer disabled).
- `lua/plugins/debug_python.lua` — DAP set up by hand, NOT via the `dap.core` extra: that extra claims `<leader>d*`, which collides with Diffview maps.
- `lua/mermaid-conceal.lua` + `lua/plugins/image.lua` — image.nvim (kitty backend for Ghostty) + diagram.nvim mermaid rendering.

Override LazyVim defaults by adding a spec with the same plugin name in `lua/plugins/`; `opts` tables are deep-merged, `keys = { { "<lhs>", false } }` removes a default map.

## Formatting

- Lua: stylua (`stylua.toml`, 120 cols, 2 spaces). Python: ruff (via the lang.python extra's ruff LSP).
- Format-on-save is LazyVim's default (`<leader>uf` toggles).

## Key Custom Mappings

Leader is `<Space>`.
- `<leader>lg` LazyGit (also LazyVim's `<leader>gg`)
- `<leader>do/dc/dh/di` Diffview open/close/history/file-history
- `<leader>sh/sv` splits (overrides LazyVim's `<leader>sh` search-help)
- `<leader>e`, `<C-n>` nvim-tree; `<leader>mf/mc` mini.files
- `<leader>vs/vc` venv select (also `<leader>cv`)
- `<leader>a*` Claude Code (claudecode.nvim)
- `<C-S-c/b/s/i/o/t>` DAP continue/breakpoint/step-over/step-into/step-out/toggle-ui
