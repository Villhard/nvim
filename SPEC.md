# Neovim config

## Goal

Neovim is the daily editor for Python, Go, JS/TS, HTML, CSS, Dockerfile, CI YAML, SQL and protobuf, debugging included. PyCharm and GoLand stay for heavy refactorings and database work. Other languages and formats are out of scope for now.

The terminal lives outside Neovim, in a separate agterm split or session; lazygit in a floating window is the only exception. HTTP requests (`.http`) go through the `hurl` CLI outside Neovim.

## Architecture

- Base: kickstart.nvim in `init.lua`, plugins through the built-in `vim.pack` with `nvim-pack-lock.json`, no lazy-loading.
- Own modules live in `lua/custom/plugins/`, loaded by `custom.plugins` in an unspecified order.
- Language servers, formatters and debug adapters come from mason (`mason-tool-installer`), not from a system install.
- Format on save through conform runs only for filetypes listed in `formatters_by_ft`; any other filetype is not formatted on save, so an LSP fallback never kicks in for it.
- The `mono` colorscheme in `colors/mono.lua`: `~/.config/mono-theme/mono.py` generates only the palette block between `-- mono:begin` and `-- mono:end`; the highlight groups below it are written by hand. Its background follows the macOS appearance. The theme rules and their reasons are owned by the note `~/Documents/notes/mono-theme.md`, section Neovim.
- Code colors come from treesitter alone: the colorscheme empties every `@lsp.*` group except `@lsp.mod.deprecated`, because semantic tokens outrank treesitter and their default links break the theme rules.
- State colors of diagnostics (`Diagnostic*`), git (`Added`, `Changed`, `Removed`, which gitsigns links to) and neotest come from the palette state colors, so they follow the light or dark background instead of the built-in fixed colors.

## Contracts

- Keys follow one scheme with PyCharm/GoLand (IdeaVim, `~/.ideavimrc`) and VS Code: `<leader>e*` mirrors the IDE cmd+e chords, LSP navigation uses the IDE keys `gd gD gr gi gh`, rename and code action are `<leader>r` and `<leader>a`, debugging is `<leader>d*`. Keys that only open an IDE panel stay cmd+e chords in the IDE and get no `<leader>` key there.
- A key is at most two keys long (a modifier with a key, or a chord of pairs); `<leader>` is not counted.
- No mapping makes another one wait for `timeoutlen`: the built-in `gr*` and `gO` mappings are removed, and kickstart keys duplicating the scheme (`<leader>sf`, `<leader>sg`, `gW`) are not mapped.
- Russian layout: `langmap` covers single keys. Every `<leader>` and `g` mapping set through `vim.keymap.set` from a file inside `stdpath('config')` gets a ЙЦУКЕН twin from the wrapper in `lua/custom/ru_keys.lua`, installed right after `mapleader` and before the first mapping. Plugin mappings and `]`/`[` keys get no twin.
- Completion accepts like the IDE: blink.cmp uses the `enter` preset, `<CR>` inserts the selected item before the rest of the word, `<Tab>` replaces the rest of the word.
- Brackets and quotes pair like the IDE Smart Keys, in Insert mode only: nvim-autopairs with `check_ts = true` and its default rules, no custom per-language rules. An opening bracket or quote inserts the pair, Backspace deletes both characters only in an empty pair, a closing character typed before the same one steps over it, Enter between a pair puts the closing bracket on its own line. Quotes are not paired after a letter or where treesitter marks a string. With the blink.cmp menu open `<CR>` accepts the item; with it closed blink's `fallback` reaches the autopairs `<CR>`. Normal mode is untouched, and wrapping a selection stays with `sa` from mini.surround.
- Each file in `lua/custom/plugins/` is self-contained: it adds every plugin it requires with `vim.pack.add`, even one another file also adds (`nvim-nio`), and does not rely on another custom file having run.

## Known limitations

- eslint reports nothing in a project without an `eslint.config.*` and the `eslint` package.
- taplo's default schema catalog fails to load, so only `pyproject.toml` gets a schema (set explicitly); taplo works only under a `.git` or `taplo.toml` root.
- Dockerfile and SQL have no formatter; sqls is used for suggestions only.
- gitsigns derives its staged colors (`GitSignsStaged*`, `GitSignsDiffStaged`) once and does not recompute already defined groups on a later `ColorScheme`; the colorscheme empties them on load so gitsigns derives them again from the current theme.
- The `<Tab>` replace-accept switches blink's internal config `completion.keyword.range` to `full` for one accept and back to `prefix`; blink reads it in `text_edits.get_from_item` when the item is applied. It is not a public API, so a blink update can break it.

## Rationale

- `vim.pack` over lazy.nvim: kickstart already uses it and it needs no external bootstrap; switching later would touch only the plugin-loading layer.
- One `vim.keymap.set` wrapper for Russian twins instead of a helper per call: it also covers buffer-local LSP and gitsigns mappings without touching each call.
- neotest-golang over neotest-go: the latter is abandoned.
- kulala.nvim was dropped: from v6.33.1 it depends on the closed `kulala-core` binary with a license token (plugin README). `hurl` is the open replacement and runs outside Neovim under the terminal rule.
- ruff runs without hover so hover comes from basedpyright alone.
- nvim-autopairs over mini.pairs: treesitter-aware rules and per-language quote handling.
