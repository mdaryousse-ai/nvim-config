# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Overview

Personal Neovim configuration built on **NvChad v2.5** as a base framework, using **lazy.nvim** as the plugin manager. The config extends NvChad defaults with custom plugins and settings focused on Python development, AI-assisted coding, and git workflows.

## Architecture

**Entry point**: `init.lua` bootstraps lazy.nvim, loads NvChad as a plugin (`v2.5` branch), then loads user plugins from `lua/plugins/`.

**Directory layout**:
- `lua/plugins/` — Plugin specs (one file per plugin or group); `init.lua` holds core plugins (conform, lspconfig, treesitter, nvim-tree, diffview)
- `lua/configs/` — Extracted configuration for plugins needing more setup: `lspconfig.lua`, `conform.lua`, `lazy.lua`
- `lua/chadrc.lua` — NvChad UI/theme overrides (decay theme, custom statusline with relativepath)
- `lua/options.lua` — Vim option overrides extending NvChad defaults
- `lua/mappings.lua` — Custom keymaps extending NvChad defaults

**Key pattern**: NvChad provides base options, mappings, and autocmds. User code extends these via `require "nvchad.options"` / `require "nvchad.mappings"` in the respective files, then adds overrides.

## Formatting

- **Lua**: stylua (configured in `.stylua.toml` — 120 col width, 2-space indent, double quotes, `call_parentheses = None`)
- **Python**: ruff
- Format-on-save is enabled via conform.nvim (500ms timeout, LSP fallback)

## LSP Servers

Configured in `lua/configs/lspconfig.lua`: `html`, `cssls`, `basedpyright` (Python). NvChad's default `lua_ls` is also enabled.

## Python Tooling

- DAP debugging via `nvim-dap-python` configured for `uv` (set up directly in `init.lua`)
- Virtual environment selection via `venv-selector.nvim`
- AI assistance via Copilot + Avante (copilot provider)

## Key Custom Mappings

Leader is `<Space>`. Notable non-NvChad mappings:
- `<leader>lg` — LazyGit
- `<leader>do/dc/dh/di` — Diffview open/close/history
- `<leader>vs/vc` — Venv select/cached
- `<C-S-c/b/s/i/o/t>` — DAP continue/breakpoint/step-over/step-into/step-out/toggle-ui
- `<leader>sh/sv` — Split horizontal/vertical
