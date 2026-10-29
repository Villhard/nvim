vim.o.swapfile = false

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
vim.keymap.set('n', '<leader>bd', '<cmd>bdelete<CR>', { desc = '[B]uffer [D]elete' })

-- Folds - same keys as in the IDE vim configs
vim.keymap.set('n', '<leader><leader>', 'za', { desc = 'Toggle fold under cursor' })
vim.keymap.set('n', '<leader>c', 'zM', { desc = '[C]lose all folds' })
vim.keymap.set('n', '<leader>o', 'zR', { desc = '[O]pen all folds' })

require('nvim-treesitter').install { 'go', 'gomod', 'gosum', 'gowork', 'javascript', 'json', 'python', 'tsx', 'typescript' }
