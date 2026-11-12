vim.o.swapfile = false

-- Long lines do not wrap by default; <leader>tl toggles wrapping in the current window.
vim.o.wrap = false
vim.keymap.set('n', '<leader>tl', '<cmd>setlocal wrap!<CR>', { desc = '[T]oggle [L]ine wrap' })

-- Indent width when guess-indent has nothing to detect (a new or flat file):
-- 4 spaces, 2 for languages whose formatters use 2, a tab shown as 4 columns.
vim.o.expandtab = true
vim.o.shiftwidth = 4
vim.o.tabstop = 4
vim.o.softtabstop = -1
vim.api.nvim_create_autocmd('FileType', {
  pattern = { 'lua', 'javascript', 'javascriptreact', 'typescript', 'typescriptreact', 'json', 'jsonc', 'html', 'css', 'scss' },
  callback = function() vim.bo.shiftwidth = 2 end,
})

-- guess-indent runs after the ftplugins and the widths above so the detected indent of a file wins;
-- its own BufReadPost autocmd fires before FileType and would be overwritten. .editorconfig still wins.
-- A tab-indented file indents by one tab, whatever shiftwidth the filetype sets.
vim.pack.add { 'https://github.com/NMAC427/guess-indent.nvim' }
require('guess-indent').setup { auto_cmd = false, on_tab_options = { expandtab = false, shiftwidth = 0 } }
vim.api.nvim_create_autocmd('FileType', {
  callback = function(args) require('guess-indent').set_from_buffer(args.buf, true, true) end,
})

-- Python indents with the built-in python#GetIndent, not treesitter (see init.lua):
-- one shiftwidth inside brackets and a closing bracket at the opening line, as ruff format does
vim.g.python_indent = { open_paren = 'shiftwidth()', nested_paren = 'shiftwidth()', continue = 'shiftwidth()', closed_paren_align_last_line = false }

-- Folds come from treesitter; open everything by default
vim.o.foldmethod = 'expr'
vim.o.foldexpr = 'v:lua.vim.treesitter.foldexpr()'
vim.o.foldlevel = 99

-- Make Vim motions work on the Russian (ЙЦУКЕН) keyboard layout.
-- In Normal/Visual/Operator-pending modes a Russian letter maps to the
-- command on the same physical key (й->q, ф->a, ...). Insert mode is unaffected.
--   See `:help 'langmap'`
vim.opt.langmap = 'ФИСВУАПРШОЛДЬТЩЗЙКЫЕГМЦЧНЯ;ABCDEFGHIJKLMNOPQRSTUVWXYZ,'
  .. 'фисвуапршолдьтщзйкыегмцчня;abcdefghijklmnopqrstuvwxyz,'
  -- Punctuation, all of it except lowercase ',' and ';' — those are langmap's
  -- own separators and would need escaping. The rest maps cleanly:
  --   ю->.(repeat change)  ё->`  х->[  ъ->]  э->'
  --   Ж->: (cmdline)  Б-><  Ю->> (visual indent)  Э->"  Х->{  Ъ->}  Ё->~
  .. [[ю.ё`х[ъ]э'Ж:Б<Ю>Э"Х{Ъ}Ё~]]

vim.keymap.set('n', '<leader>w', '<cmd>write<CR>', { desc = '[W]rite file' })
vim.keymap.set('n', '<leader><BS>', function() require('mini.bufremove').delete(0, false) end, { desc = 'Close buffer' })
vim.keymap.set('n', '[b', '<cmd>bprevious<CR>', { desc = 'Previous buffer' })
vim.keymap.set('n', ']b', '<cmd>bnext<CR>', { desc = 'Next buffer' })

-- Folds - same keys as in the IDE vim configs
vim.keymap.set('n', '<leader><leader>', 'za', { desc = 'Toggle fold under cursor' })
vim.keymap.set('n', '<leader>c', 'zM', { desc = '[C]lose all folds' })
vim.keymap.set('n', '<leader>o', 'zR', { desc = '[O]pen all folds' })
